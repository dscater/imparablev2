<?php

namespace App\Services;

use App\Models\Cliente;
use App\Models\Configuracion;
use App\Services\HistorialAccionService;
use App\Models\ClienteServicio;
use App\Models\Producto;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Validation\ValidationException;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use App\Models\ClienteServicioPausa;
use App\Models\VentaDetalle;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

class ClienteServicioService
{
    private $modulo = "CLIENTE SERVICIOS";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private UserService $user_service
    ) {}

    public function listado(): Collection
    {
        $cliente_servicios = ClienteServicio::select("cliente_servicios.*")
            ->with([
                'sucursal:id,nombre',
                'user_cliente:id,nombre,paterno,materno',
                'user:id,nombre,paterno,materno',
                'cliente:id,nombre,paterno,materno,ci,ci_exp,fecha_nac,fono,correo,foto',
                'producto:id,nombre,indefinido,duracion_dias',
                'venta_detalle:id,venta_id,producto_id',
            ]);

        $cliente_servicios = $cliente_servicios->get();
        return $cliente_servicios;
    }
    /**
     * Lista de cliente_servicios paginado con filtros
     *
     * @param integer $length
     * @param integer $page
     * @param string $search
     * @param array $columnsSerachLike
     * @param array $columnsFilter
     * @return LengthAwarePaginator
     */
    public function listadoPaginado(
        int $length,
        int $page,
        string $search,
        $estado,
        $producto_id,
        array $orderBy = []
    ): LengthAwarePaginator {
        $cliente_servicios = ClienteServicio::select("cliente_servicios.*")
            ->where("status", 1)
            ->with([
                'sucursal:id,nombre',
                'user_cliente:id,nombre,paterno,materno',
                'user:id,nombre,paterno,materno',
                'cliente:id,nombre,paterno,materno,ci,ci_exp,fecha_nac,fono,correo,foto',
                'producto:id,nombre,indefinido,duracion_dias',
                'venta_detalle:id,venta_id,producto_id',
            ]);


        $cliente_servicios->when(trim($search ?? '') !== '', function ($q) use ($search) {
            $q->whereHas('cliente', function ($q2) use ($search) {
                $q2->buscarNombre($search);
            });
        });

        $cliente_servicios->when(isset($producto_id) && trim($producto_id) != '', function ($q) use ($producto_id) {
            $q->where("producto_id", $producto_id);
        });

        $cliente_servicios->when(isset($estado) && trim($estado) != '', function ($q) use ($estado) {
            $q->where("estado", $estado);
        });

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $cliente_servicios->orderBy($value[0], $value[1]);
            }
        }


        $cliente_servicios = $cliente_servicios->paginate($length, ['*'], 'page', $page);
        return $cliente_servicios;
    }

    /**
     * Crear cliente_servicio
     *
     * @param array $datos
     * @return ClienteServicio
     */
    public function crear(array $datos, VentaDetalle $venta_detalle): ClienteServicio
    {
        // VERIFICAR CLIENTE
        $cliente = Cliente::findOrFail($datos["cliente_id"]);

        // OBTENER PRODUCTO
        $producto = Producto::findOrFail($venta_detalle->producto_id);

        if ($producto->tipo != 'SERVICIO') {
            throw new Exception("El producto seleccionado no es un SERVICIO.");
        }

        // VERIFICAR FECHA DE INICIO
        if (empty($datos["fecha_inicio"])) {
            throw new Exception("Debes registrar la fecha de inicio del servicio.");
        }

        $fecha_inicio = Carbon::parse($datos["fecha_inicio"])->format('Y-m-d');

        // CALCULAR FECHA DE FINALIZACIÓN
        $fecha_fin = null;
        $indefinido = (int) $producto->indefinido;

        if ($indefinido == 0) {
            if ((int) $producto->duracion_dias <= 0) {
                throw new Exception("El servicio no tiene una duración válida.");
            }

            // Respetar la fecha modificada desde el formulario.
            // Si no se envía, calcular según la duración del producto.
            if (!empty($datos["fecha_fin"])) {
                $fecha_fin = Carbon::parse($datos["fecha_fin"])->format('Y-m-d');
            } else {
                $fecha_fin = Carbon::parse($fecha_inicio)
                    ->addDays($producto->duracion_dias - 1)
                    ->format('Y-m-d');
            }

            if ($fecha_fin < $fecha_inicio) {
                throw new Exception("La fecha de finalización no puede ser anterior a la fecha de inicio.");
            }
        }

        // crear su usuario
        $user_cliente = $this->user_service->existeUserCliente($cliente->ci, $cliente->ci_exp);
        if (!$user_cliente) {
            $codigo = $cliente->id . '-' . $cliente->ci;
            $user_cliente = $this->user_service->crear([
                "codigo" => $codigo,
                "nombre" => mb_strtoupper($cliente->nombre),
                "paterno" => mb_strtoupper($cliente->paterno),
                "materno" => mb_strtoupper($cliente->materno),
                "ci" => $cliente->ci,
                "ci_exp" => $cliente->ci_exp,
                "correo" => $cliente->correo,
                "fono" => $cliente->fono,
                "tipo" => "CLIENTE",
                "acceso" => 1,
            ]);
        }

        // REGISTRAR SERVICIO DEL CLIENTE
        return ClienteServicio::create([
            "cliente_id" => $cliente->id,
            "producto_id" => $producto->id,
            "venta_detalle_id" => $venta_detalle->id,

            "fecha_inicio" => $fecha_inicio,
            "fecha_fin" => $fecha_fin,
            "indefinido" => $indefinido,

            "sesiones_totales" => $datos["sesiones_totales"] ?? null,
            "sesiones_utilizadas" => 0,

            "estado" => "ACTIVO",
            "observacion" => $datos["observacion"] ?? null,

            "fecha_registro" => Carbon::now("America/La_Paz")->format("Y-m-d"),
        ]);
    }

    public function actualizarEstados()
    {
        $hoy = Carbon::today();

        $resultado = [
            'activados' => 0,
            'finalizados' => 0,
        ];

        /*
    |--------------------------------------------------------------------------
    | 1. ACTIVAR O FINALIZAR SERVICIOS PENDIENTES
    |--------------------------------------------------------------------------
    */

        $pendientes = ClienteServicio::where('estado', 3)
            ->where('status', 1)
            ->whereDate('fecha_inicio', '<=', $hoy)
            ->get();

        foreach ($pendientes as $servicio) {

            $fecha_fin = $servicio->fecha_fin
                ? Carbon::parse($servicio->fecha_fin)
                : null;

            if ($fecha_fin && $fecha_fin->lt($hoy)) {

                $servicio->update([
                    'estado' => 0,
                ]);

                $resultado['finalizados']++;
            } else {

                $servicio->update([
                    'estado' => 1,
                ]);

                $resultado['activados']++;
            }
        }

        /*
    |--------------------------------------------------------------------------
    | 2. FINALIZAR SERVICIOS ACTIVOS VENCIDOS
    |--------------------------------------------------------------------------
    */

        $vencidos = ClienteServicio::where('estado', 1)
            ->where('status', 1)
            ->whereNotNull('fecha_fin')
            ->whereDate('fecha_fin', '<', $hoy)
            ->get();

        foreach ($vencidos as $servicio) {

            $servicio->update([
                'estado' => 0,
            ]);

            $resultado['finalizados']++;
        }

        return $resultado;
    }

    /**
     * Actualizar cliente_servicio
     *
     * @param array $datos
     * @param ClienteServicio $cliente_servicio
     * @return ClienteServicio
     */
    public function actualizar(array $datos, ClienteServicio $cliente_servicio): ClienteServicio
    {
        $old_cliente_servicio = clone $cliente_servicio;

        $cliente_servicio->update([
            "nombre" => mb_strtoupper($datos["nombre"]),
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA INSCRIPCIÓN", $old_cliente_servicio, $cliente_servicio->withoutRelations());

        return $cliente_servicio;
    }

    public function pausar(array $datos, ClienteServicio $cliente_servicio): ClienteServicio
    {
        // Bloqueamos la inscripción para evitar solicitudes simultáneas.
        $cliente_servicio = ClienteServicio::with('producto')
            ->lockForUpdate()
            ->findOrFail($cliente_servicio->id);

        // 1. La inscripción debe estar activa.
        if ($cliente_servicio->estado != 1) {
            throw ValidationException::withMessages([
                'error' => 'Solamente se pueden pausar cliente_servicioes activas.',
            ]);
        }

        // 2. No permitir otra pausa programada o activa.
        $existePausa = ClienteServicioPausa::where('cliente_servicio_id', $cliente_servicio->id)
            ->whereIn('estado', ['PROGRAMADA', 'ACTIVA'])
            ->exists();

        if ($existePausa) {
            throw ValidationException::withMessages([
                'error' => 'Esta inscripción ya tiene una pausa programada o activa.',
            ]);
        }

        // 3. Obtener y validar los datos.
        $hoy = today();

        $fechaInicioPausa = Carbon::parse($datos['fecha_pausa'])->startOfDay();

        $diasPausa = (int) $datos['dias_pausa'];

        $justificacion = $datos['justificacion_pausa'];

        if ($diasPausa < 1) {
            throw ValidationException::withMessages([
                'dias_pausa' => 'Los días de pausa deben ser mayores a cero.',
            ]);
        }

        // La pausa no puede comenzar antes de hoy.
        if ($fechaInicioPausa->lt($hoy)) {
            throw ValidationException::withMessages([
                'fecha_pausa' => 'La fecha de inicio de la pausa no puede ser anterior a hoy.',
            ]);
        }

        // La pausa no puede comenzar antes de la inscripción.
        $fechaInicioClienteServicio = Carbon::parse($cliente_servicio->fecha_inicio)->startOfDay();

        if ($fechaInicioPausa->lt($fechaInicioClienteServicio)) {
            throw ValidationException::withMessages([
                'fecha_pausa' => 'La fecha de pausa no puede ser anterior al inicio de la inscripción.',
            ]);
        }

        // 4. Validaciones según el tipo de producto.
        $producto = $cliente_servicio->producto;

        if (!$producto) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró el producto asociado a la inscripción.',
            ]);
        }

        if ($producto->indefinido == 0) {

            // Producto de duración fija.
            if (!$cliente_servicio->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene una fecha de vencimiento registrada.',
                ]);
            }

            $fechaFinClienteServicio = Carbon::parse($cliente_servicio->fecha_fin)->startOfDay();

            if ($fechaInicioPausa->gt($fechaFinClienteServicio)) {
                throw ValidationException::withMessages([
                    'fecha_pausa' => 'La fecha de pausa debe estar dentro de la vigencia de la inscripción.',
                ]);
            }
        }

        // La fecha de finalización es inclusiva.
        // Ejemplo: 10 días desde el 10 hasta el 19 de diciembre.
        $fechaFinPausa = $fechaInicioPausa->copy()
            ->addDays($diasPausa - 1);

        // 5. Registrar la solicitud de pausa.
        $pausa = ClienteServicioPausa::create([
            'cliente_servicio_id' => $cliente_servicio->id,
            'fecha_solicitud' => $hoy->toDateString(),
            'fecha_inicio' => $fechaInicioPausa->toDateString(),
            'fecha_fin_pausa' => $fechaFinPausa->toDateString(),
            'dias_pausa' => $diasPausa,
            'justificacion' => $justificacion,
            'estado' => 'PROGRAMADA',
            'user_id' => Auth::id(),
        ]);

        // 6. Si comienza hoy, aplicar inmediatamente.
        if ($fechaInicioPausa->equalTo($hoy)) {

            $this->aplicarPausa($pausa);
        } else {

            // Si comienza en el futuro, solamente registramos la programación.
            // Todavía no modificamos la inscripción.
            $this->historialAccionService->registrarAccion(
                $this->modulo,
                'MODIFICACIÓN',
                'PROGRAMÓ UNA PAUSA DE INSCRIPCIÓN',
                clone $cliente_servicio,
                $cliente_servicio->withoutRelations()
            );
        }

        return $cliente_servicio->fresh();
    }

    public function aplicarPausa(ClienteServicioPausa $pausa): ClienteServicioPausa
    {
        // Bloquear la pausa para evitar que se aplique dos veces.
        $pausa = ClienteServicioPausa::lockForUpdate()
            ->findOrFail($pausa->id);

        if ($pausa->estado !== 'PROGRAMADA') {
            throw ValidationException::withMessages([
                'error' => 'Esta pausa ya fue aplicada, finalizada o cancelada.',
            ]);
        }

        $hoy = today();

        $fechaInicioPausa = Carbon::parse($pausa->fecha_inicio)->startOfDay();

        // No aplicar una pausa antes de su fecha programada.
        if ($fechaInicioPausa->gt($hoy)) {
            throw ValidationException::withMessages([
                'error' => 'Todavía no corresponde aplicar esta pausa.',
            ]);
        }

        // Bloquear la inscripción.
        $cliente_servicio = ClienteServicio::with('producto')
            ->lockForUpdate()
            ->findOrFail($pausa->cliente_servicio_id);

        if ($cliente_servicio->estado != 1) {
            throw ValidationException::withMessages([
                'error' => 'La inscripción ya no se encuentra activa.',
            ]);
        }

        $producto = $cliente_servicio->producto;

        if (!$producto) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró el producto de la inscripción.',
            ]);
        }

        // Guardar el estado anterior para el historial.
        $oldClienteServicio = clone $cliente_servicio;

        // 1. Productos de duración fija.
        if ($producto->indefinido == 0) {

            if (!$cliente_servicio->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene fecha de vencimiento.',
                ]);
            }

            $fechaFinAnterior = Carbon::parse($cliente_servicio->fecha_fin)->startOfDay();

            // Verificar nuevamente la vigencia al momento de aplicar la pausa.
            if ($fechaInicioPausa->gt($fechaFinAnterior)) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción venció antes de comenzar la pausa programada.',
                ]);
            }

            // Calcular los días restantes, incluyendo el día de inicio y vencimiento.
            $diasRestantes = $fechaInicioPausa->diffInDays($fechaFinAnterior) + 1;

            // Extender la fecha de vencimiento por los días de pausa.
            $fechaFinNueva = $fechaFinAnterior->copy()
                ->addDays($pausa->dias_pausa - 1);

            // Actualizar la inscripción.
            $cliente_servicio->dias_restantes = $diasRestantes;
            $cliente_servicio->fecha_fin = $fechaFinNueva->toDateString();

            // Guardar los datos históricos de la pausa.
            $pausa->dias_restantes = $diasRestantes;
            $pausa->fecha_fin_anterior = $fechaFinAnterior->toDateString();
            $pausa->fecha_fin_nueva = $fechaFinNueva->toDateString();
        }

        // 2. Productos indefinidos.
        // No modificamos fecha_fin ni dias_restantes.

        // 3. Actualizar el estado de la inscripción.
        $cliente_servicio->estado = 2;
        $cliente_servicio->save();

        // 4. Actualizar el historial de pausas.
        $pausa->estado = 'ACTIVA';
        $pausa->fecha_aplicacion = now();
        $pausa->user_aplicacion_id = Auth::id();

        $pausa->save();

        // 5. Registrar la acción.
        $this->historialAccionService->registrarAccion(
            $this->modulo,
            'MODIFICACIÓN',
            'PAUSÓ UNA INSCRIPCIÓN',
            $oldClienteServicio,
            $cliente_servicio->withoutRelations()
        );

        return $pausa->fresh();
    }

    /**
     * Eliminar cliente_servicio
     *
     * @param ClienteServicio $cliente_servicio
     * @return boolean
     */
    public function eliminar(ClienteServicio $cliente_servicio): bool|Exception
    {
        $old_cliente_servicio = clone $cliente_servicio;
        $usos = Producto::where("cliente_servicio_id", $cliente_servicio->id)->count();
        if ($usos > 0) {
            throw new Exception("No se puede eliminar este tipo de documento porque está siendo utilizado por $usos productos.");
        }

        $cliente_servicio->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA INSCRIPCIÓN", $old_cliente_servicio, $cliente_servicio);

        return true;
    }
}
