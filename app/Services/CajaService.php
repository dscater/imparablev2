<?php

namespace App\Services;

use App\Models\Caja;
use App\Models\AperturaCaja;
use App\Models\MovimientoCaja;
use App\Models\MovimientoMetodo;
use App\Models\MetodoPago;
use Exception;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;

class CajaService
{
    private $modulo = "CAJAS";

    public function __construct(
        private HistorialAccionService $historialAccionService,
        private MovimientoCajaService $movimiento_caja_service
    ) {}

    /**
     * Registrar movimiento de caja.
     *
     * Debe ejecutarse dentro de una transacción.
     */
    public function registrarMovimiento(
        array $datos,
        $usuario
    ) {

        if (empty($datos['sucursal_id'])) {
            throw ValidationException::withMessages([
                'sucursal_id' => 'La sucursal es obligatoria.',
            ]);
        }

        /*
         * Buscar la apertura activa del usuario en la sucursal.
         * Se bloquea para evitar movimientos simultáneos sobre la misma apertura.
         */
        $aperturas = AperturaCaja::query()
            ->where('sucursal_id', $datos['sucursal_id'])
            ->where('user_id', $usuario->id)
            ->where('status', 1)
            ->lockForUpdate()
            ->get();

        if ($aperturas->isEmpty()) {
            throw ValidationException::withMessages([
                'caja_id' => 'El usuario no tiene una apertura de caja activa en esta sucursal.',
            ]);
        }

        if ($aperturas->count() > 1) {
            throw ValidationException::withMessages([
                'caja_id' => 'El usuario tiene más de una apertura activa en esta sucursal.',
            ]);
        }

        $apertura = $aperturas->first();

        /*
         * Bloquear la caja asociada a la apertura.
         */
        $caja = Caja::query()
            ->whereKey($apertura->caja_id)
            ->lockForUpdate()
            ->first();

        if (!$caja) {
            throw ValidationException::withMessages([
                'caja_id' => 'La caja asociada a la apertura no existe.',
            ]);
        }

        if (!$caja->status) {
            throw ValidationException::withMessages([
                'caja_id' => 'La caja se encuentra inactiva.',
            ]);
        }

        /*
         * Validar autorización sobre la sucursal.
         */
        // Gate::forUser($usuario)->authorize(
        //     'operar-sucursal',
        //     $caja->sucursal_id
        // );

        $metodos = $datos['metodos'] ?? [];

        if (empty($metodos)) {
            throw ValidationException::withMessages([
                'metodos' => 'Debe registrar al menos un método de pago.',
            ]);
        }

        $idsMetodos = collect($metodos)
            ->pluck('metodo_pago_id');

        if ($idsMetodos->contains(null)) {
            throw ValidationException::withMessages([
                'metodos' => 'Cada método debe tener un método de pago válido.',
            ]);
        }

        if ($idsMetodos->unique()->count() !== $idsMetodos->count()) {
            throw ValidationException::withMessages([
                'metodos' => 'No debe repetir métodos de pago. Agrupe sus importes.',
            ]);
        }

        $metodosDb = MetodoPago::query()
            ->whereIn('id', $idsMetodos)
            ->get()
            ->keyBy('id');

        if ($metodosDb->count() !== $idsMetodos->count()) {
            throw ValidationException::withMessages([
                'metodos' => 'Uno o varios métodos de pago no existen.',
            ]);
        }

        $sumaMetodosCentavos = 0;

        foreach ($metodos as $item) {
            $monto = (float) $item['monto'];

            if ($monto <= 0) {
                throw ValidationException::withMessages([
                    'metodos' => 'Los importes deben ser mayores a cero.',
                ]);
            }

            $sumaMetodosCentavos += (int) round($monto * 100);
        }

        $montoTotalCentavos = (int) round(
            ((float) $datos['monto_total']) * 100
        );

        if ($sumaMetodosCentavos !== $montoTotalCentavos) {
            throw ValidationException::withMessages([
                'metodos' => 'La suma de los métodos no coincide con el monto total.',
            ]);
        }

        $tipoMovimiento = strtoupper($datos['tipo_movimiento'] ?? '');

        if (!in_array($tipoMovimiento, ['INGRESO', 'EGRESO'], true)) {
            throw ValidationException::withMessages([
                'tipo_movimiento' => 'Tipo de movimiento inválido.',
            ]);
        }

        $montoTotal = $montoTotalCentavos / 100;

        $movimiento = $this->movimiento_caja_service->crear([
            'sucursal_id' => $caja->sucursal_id,
            'apertura_caja_id' => $apertura->id,
            'tipo' => $datos['tipo'] ?? null,
            'modulo' => $datos['modulo'] ?? null,
            'registro_id' => $datos['registro_id'] ?? null,
            'monto_total' => $montoTotal,
            'tipo_movimiento' => $tipoMovimiento,
            'descripcion' => $datos['descripcion'] ?? null,
            'fecha' => $datos['fecha'] ?? now()->toDateString(),
            'hora' => $datos['hora'] ?? now()->format('H:i:s'),
            'user_id' => $usuario->id,
            'status' => 1,
            "movimiento_metodos" => $datos["metodos"],
        ]);

        // foreach ($metodos as $item) {
        //     $metodo = $metodosDb[$item['metodo_pago_id']];

        //     MovimientoMetodo::create([
        //         'movimiento_caja_id' => $movimiento->id,
        //         'metodo_pago_id' => $metodo->id,
        //         'monto' => $item['monto'],
        //         'afecta_efectivo' => $metodo->afecta_efectivo,
        //     ]);
        // }

        return $movimiento;
    }

