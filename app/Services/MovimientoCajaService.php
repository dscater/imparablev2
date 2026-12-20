<?php

namespace App\Services;

use App\Models\AperturaCaja;
use App\Models\CertificadoDetalle;
use App\Models\MetodoPago;
use App\Models\MovimientoCaja;
use App\Models\MovimientoMetodo;
use App\Models\Sucursal;
use App\Services\HistorialAccionService;
use Carbon\Carbon;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class MovimientoCajaService
{
    private $modulo = "MOVIMIENTO DE CAJAS";

    public function __construct(private HistorialAccionService $historialAccionService) {}

    public function listado(): Collection
    {
        $movimiento_cajas = MovimientoCaja::select("movimiento_cajas.*")
            ->where("status", 1);

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $movimiento_cajas->where("sucursal_id", Auth::user()->sucursal_id);
        }
        $movimiento_cajas = $movimiento_cajas->get();
        return $movimiento_cajas;
    }


    public function reporteMovimientos(
        $fecha_ini,
        $fecha_fin,
        $sucursal_id,
        $user_id,

    ) {
        $movimiento_cajas = MovimientoCaja::select("movimiento_cajas.*")
            ->where("status", 1);

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $movimiento_cajas->where("sucursal_id", Auth::user()->sucursal_id);
        }
        if ($fecha_ini && $fecha_fin) {
            $movimiento_cajas->whereBetween("fecha", [$fecha_ini, $fecha_fin]);
        }

        if ($sucursal_id && $sucursal_id != 'todos') {
            $movimiento_cajas->where("sucursal_id", $sucursal_id);
        }

        if ($user_id && $user_id != 'todos') {
            $movimiento_cajas->where("user_id", $user_id);
        }

        $movimiento_cajas = $movimiento_cajas->get();
        return $movimiento_cajas;
    }

    public function resumen_movimientos(
        $user_id = "",
        $sucursal_id = "",
        $fecha_ini = "",
        $fecha_fin = "",
    ) {
        $movimientos = MovimientoCaja::select("movimiento_cajas.*")
            ->where("status", 1);


        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $movimientos->where("sucursal_id", Auth::user()->sucursal_id);
        }

        if ($user_id) {
            $movimientos->where("user_id", $user_id);
        }

        if ($sucursal_id) {
            $movimientos->where("sucursal_id", $sucursal_id);
        }

        if ($fecha_ini && $fecha_fin) {
            $movimientos->whereBetween("fecha", [$fecha_ini, $fecha_fin]);
        }

        $ingresos = (clone $movimientos)
            ->where("tipo_movimiento", "INGRESO")
            ->sum("monto_total");


        $egresos = (clone $movimientos)
            ->where("tipo_movimiento", "EGRESO")
            ->sum("monto_total");


        $total_caja = $ingresos - $egresos;
        $total_caja = number_format($total_caja, 2, ".", "");
        return [
            "ingresos" => $ingresos,
            "egresos" => $egresos,
            "total_caja" => $total_caja,
        ];
    }

    /**
     * Lista de movimiento_cajas paginado con filtros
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
        $user_id = "",
        $sucursal_id = "",
        $fecha_ini = "",
        $fecha_fin = "",
        array $orderBy = []
    ): LengthAwarePaginator {
        $movimiento_cajas = MovimientoCaja::with([
            "sucursal:id,nombre",
            "sucursal:id,nombre",
            "user:id,nombre,paterno,materno",
        ])
            ->select("movimiento_cajas.*")
            ->where("status", 1);

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $movimiento_cajas->where("sucursal_id", Auth::user()->sucursal_id);
        }

        if ($user_id) {
            $movimiento_cajas->where("user_id", $user_id);
        }

        if ($sucursal_id) {
            $movimiento_cajas->where("sucursal_id", $sucursal_id);
        }

        if ($fecha_ini && $fecha_fin) {
            $movimiento_cajas->whereBetween("fecha", [$fecha_ini, $fecha_fin]);
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $movimiento_cajas->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $movimiento_cajas->orderBy($value[0], $value[1]);
            }
        }


        $movimiento_cajas = $movimiento_cajas->paginate($length, ['*'], 'page', $page);
        return $movimiento_cajas;
    }


    public function crear($datos)
    {
        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");

        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);

        $movimiento_metodos = $datos["movimiento_metodos"] ?? [];

        if (empty($movimiento_metodos)) {
            throw new Exception("Debes agregar al menos un método de pago.");
        }

        // Calcular el total en centavos para evitar errores de decimales
        $totalCentavos = collect($movimiento_metodos)->sum(
            fn($item) => (int) round(((float) $item["monto"]) * 100)
        );

        if ($totalCentavos <= 0) {
            throw new Exception("El monto total debe ser mayor a cero.");
        }

        $monto_total = number_format($totalCentavos / 100, 2, ".", "");

        // Obtener métodos de pago
        $idsMetodos = collect($movimiento_metodos)
            ->pluck("metodo_pago_id");

        $metodosDb = MetodoPago::query()
            ->whereIn("id", $idsMetodos)
            ->get()
            ->keyBy("id");

        if ($metodosDb->count() !== $idsMetodos->unique()->count()) {
            throw new Exception("Uno o más métodos de pago no son válidos.");
        }

        // Crear movimiento
        if (!isset($datos["apertura_caja_id"]) || empty($datos["apertura_caja_id"])) {
            $aperturas = AperturaCaja::query()
                ->where('sucursal_id', $datos['sucursal_id'])
                ->where('user_id', Auth::user()->id)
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
            $datos["apertura_caja_id"] = $apertura->id;
        }

        $movimiento_caja = MovimientoCaja::create([
            "sucursal_id" => $datos["sucursal_id"],
            "apertura_caja_id" => $datos["apertura_caja_id"],
            "tipo" => $datos["tipo"],
            "modulo" => $datos["modulo"],
            "registro_id" => $datos["registro_id"] ?? null,
            "monto_total" => $monto_total,
            "tipo_movimiento" => $datos["tipo_movimiento"],
            "descripcion" => $datos["descripcion"] ?: $datos["tipo_movimiento"],
            "fecha" => $datos["fecha"] ?? $fecha_actual,
            "hora" => $datos["hora"] ?? $hora_actual,
            "user_id" => Auth::id(),
        ]);

        // Registrar métodos de pago
        foreach ($movimiento_metodos as $item) {
            $metodo = $metodosDb[$item["metodo_pago_id"]];

            MovimientoMetodo::create([
                "movimiento_caja_id" => $movimiento_caja->id,
                "metodo_pago_id" => $metodo->id,
                "monto" => $item["monto"],
                "afecta_efectivo" => $metodo->afecta_efectivo,
            ]);
        }

        // Registrar acción
        $descripcion_accion = "REGISTRO UN " .
            $datos["tipo_movimiento"] .
            " DE BS. " . $monto_total .
            " EN LA SUCURSAL " . $sucursal->nombre;

        // Registrar movimiento
        if ($movimiento_caja->tipo == "MOVIMIENTO DE CAJA") {
            $movimiento_caja->registro_id = $movimiento_caja->id;
            $movimiento_caja->save();
        }

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            "CREACIÓN",
            $descripcion_accion,
            $movimiento_caja,
            null
        );

        return $movimiento_caja;
    }



    public function actualizar($datos, MovimientoCaja $movimiento_caja)
    {
        // Guardar estado original para el historial
        $old_movimiento_caja = clone $movimiento_caja;

        $old_movimiento_caja->setRelation(
            'movimiento_metodos',
            $movimiento_caja->movimiento_metodos()
                ->with('metodo_pago')
                ->get()
        );

        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);

        // Obtener métodos de pago
        $movimiento_metodos = $datos["movimiento_metodos"] ?? [];

        if (empty($movimiento_metodos)) {
            throw new Exception("Debes agregar al menos un método de pago.");
        }

        // Calcular total en centavos
        $totalCentavos = collect($movimiento_metodos)->sum(
            fn($item) => (int) round(((float) $item["monto"]) * 100)
        );

        if ($totalCentavos <= 0) {
            throw new Exception("El monto total debe ser mayor a cero.");
        }

        $monto_total = number_format($totalCentavos / 100, 2, ".", "");

        // Obtener métodos de pago
        $idsMetodos = collect($movimiento_metodos)
            ->pluck("metodo_pago_id");

        $metodosDb = MetodoPago::query()
            ->whereIn("id", $idsMetodos)
            ->get()
            ->keyBy("id");

        if ($metodosDb->count() !== $idsMetodos->unique()->count()) {
            throw new Exception("Uno o más métodos de pago no son válidos.");
        }

        // Evitar cambiar la sucursal de una apertura de caja existente
        if (
            $movimiento_caja->apertura_caja_id &&
            (int) $movimiento_caja->sucursal_id !== (int) $datos["sucursal_id"]
        ) {
            throw ValidationException::withMessages([
                'sucursal_id' => 'No puedes cambiar la sucursal de un movimiento asociado a una apertura de caja.',
            ]);
        }

        // Actualizar movimiento principal
        $movimiento_caja->update([
            "sucursal_id" => $datos["sucursal_id"],
            "tipo" => $datos["tipo"],
            "modulo" => $datos["modulo"],
            "registro_id" => $datos["registro_id"] ?? null,
            "monto_total" => $monto_total,
            "tipo_movimiento" => $datos["tipo_movimiento"],
            "descripcion" => !empty($datos["descripcion"])
                ? $datos["descripcion"]
                : $datos["tipo_movimiento"],
            // Se conserva la apertura de caja original
        ]);

        // Eliminar métodos de pago anteriores
        $movimiento_caja->movimiento_metodos()->delete();

        // Registrar nuevamente los métodos de pago
        foreach ($movimiento_metodos as $item) {
            $metodo = $metodosDb[$item["metodo_pago_id"]];

            $movimiento_caja->movimiento_metodos()->create([
                "metodo_pago_id" => $metodo->id,
                "monto" => $item["monto"],
                "afecta_efectivo" => $metodo->afecta_efectivo,
            ]);
        }

        // Mantener relación de registro cuando corresponde
        if ($movimiento_caja->tipo == "MOVIMIENTO DE CAJA") {
            $movimiento_caja->registro_id = $movimiento_caja->id;
            $movimiento_caja->save();
        }

        // Registrar acción
        $descripcion_accion = "MODIFICÓ UN " .
            $datos["tipo_movimiento"] .
            " DE BS. " . $monto_total .
            " EN LA SUCURSAL " . $sucursal->nombre;

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            "MODIFICACIÓN",
            $descripcion_accion,
            $movimiento_caja,
            $old_movimiento_caja
        );

        return $movimiento_caja;
    }


    public function eliminar(MovimientoCaja $movimiento_caja, $valida_movimiento = true): bool|Exception
    {
        $old_movimiento_caja = clone $movimiento_caja;

        if ($movimiento_caja->tipo != 'MOVIMIENTO DE CAJA' && $valida_movimiento) {
            throw new Exception("No se puede eliminar este registro porque se registro desde un módulo diferente a MOVIMIENTO DE CAJA");
        }
        $movimiento_caja->status = 0;
        $movimiento_caja->save();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UN MOVIMIENTO DE CAJA", $old_movimiento_caja, $movimiento_caja);

        return true;
    }
}
