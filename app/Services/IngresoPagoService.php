<?php

namespace App\Services;

use App\Services\HistorialAccionService;
use App\Models\IngresoPago;
use App\Models\IngresoProducto;
use App\Models\MovimientoCaja;
use App\Models\Producto;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class IngresoPagoService
{
    private $modulo = "PAGOS DE INGRESO DE PRODUCTOS";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private CajaService $caja_service
    ) {}

    public function listado($ingreso_producto_id = null): Collection
    {
        $ingreso_pagos = IngresoPago::with([
            "sucursal:id,nombre",
            "almacen:id,nombre",
            "proveedor:id,nombre",
            "user:id,nombre,paterno,materno",
        ])
            ->select("ingreso_pagos.*");
        if ($ingreso_producto_id) {
            $ingreso_pagos->where("ingreso_producto_id", $ingreso_producto_id);
        }

        $ingreso_pagos = $ingreso_pagos->get();
        return $ingreso_pagos;
    }
    /**
     * Lista de ingreso_pagos paginado con filtros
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
        $ingreso_pagos = IngresoPago::select("ingreso_pagos.*");

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $ingreso_pagos->where("ingreso_pagos.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $ingreso_pagos->whereBetween("ingreso_pagos.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $ingreso_pagos->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $ingreso_pagos->orderBy($value[0], $value[1]);
            }
        }


        $ingreso_pagos = $ingreso_pagos->paginate($length, ['*'], 'page', $page);
        return $ingreso_pagos;
    }

    /**
     * Crear ingreso_pago
     *
     * @param array $datos
     * @return IngresoPago
     */
    public function crear(array $datos): IngresoPago
    {
        $user = Auth::user();

        /*
    |--------------------------------------------------------------------------
    | OBTENER COMPRA Y BLOQUEAR SALDO
    |--------------------------------------------------------------------------
    */

        $ingreso_producto = IngresoProducto::query()
            ->lockForUpdate()
            ->findOrFail($datos["ingreso_producto_id"]);

        $cobro_metodos = $datos["venta_metodos"] ?? [];

        if (empty($cobro_metodos)) {
            throw new Exception("Debes agregar al menos un método de pago.");
        }

        /*
    |--------------------------------------------------------------------------
    | CALCULAR MONTO TOTAL
    |--------------------------------------------------------------------------
    */

        $monto_total = (float) array_sum(
            array_column($cobro_metodos, "monto")
        );

        if ($monto_total <= 0) {
            throw new Exception("El monto del pago debe ser mayor a 0.");
        }

        /*
    |--------------------------------------------------------------------------
    | VERIFICAR SALDO
    |--------------------------------------------------------------------------
    */

        if ($monto_total > (float) $ingreso_producto->saldo) {
            throw new Exception(
                "El monto pagado no puede ser mayor al saldo actual de {$ingreso_producto->saldo}."
            );
        }

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");

        /*
    |--------------------------------------------------------------------------
    | REGISTRAR PAGO
    |--------------------------------------------------------------------------
    */

        $ingreso_pago = IngresoPago::create([
            "sucursal_id" => $ingreso_producto->sucursal_id,
            "ingreso_producto_id" => $ingreso_producto->id,
            "proveedor_id" => $ingreso_producto->proveedor_id,
            "monto" => $monto_total,
            "fecha" => $fecha_actual,
            "hora" => $hora_actual,
            "user_id" => $user->id,
        ]);

        /*
    |--------------------------------------------------------------------------
    | REGISTRAR MÉTODOS DE PAGO
    |--------------------------------------------------------------------------
    */

        $datos_metodos = array_map(function ($item) use ($ingreso_pago) {
            return [
                "ingreso_producto_id" => $ingreso_pago->ingreso_producto_id,
                "ingreso_pago_id" => $ingreso_pago->id,
                "metodo_pago_id" => $item["metodo_pago_id"],
                "monto" => $item["monto"],
            ];
        }, $cobro_metodos);

        $ingreso_pago->ingreso_pago_metodos()->createMany($datos_metodos);

        /*
    |--------------------------------------------------------------------------
    | ACTUALIZAR SALDOS DE LA COMPRA
    |--------------------------------------------------------------------------
    */

        $total_cancelado = (float) $ingreso_producto
            ->ingreso_pagos()
            ->sum("monto");

        $nuevo_saldo = (float) $ingreso_producto->total - $total_cancelado;

        if ($nuevo_saldo < 0) {
            throw new Exception(
                "No se pudo realizar el registro porque el saldo calculado es menor a 0."
            );
        }

        $ingreso_producto->update([
            "total_cancelado" => $total_cancelado,
            "saldo" => $nuevo_saldo,
        ]);

        /*
    |--------------------------------------------------------------------------
    | REGISTRAR EGRESO DE CAJA
    |--------------------------------------------------------------------------
    */

        $ingreso_pago->load("ingreso_pago_metodos.metodo_pago");

        $movimiento_caja = [
            "sucursal_id" => $ingreso_pago->sucursal_id,
            "tipo" => "PAGO POR COMPRA DE PRODUCTOS",
            "modulo" => "IngresoPago",
            "registro_id" => $ingreso_pago->id,
            "monto_total" => $ingreso_pago->monto,
            "tipo_movimiento" => "EGRESO",
            "descripcion" => "PAGO POR COMPRA DE PRODUCTOS",
            "fecha" => $ingreso_pago->fecha,
            "hora" => $ingreso_pago->hora,
            "metodos" => $ingreso_pago->ingreso_pago_metodos
                ->map(fn($item) => [
                    "metodo_pago_id" => $item->metodo_pago_id,
                    "monto" => $item->monto,
                ])
                ->values()
                ->toArray(),
        ];

        $this->caja_service->registrarMovimiento($movimiento_caja, $user);

        /*
    |--------------------------------------------------------------------------
    | REGISTRAR HISTORIAL
    |--------------------------------------------------------------------------
    */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            "CREACIÓN",
            "REGISTRÓ UN PAGO POR COMPRA DE PRODUCTOS",
            $ingreso_pago,
            null,
            ["ingreso_pago_metodos"]
        );

        return $ingreso_pago;
    }

    /**
     * Actualizar ingreso_pago
     *
     * @param array $datos
     * @param IngresoPago $ingreso_pago
     * @return IngresoPago
     */
    public function actualizar(array $datos, IngresoPago $ingreso_pago): IngresoPago
    {
        $old_ingreso_pago = clone $ingreso_pago;

        if (!$datos["monto_efectivo"] && !$datos["monto_qr"]) {
            throw new Exception("No puedes dejar vacíos los campos EFECTIVO y QR");
        }

        if ((float)$datos["monto_efectivo"] <= 0 && (float)$datos["monto_qr"] <= 0) {
            throw new Exception("No puedes registrar EFECTIVO y QR con un valor menor o igual a 0");
        }

        $tipo_pago = 'EFECTIVO';
        if ((float)$datos["monto_qr"] > 0) {
            $tipo_pago = 'QR';
        }
        if ((float)$datos["monto_efectivo"] > 0 && (float)$datos["monto_qr"] > 0) {
            $tipo_pago = 'EFECTIVO-QR';
        }

        $monto_total = (float)($datos["monto_efectivo"] ?? 0) + (float)($datos["monto_qr"] ?? 0);

        $ingreso_pago->update([
            "sucursal_id" => $datos["sucursal_id"],
            "almacen_id" => $datos["almacen_id"],
            "ingreso_producto_id" => $datos["ingreso_producto_id"],
            "proveedor_id" => $datos["proveedor_id"],
            "monto_efectivo" => $datos["monto_efectivo"],
            "monto_qr" => $datos["monto_qr"],
            "monto_total" => $monto_total,
            // "fecha" => date("Y-m-d"),
            // "hora" => date("H:i:s"),
            // "user_id" => Auth::user()->id,
        ]);
        $cancelado = $ingreso_pago->ingreso_producto->total_cancelado;
        $monto_total_cancelado = IngresoPago::where("id", "!=", $ingreso_pago->id)
            ->where("ingreso_producto_id", $ingreso_pago->ingreso_producto_id)
            ->sum("monto_total");
        $monto_total_cancelado = (float)$monto_total_cancelado + (float)$ingreso_pago->monto_total + (float)$cancelado;

        $ingreso_producto = IngresoProducto::findOrFail($ingreso_pago->ingreso_producto_id);
        if ((float)$monto_total_cancelado > (float)$ingreso_pago->ingreso_producto->total) {
            throw new Exception("El monto cancelado no puede ser mayor al total de la compra " . $ingreso_pago->ingreso_producto->total);
        }

        // DATOS CAJA
        $datos_movimiento_caja = [
            "sucursal_id" => $ingreso_pago->sucursal_id,
            "almacen_id" => $ingreso_pago->almacen_id,
            "tipo" => "PAGO POR COMPRA DE PRODUCTOS",
            "modulo" => "IngresoPago",
            "registro_id" => $ingreso_pago->id,
            "monto_qr" => $ingreso_pago->monto_qr,
            "monto_efectivo" => $ingreso_pago->monto_efectivo,
            "tipo_movimiento" => "EGRESO",
            "tipo_pago" => "EFECTIVO",
            "descripcion" => "PAGO POR COMPRA DE PRODUCTOS",
        ];

        // SALDO
        $ingreso_producto = $ingreso_pago->ingreso_producto;
        $ingreso_producto = $ingreso_pago->ingreso_producto;
        $ingreso_producto->cancelado_efectivo = (float)$ingreso_producto->ingreso_pagos->sum("monto_efectivo");
        $ingreso_producto->cancelado_qr = (float)$ingreso_producto->ingreso_pagos->sum("monto_qr");
        $ingreso_producto->total_cancelado = (float)$ingreso_producto->ingreso_pagos->sum("monto_total");
        $ingreso_producto->saldo = (float)$ingreso_producto->total - (float)$monto_total_cancelado;
        $ingreso_producto->save();
        if ($ingreso_producto->saldo < 0) {
            throw new Exception("No se pudo realizar el registro por que el saldo calculado es menor a 0");
        }

        $movimiento_caja = MovimientoCaja::where("registro_id", $ingreso_pago->id)
            ->where("modulo", "IngresoPago")
            ->where("tipo", "PAGO POR COMPRA DE PRODUCTOS")
            ->get()->first();

        $this->movimiento_caja_service->actualizar($datos_movimiento_caja, $movimiento_caja);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UN PAGO POR COMPRA DE PRODUCTOS", $old_ingreso_pago, $ingreso_pago->withoutRelations());

        return $ingreso_pago;
    }

    /**
     * Eliminar ingreso_pago
     *
     * @param IngresoPago $ingreso_pago
     * @return boolean
     */
    public function eliminar(IngresoPago $ingreso_pago): bool|Exception
    {
        $old_ingreso_pago = clone $ingreso_pago;
        $ingreso_producto = $ingreso_pago->ingreso_producto;

        $cancelado = $ingreso_pago->ingreso_producto->total_cancelado;
        $monto_total_cancelado = IngresoPago::where("id", "!=", $ingreso_pago->id)
            ->where("ingreso_producto_id", $ingreso_pago->ingreso_producto_id)
            ->sum("monto_total");
        $monto_total_cancelado = (float)$monto_total_cancelado + $cancelado;
        $ingreso_producto->saldo = (float)$ingreso_producto->total - (float)$monto_total_cancelado;
        $ingreso_producto->save();

        $movimiento_caja = MovimientoCaja::where("registro_id", $ingreso_pago->id)
            ->where("modulo", "IngresoPago")
            ->where("tipo", "PAGO POR COMPRA DE PRODUCTOS")
            ->get()->first();
        $this->movimiento_caja_service->eliminar($movimiento_caja, false);
        $ingreso_pago->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UN PAGO POR COMPRA DE PRODUCTOS", $old_ingreso_pago, null);

        return true;
    }
}
