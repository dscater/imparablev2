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

        $sucursalOrigen = Sucursal::findOrFail(
            $datos['sucursal_origen_id']
        );

        $sucursalDestino = Sucursal::findOrFail(
            $datos['sucursal_destino_id']
        );

        if ($sucursalOrigen->id === $sucursalDestino->id) {
            throw ValidationException::withMessages([
                'sucursal_destino_id' =>
                'La sucursal de origen y destino no pueden ser iguales.',
            ]);
        }

        if (empty($datos['traspaso_detalles'])) {
            throw ValidationException::withMessages([
                'traspaso_detalles' =>
                'Debe agregar al menos un producto al traspaso.',
            ]);
        }

        /*
        |--------------------------------------------------------------------------
        | Crear cabecera del traspaso
        |--------------------------------------------------------------------------
        */

        $cantidadTotal = collect($datos['traspaso_detalles'])
            ->sum(fn($item) => (float) $item['cantidad']);

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");

        $traspaso = Traspaso::create([
            'codigo' => $datos['codigo'],
            'sucursal_origen_id' => $sucursalOrigen->id,
            'sucursal_destino_id' => $sucursalDestino->id,
            'cantidad' => $cantidadTotal,
            'descripcion' => mb_strtoupper(
                $datos['descripcion'] ?? ''
            ),
            'estado' => 'PENDIENTE',
            "fecha" => $datos["fecha"] ?? $fecha_actual,
            "hora" => $datos["hora"] ?? $hora_actual,
            'fecha_registro' => Carbon::now()->toDateString(),
            'user_id' => $user->id,
        ]);


        if (!$traspaso->codigo) {
            $traspaso->codigo = $this->generarCodigo($traspaso->id);
            $traspaso->save();
        }

        /*
        |--------------------------------------------------------------------------
        | Procesar traspaso_detalles
        |--------------------------------------------------------------------------
        */

        foreach ($datos['traspaso_detalles'] as $item) {

            $cantidadSalida = (float) $item['cantidad'];

            if ($cantidadSalida <= 0) {
                throw ValidationException::withMessages([
                    'cantidad' => 'La cantidad debe ser mayor a cero.',
                ]);
            }

            /*
            |--------------------------------------------------------------------------
            | Bloquear lote original
            |--------------------------------------------------------------------------
            */

            $lote = IngresoDetalle::query()
                ->whereKey($item['ingreso_detalle_id'])
                ->where('producto_id', $item['producto_id'])
                ->lockForUpdate()
                ->firstOrFail();

            /*
            |--------------------------------------------------------------------------
            | Registrar detalle del traspaso
            |--------------------------------------------------------------------------
            */

            $traspasoDetalle = TraspasoDetalle::create([
                'traspaso_id' => $traspaso->id,
                'ingreso_detalle_id' => $lote->id,
                'producto_id' => $lote->producto_id,
                'cantidad' => $cantidadSalida,
                'cantidad_recibida' => 0,
                'diferencia' => 0,
            ]);

            /*
            |--------------------------------------------------------------------------
            | Obtener recepciones disponibles del lote en origen
            |--------------------------------------------------------------------------
            */

            $recepciones = IngresoRecepcion::query()
                ->where('ingreso_detalle_id', $lote->id)
                ->where('sucursal_id', $sucursalOrigen->id)
                ->whereColumn(
                    'cantidad_salida',
                    '<',
                    'cantidad_fisica'
                )
                ->orderBy('id')
                ->lockForUpdate()
                ->get();

            $stockDisponible = $recepciones->sum(
                fn($recepcion) =>
                (float) $recepcion->cantidad_fisica -
                    (float) $recepcion->cantidad_salida
            );

            if ($stockDisponible < $cantidadSalida) {
                throw ValidationException::withMessages([
                    'cantidad' =>
                    "Stock insuficiente del lote {$lote->id}. " .
                        "Disponible: {$stockDisponible}. " .
                        "Solicitado: {$cantidadSalida}.",
                ]);
            }

            /*
            |--------------------------------------------------------------------------
            | Descontar stock FIFO
            |--------------------------------------------------------------------------
            */

            $pendiente = $cantidadSalida;

            foreach ($recepciones as $recepcion) {

                if ($pendiente <= 0) {
                    break;
                }

                $disponible = (float) $recepcion->cantidad_fisica
                    - (float) $recepcion->cantidad_salida;

                $descontar = min($disponible, $pendiente);

                $recepcion->update([
                    'cantidad_salida' =>
                    (float) $recepcion->cantidad_salida + $descontar,

                    'disponible' =>
                    (float) $recepcion->cantidad_fisica -
                        (
                            (float) $recepcion->cantidad_salida +
                            $descontar
                        ),
                ]);

                $pendiente -= $descontar;
            }

            /*
            |--------------------------------------------------------------------------
            | Producto
            |--------------------------------------------------------------------------
            */

            $producto = Producto::findOrFail(
                $traspasoDetalle->producto_id
            );

            /*
            |--------------------------------------------------------------------------
            | Registrar egreso en Kardex
            |--------------------------------------------------------------------------
            */

            $this->kardex_producto_service->registrarMovimiento(
                $sucursalOrigen->id,
                'TRASPASO DE PRODUCTOS',
                'EGRESO',
                $lote->id,
                $producto,
                $cantidadSalida,
                $lote->costo,
                $traspaso->descripcion,
                'TraspasoDetalle',
                $traspasoDetalle->id
            );
        }

        /*
        |--------------------------------------------------------------------------
        | Actualizar estado del traspaso
        |--------------------------------------------------------------------------
        */

        $traspaso->update([
            'estado' => 'ENVIADO',
        ]);

        /*
        |--------------------------------------------------------------------------
        | Registrar acción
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

        return $traspaso->load('traspaso_detalles');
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

        $detalles = $datos["detalles"];
        $user = Auth::user();

        $traspaso = Traspaso::query()
            ->with('traspaso_detalles')
            ->lockForUpdate()
            ->findOrFail($traspasoId);

        /*
    |--------------------------------------------------------------------------
    | Validar estado
    |--------------------------------------------------------------------------
    */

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
    | Validar que se reciban todos los detalles
    |--------------------------------------------------------------------------
    */

        if (count($detalles) !== $traspaso->traspaso_detalles->count()) {
            throw ValidationException::withMessages([
                'error' => 'Debe verificar todos los productos del traspaso.',
            ]);
        }

        $detallesRequest = collect($detalles)
            ->keyBy('traspaso_detalle_id');

        foreach ($traspaso->traspaso_detalles as $detalle) {

            $dato = $detallesRequest->get($detalle->id);

            if (!$dato) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró un producto del traspaso.',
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
        | Obtener lote original
        |--------------------------------------------------------------------------
        */

            $lote = IngresoDetalle::findOrFail(
                $detalle->ingreso_detalle_id
            );

            $producto = Producto::findOrFail(
                $detalle->producto_id
            );

            /*
        |--------------------------------------------------------------------------
        | Registrar recepción
        |--------------------------------------------------------------------------
        */

            if ($cantidadRecibida > 0) {

                $recepcion = IngresoRecepcion::create([
                    'ingreso_producto_id' => $lote->ingreso_producto_id,
                    'ingreso_detalle_id' => $lote->id,
                    'traspaso_detalle_id' => $detalle->id,
                    'sucursal_id' => $traspaso->sucursal_destino_id,
                    'producto_id' => $detalle->producto_id,
                    'cantidad' => $cantidadRecibida,
                    'cantidad_fisica' => $cantidadRecibida,
                    'cantidad_salida' => 0,
                    'disponible' => $cantidadRecibida,
                    'fecha_vencimiento' => $lote->fecha_vencimiento,
                    'costo' => $lote->costo,
                    'subtotal' => $lote->costo * $cantidadRecibida,
                    'tipo_origen' => 'TRASPASO',
                    'tipo' => 'RECEPCION',
                    'fecha' => $datos["fecha_recepcion"] ?? Carbon::now()->toDateString(),
                    'hora' => $datos["hora_recepcion"] ?? Carbon::now()->format('H:i:s'),
                    'user_id' => $user->id,
                ]);

                /*
            |--------------------------------------------------------------------------
            | Registrar ingreso Kardex
            |--------------------------------------------------------------------------
            */

                $this->kardex_producto_service->registrarMovimiento(
                    $traspaso->sucursal_destino_id,
                    'TRASPASO DE PRODUCTOS',
                    'INGRESO',
                    $lote->id,
                    $producto,
                    $cantidadRecibida,
                    $lote->costo,
                    $traspaso->descripcion,
                    'IngresoRecepcion',
                    $recepcion->id
                );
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
            ]);
        }

        /*
    |--------------------------------------------------------------------------
    | Actualizar cabecera
    |--------------------------------------------------------------------------
    */

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");
        $traspaso->update([
            "fecha_recepcion" => $datos["fecha_recepcion"] ?? $fecha_actual,
            "hora_recepcion" => $datos["hora_recepcion"] ?? $hora_actual,
            'estado' => 'RECIBIDO',
            'user_verifico_id' => $user->id,
        ]);

        /*
    |--------------------------------------------------------------------------
    | Registrar historial
    |--------------------------------------------------------------------------
    */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            'RECEPCIÓN',
            'VERIFICÓ LA RECEPCIÓN DEL TRASPASO ' .
                $traspaso->codigo,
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
