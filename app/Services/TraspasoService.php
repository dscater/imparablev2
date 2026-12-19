<?php

namespace App\Services;

use App\Models\IngresoDetalle;
use App\Models\IngresoRecepcion;
use App\Models\Sucursal;
use App\Models\Producto;
use App\Models\TipoIngreso;
use App\Services\HistorialAccionService;
use App\Models\Traspaso;
use App\Models\TraspasoDetalle;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class TraspasoService
{
    private $modulo = "TRASPASOS DE PRODUCTOS";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private KardexProductoService $kardex_producto_service,
        private IngresoProductoService $ingreso_producto_service,
    ) {}

    public function listado(): Collection
    {
        $traspasos = Traspaso::select("traspasos.*");

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $traspasos->where("sucursal_id", Auth::user()->sucursal_id);
        }

        $traspasos = $traspasos->get();
        return $traspasos;
    }
    /**
     * Lista de traspasos paginado con filtros
     *
     * @param integer $length
     * @param integer $page
     * @param string $search
     * @param array $columnsSerachLike
     * @param array $columnsFilter
     * @return LengthAwarePaginator
     */
    public function listadoPaginado(int $length, int $page, string $search, array $columnsSerachLike = [], array $columnsFilter = [], array $columnsBetweenFilter = [], array $orderBy = []): LengthAwarePaginator
    {
        $traspasos = Traspaso::with([
            "sucursal_origen:id,nombre",
            "sucursal_destino:id,nombre",
            "user:id,nombre,paterno,materno"
        ])
            ->select("traspasos.*");

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $traspasos->where("sucursal_id", Auth::user()->sucursal_id);
        }

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $traspasos->where("traspasos.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $traspasos->whereBetween("traspasos.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $traspasos->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $traspasos->orderBy($value[0], $value[1]);
            }
        }


        $traspasos = $traspasos->paginate($length, ['*'], 'page', $page);
        return $traspasos;
    }

    /**
     * Crear traspaso
     *
     * @param array $datos
     * @return Traspaso
     */


    public function crear(array $datos): Traspaso
    {
        $user = Auth::user();

        /*
    |--------------------------------------------------------------------------
    | Validaciones generales
    |--------------------------------------------------------------------------
    */

        if (empty($datos['traspaso_detalles'])) {
            throw ValidationException::withMessages([
                'traspaso_detalles' =>
                'Debe agregar al menos un producto al traspaso.',
            ]);
        }

        $sucursalOrigen = Sucursal::findOrFail(
            $datos['sucursal_origen_id']
        );

        $sucursalDestino = Sucursal::findOrFail(
            $datos['sucursal_destino_id']
        );

        if ($sucursalOrigen->id == $sucursalDestino->id) {
            throw ValidationException::withMessages([
                'sucursal_destino_id' =>
                'La sucursal de origen y destino no pueden ser iguales.',
            ]);
        }

        /*
    |--------------------------------------------------------------------------
    | Crear cabecera
    |--------------------------------------------------------------------------
    */

        $cantidadTotal = collect($datos['traspaso_detalles'])
            ->sum(fn($item) => (float) $item['cantidad']);

        $fechaActual = Carbon::now('America/La_Paz')->format('Y-m-d');
        $horaActual = Carbon::now('America/La_Paz')->format('H:i:s');

        $traspaso = Traspaso::create([
            'codigo' => $datos['codigo'] ?? null,
            'sucursal_origen_id' => $sucursalOrigen->id,
            'sucursal_destino_id' => $sucursalDestino->id,
            'cantidad' => $cantidadTotal,
            'descripcion' => mb_strtoupper($datos['descripcion'] ?? ''),
            'estado' => 'PENDIENTE',
            'fecha' => $datos['fecha'] ?? $fechaActual,
            'hora' => $datos['hora'] ?? $horaActual,
            'fecha_registro' => $fechaActual,
            'user_id' => $user->id,
        ]);

        if (!$traspaso->codigo) {
            $traspaso->codigo = $this->generarCodigo($traspaso->id);
            $traspaso->save();
        }

        /*
    |--------------------------------------------------------------------------
    | Procesar cada recepción seleccionada
    |--------------------------------------------------------------------------
    */

        foreach ($datos['traspaso_detalles'] as $item) {

            $cantidadSalida = (float) $item['cantidad'];

            if ($cantidadSalida <= 0) {
                throw ValidationException::withMessages([
                    'cantidad' => 'La cantidad debe ser mayor a cero.',
                ]);
            }

            if (empty($item['ingreso_recepcion_id'])) {
                throw ValidationException::withMessages([
                    'traspaso_detalles' =>
                    'No se recibió el identificador de una recepción.',
                ]);
            }

            /*
        |--------------------------------------------------------------------------
        | Bloquear la recepción física de origen
        |--------------------------------------------------------------------------
        */

            $lote = IngresoRecepcion::query()
                ->whereKey($item['ingreso_recepcion_id'])
                ->where('producto_id', $item['producto_id'])
                ->where('sucursal_id', $sucursalOrigen->id)
                ->lockForUpdate()
                ->firstOrFail();

            $disponible = (float) $lote->disponible;

            if ($cantidadSalida > $disponible) {
                throw ValidationException::withMessages([
                    'cantidad' =>
                    "Stock insuficiente en la recepción #{$lote->id}. " .
                        "Disponible: {$disponible}. " .
                        "Solicitado: {$cantidadSalida}.",
                ]);
            }

            /*
        |--------------------------------------------------------------------------
        | Registrar detalle del traspaso
        |--------------------------------------------------------------------------
        */

            $traspasoDetalle = TraspasoDetalle::create([
                'traspaso_id' => $traspaso->id,

                // Recepción física de origen.
                'ingreso_recepcion_id' => $lote->id,

                // Referencia complementaria al detalle general.
                'ingreso_detalle_id' => $lote->ingreso_detalle_id,

                'producto_id' => $lote->producto_id,
                'cantidad' => $cantidadSalida,
                'cantidad_recibida' => 0,
                'diferencia' => 0,
            ]);

            $producto = Producto::findOrFail($lote->producto_id);

            /*
        |--------------------------------------------------------------------------
        | Registrar egreso en Kardex de origen
        |--------------------------------------------------------------------------
        |
        | IMPORTANTE:
        | El servicio Kardex debe descontar el saldo del lote.
        | No descontamos manualmente aquí para evitar duplicar el egreso.
        |
        */

            $this->kardex_producto_service->registrarMovimiento(
                $sucursalOrigen->id,
                'TRASPASO DE PRODUCTOS',
                'EGRESO',
                $lote->id,
                $producto,
                $cantidadSalida,
                (float) $lote->costo,
                $traspaso->descripcion,
                'TraspasoDetalle',
                $traspasoDetalle->id
            );
        }

        /*
    |--------------------------------------------------------------------------
    | Actualizar estado
    |--------------------------------------------------------------------------
    */

        $traspaso->update([
            'estado' => 'ENVIADO',
        ]);

        /*
    |--------------------------------------------------------------------------
    | Historial
    |--------------------------------------------------------------------------
    */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            'CREACIÓN',
            'REGISTRÓ UN TRASPASO DE PRODUCTOS DE ' .
                $sucursalOrigen->nombre .
                ' A ' .
                $sucursalDestino->nombre,
            $traspaso,
            null,
            ['traspaso_detalles']
        );

        return $traspaso->load([
            'traspaso_detalles',
        ]);
    }


    public function generarCodigo($id)
    {
        $codigo = "T-" . $id;
        if ($id < 10) {
            $codigo = "T-0000" . $id;
        } elseif ($id < 100) {
            $codigo = "T-000" . $id;
        } elseif ($id < 1000) {
            $codigo = "T-00" . $id;
        } elseif ($id < 10000) {
            $codigo = "T-0" . $id;
        }

        return $codigo;
    }

    public function recibir(
        int $traspasoId,
        array $datos
    ): Traspaso {


        $user = Auth::user();

        /*
        |--------------------------------------------------------------------------
        | Obtener y bloquear traspaso
        |--------------------------------------------------------------------------
        */

        $traspaso = Traspaso::query()
            ->lockForUpdate()
            ->findOrFail($traspasoId);

        if ($traspaso->estado !== 'ENVIADO') {
            throw ValidationException::withMessages([
                'error' => 'El traspaso no se encuentra pendiente de recepción.',
            ]);
        }

        /*
        |--------------------------------------------------------------------------
        | Validar sucursal destino
        |--------------------------------------------------------------------------
        */

        // if ($user->sucursal_id != $traspaso->sucursal_destino_id) {
        //     throw ValidationException::withMessages([
        //         'error' => 'No tiene autorización para recibir este traspaso.',
        //     ]);
        // }

        /*
        |--------------------------------------------------------------------------
        | Obtener detalles
        |--------------------------------------------------------------------------
        */

        $detalles = $datos['detalles'] ?? [];

        $detallesBD = TraspasoDetalle::query()
            ->where('traspaso_id', $traspaso->id)
            ->lockForUpdate()
            ->get();

        if ($detallesBD->isEmpty() || count($detalles) !== $detallesBD->count()) {
            throw ValidationException::withMessages([
                'error' => 'Debe verificar todos los productos del traspaso.',
            ]);
        }

        $detallesRequest = collect($detalles)
            ->keyBy('traspaso_detalle_id');

        if (
            $detallesRequest->count() !== count($detalles) ||
            $detallesRequest->count() !== $detallesBD->count()
        ) {
            throw ValidationException::withMessages([
                'error' => 'Existen detalles duplicados o incorrectos.',
            ]);
        }

        /*
        |--------------------------------------------------------------------------
        | Procesar recepción de cada producto
        |--------------------------------------------------------------------------
        */

        foreach ($detallesBD as $detalle) {

            $dato = $detallesRequest->get($detalle->id);

            if (!$dato) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró un producto del traspaso.',
                ]);
            }

            if (
                !isset($dato['cantidad_recibida']) ||
                !is_numeric($dato['cantidad_recibida'])
            ) {
                throw ValidationException::withMessages([
                    'error' => 'Debe especificar una cantidad recibida válida.',
                ]);
            }

            $cantidadEnviada = (float) $detalle->cantidad;
            $cantidadRecibida = (float) $dato['cantidad_recibida'];

            /*
            |--------------------------------------------------------------------------
            | Validar cantidades
            |--------------------------------------------------------------------------
            */

            if ($cantidadRecibida < 0) {
                throw ValidationException::withMessages([
                    'error' => 'La cantidad recibida no puede ser negativa.',
                ]);
            }

            if ($cantidadRecibida > $cantidadEnviada) {
                throw ValidationException::withMessages([
                    'error' =>
                    "La cantidad recibida del producto {$detalle->producto_id} " .
                        "no puede superar la cantidad enviada ({$cantidadEnviada}).",
                ]);
            }

            /*
            |--------------------------------------------------------------------------
            | Obtener lote original de sucursal origen
            |--------------------------------------------------------------------------
            */

            $loteOrigen = IngresoRecepcion::query()
                ->whereKey($detalle->ingreso_recepcion_id)
                ->where('sucursal_id', $traspaso->sucursal_origen_id)
                ->where('producto_id', $detalle->producto_id)
                ->firstOrFail();

            $producto = Producto::findOrFail($detalle->producto_id);

            /*
            |--------------------------------------------------------------------------
            | Crear recepción en sucursal destino
            |--------------------------------------------------------------------------
            |
            | Solo se registra la cantidad que realmente llegó.
            |
            */

            if ($cantidadRecibida > 0) {

                $fechaRecepcion = $datos['fecha_recepcion']
                    ?? Carbon::now('America/La_Paz')->format('Y-m-d');

                $horaRecepcion = $datos['hora_recepcion']
                    ?? Carbon::now('America/La_Paz')->format('H:i:s');

                $recepcionDestino = IngresoRecepcion::create([

                    'ingreso_producto_id' => $loteOrigen->ingreso_producto_id,
                    'ingreso_detalle_id' => $loteOrigen->ingreso_detalle_id,

                    'traspaso_detalle_id' => $detalle->id,

                    'sucursal_id' => $traspaso->sucursal_destino_id,
                    'producto_id' => $detalle->producto_id,

                    'tipo_origen' => 'TRASPASO',

                    'cantidad' => $cantidadRecibida,
                    'cantidad_fisica' => $cantidadRecibida,
                    'cantidad_salida' => 0,
                    'disponible' => $cantidadRecibida,

                    'fecha_vencimiento' => $loteOrigen->fecha_vencimiento,
                    'costo' => $loteOrigen->costo,

                    'subtotal' => $loteOrigen->costo * $cantidadRecibida,

                    'tipo' => 'RECEPCION',

                    'fecha' => $fechaRecepcion,
                    'hora' => $horaRecepcion,

                    'user_id' => $user->id,
                ]);

                /*
                |--------------------------------------------------------------------------
                | Registrar ingreso en Kardex de sucursal destino
                |--------------------------------------------------------------------------
                */

                $this->kardex_producto_service->registrarMovimiento(
                    $traspaso->sucursal_destino_id,
                    'TRASPASO DE PRODUCTOS',
                    'INGRESO',
                    $recepcionDestino->id,
                    $producto,
                    $cantidadRecibida,
                    (float) $loteOrigen->costo,
                    $traspaso->descripcion,
                    'TraspasoDetalle',
                    $detalle->id
                );

                /*
                |--------------------------------------------------------------------------
                | Guardar referencia de recepción destino
                |--------------------------------------------------------------------------
                */

                $detalle->ingreso_recepcion_destino_id =
                    $recepcionDestino->id;
            }

            /*
            |--------------------------------------------------------------------------
            | Actualizar detalle del traspaso
            |--------------------------------------------------------------------------
            */

            $diferencia = $cantidadEnviada - $cantidadRecibida;

            $detalle->update([
                'cantidad_recibida' => $cantidadRecibida,
                'diferencia' => $diferencia,
                'observacion' => $dato['observacion'] ?? null,
                'ingreso_recepcion_destino_id' =>
                $cantidadRecibida > 0
                    ? $recepcionDestino->id
                    : null,
            ]);
        }

        /*
        |--------------------------------------------------------------------------
        | Actualizar cabecera del traspaso
        |--------------------------------------------------------------------------
        */

        $fechaActual = Carbon::now('America/La_Paz')->format('Y-m-d');
        $horaActual = Carbon::now('America/La_Paz')->format('H:i:s');

        $traspaso->update([
            'fecha_recepcion' => $datos['fecha_recepcion'] ?? $fechaActual,
            'hora_recepcion' => $datos['hora_recepcion'] ?? $horaActual,
            'estado' => 'RECIBIDO',
            'user_verifico_id' => $user->id,
        ]);

        /*
        |--------------------------------------------------------------------------
        | Historial
        |--------------------------------------------------------------------------
        */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            'RECEPCIÓN',
            'VERIFICÓ LA RECEPCIÓN DEL TRASPASO ' . $traspaso->codigo,
            $traspaso,
            null,
            ['traspaso_detalles']
        );

        return $traspaso->load('traspaso_detalles');
    }



    /**
     * Actualizar traspaso
     *
     * @param array $datos
     * @param Traspaso $traspaso
     * @return Traspaso
     */
    public function actualizar(array $datos, Traspaso $traspaso): Traspaso
    {
        $old_traspaso = clone $traspaso;

        $traspaso->update([
            "nombre" => mb_strtoupper($datos["nombre"]),
            "ventas" => $datos["ventas"],
            "activo" => $datos["activo"],
            "descripcion" => mb_strtoupper($datos["descripcion"]) ?? null,
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UN TRASPASO DE PRODUCTOS", $old_traspaso, $traspaso->withoutRelations());

        return $traspaso;
    }

    /**
     * Eliminar traspaso
     *
     * @param Traspaso $traspaso
     * @return boolean
     */
    public function eliminar(Traspaso $traspaso): bool|Exception
    {
        $old_traspaso = clone $traspaso;
        $traspaso->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UN TRASPASO DE PRODUCTOS", $old_traspaso, $traspaso);

        return true;
    }
}