    public function listado($sucursal_ids = [], $sucursal_id = null)
    {
        $cajas = Caja::select("cajas.*")
            ->with([
                'aperturaActiva.usuario',
                'sucursal:id,nombre',
            ]);


        $user = Auth::user()->append("sucursal_ids");
        if ($user->tipo == 'EMPLEADO') {
            $cajas->whereIn('sucursal_id', $user->sucursal_ids);
        }
        $cajas->whereIn('sucursal_id', $sucursal_ids);


        if (!empty($sucursal_id)) {
            $cajas->where('sucursal_id', $sucursal_id);
        }


        $cajas->where('status', true)
            ->orderBy('nombre');


        $cajas = $cajas->get();
        return $cajas;
    }

    public function miApertura($sucursal_id = null): AperturaCaja|null
    {
        $apertura_caja = AperturaCaja::with([
            'caja.sucursal',
        ]);

        $user = Auth::user()->append("sucursal_ids");
        if ($user->tipo == 'EMPLEADO') {
            $apertura_caja->whereIn('sucursal_id', $user->sucursal_ids);
        }


        if (!empty($sucursal_id)) {
            $apertura_caja->where('sucursal_id', $sucursal_id);
        }

        $apertura_caja = $apertura_caja->where('user_id', $user->id)
            ->where('status', true)
            ->first();

        return $apertura_caja;
    }
    /**
     * Lista de cajas paginado con filtros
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
        $cajas = Caja::select("cajas.*");

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $cajas->where("cajas.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $cajas->whereBetween("cajas.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $cajas->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $cajas->orderBy($value[0], $value[1]);
            }
        }


        $cajas = $cajas->paginate($length, ['*'], 'page', $page);
        return $cajas;
    }

    /**
     * Crear caja
     *
     * @param array $datos
     * @return Caja
     */
    public function crear(array $datos): Caja
    {
        $caja = Caja::create([
            'sucursal_id' => $datos['sucursal_id'],
            'nombre' => mb_strtoupper(trim($datos['nombre'])),
            'descripcion' => $datos['descripcion'] ?? null,
            'status' => true,
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "CREACIÓN", "REGISTRO UNA CAJA", $caja);

        return $caja;
    }

    /**
     * Actualizar caja
     *
     * @param array $datos
     * @param Caja $caja
     * @return Caja
     */
    public function actualizar(array $datos, Caja $caja): Caja
    {
        $old_caja = clone $caja;
        if (
            !$datos['status'] &&
            $caja->aperturaActiva()->exists()
        ) {
            throw new \Exception(
                'No puede desactivar una caja que tiene una sesión abierta.'
            );
        }

        $caja->update([
            'sucursal_id' => $datos['sucursal_id'],
            'nombre' => mb_strtoupper(trim($datos['nombre'])),
            'descripcion' => $datos['descripcion'] ?? null,
            'status' => $datos['status'],
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA CAJA", $old_caja, $caja->withoutRelations());

        return $caja;
    }

    /**
     * Eliminar caja
     *
     * @param Caja $caja
     * @return boolean
     */
    public function eliminar(Caja $caja): bool|Exception
    {
        $old_caja = clone $caja;
        $usos = Producto::where("caja_id", $caja->id)->count();
        if ($usos > 0) {
            throw new Exception("No se puede eliminar este tipo de documento porque está siendo utilizado por $usos productos.");
        }

        $caja->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA CAJA", $old_caja, $caja);

        return true;
    }
}
