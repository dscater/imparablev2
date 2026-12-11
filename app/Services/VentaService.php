<?php

namespace App\Services;

use App\Models\Sucursal;
use App\Models\Cliente;
use App\Models\IngresoDetalle;
use App\Models\MovimientoCaja;
use App\Models\Producto;
use App\Services\HistorialAccionService;
use App\Models\Venta;
use App\Models\User;
use App\Models\VentaCobro;
use App\Models\VentaDetalle;
use Carbon\Carbon;
use Illuminate\Http\UploadedFile;
use Exception;
use GuzzleHttp\Client;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Str;

class VentaService
{
    private $modulo = "VENTAS";

    public function __construct(
        // private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private KardexProductoService $kardex_producto_service,
        private ProductoService $producto_service,
        private ProductoSucursalService $producto_sucursal_service,
        private MovimientoCajaService $movimiento_caja_service,
        // private TipoVentaService $tipo_venta_service,
        private UserService $user_service,
        // private VentaLoteService $venta_lote_service,
        // private InscripcionService $inscripcion_service,
        private CajaService $cajaService,
        private ClienteServicioService $cliente_servicio_service
    ) {}

    public function listado($fecha_ini = null, $fecha_fin = null): Collection
    {
        $ventas = Venta::with([
            "sucursal:id,nombre",
            "cliente.tipo_documento",
            "user:id,nombre,paterno,materno",
        ])
            ->select("ventas.*")
            ->where("status", 1);
        if ($fecha_ini && $fecha_fin) {
            $ventas->whereBetween("fecha_registro", [$fecha_ini, $fecha_fin]);
        }



        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $ventas->where("sucursal_id", Auth::user()->sucursal_id);
        }

        $ventas = $ventas->get();
        return $ventas;
    }
    /**
     * Lista de ventas paginado con filtros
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
        $ventas = Venta::with([
            "sucursal:id,nombre",
            "sucursal:id,nombre",
            "cliente",
            "user:id,nombre,paterno,materno",
            "venta_metodos.metodo_pago:id,nombre",
        ])
            ->select("ventas.*")
            ->where("status", 1);


        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $ventas->where("sucursal_id", Auth::user()->sucursal_id);
        }

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $ventas->where("ventas.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $ventas->whereBetween("ventas.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $ventas->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $ventas->orderBy($value[0], $value[1]);
            }
        }


        $ventas = $ventas->paginate($length, ['*'], 'page', $page);
        return $ventas;
    }

    public function listadoPaginadoEliminados(int $length, int $page, string $search, array $columnsSerachLike = [], array $columnsFilter = [], array $columnsBetweenFilter = [], array $orderBy = []): LengthAwarePaginator
    {
        $ventas = Venta::with([
            "sucursal:id,nombre",
            "sucursal:id,nombre",
            "cliente.tipo_documento",
            "user:id,nombre,paterno,materno",
        ])
            ->select("ventas.*")
            ->where("status", 0);

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $ventas->where("ventas.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $ventas->whereBetween("ventas.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $ventas->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $ventas->orderBy($value[0], $value[1]);
            }
        }


        $ventas = $ventas->paginate($length, ['*'], 'page', $page);
        return $ventas;
    }

    /**
     * Crear venta
     *
     * @param array $datos
     * @return Venta
     */
    public function crear(array $datos): Venta
    {
        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);
        $cliente = Cliente::find($datos["cliente_id"]);

        if ($datos["tipo_venta"] == 'AL CONTADO') {
            if (empty($datos["venta_metodos"])) {
                throw new Exception("Debes agregar al menos un método de pago en una venta AL CONTADO");
            }
        }

        $venta_metodos = $datos["venta_metodos"] ?? [];
        $total_cancelado = array_sum(array_column($venta_metodos, "monto"));

        if ($datos["tipo_venta"] == 'AL CONTADO') {
            if ((float)$datos["total"] != (float)$total_cancelado || $datos["saldo"] > 0) {
                throw new Exception("El monto cancelado en venta AL CONTADO debe ser igual al total y el saldo debe ser 0");
            }
        }

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");
        $user = Auth::user();
        $venta = Venta::create([
            "sucursal_id" => $sucursal->id,
            "cliente_id" => $cliente ? $cliente->id : NULL,
            "nit_ci" => $cliente ? $cliente->full_ci : '0',
            "tipo_venta" => mb_strtoupper($datos["tipo_venta"]),
            "subtotal" => $datos["subtotal"],
            "descuento" => $datos["descuento"] ?? 0,
            "porcentaje_descuento" => $datos["porcentaje_descuento"] ?? 0,
            "total" => $datos["total"],
            "cancelado" => $total_cancelado,
            "saldo" => $datos["saldo"],
            "fecha" => $datos["fecha"] ?? $fecha_actual,
            "hora" => $datos["hora"] ?? $hora_actual,
            "fecha_registro" => $fecha_actual,
            "user_id" => $user->id,
        ]);

        $venta->codigo_venta = "V" . $venta->id;
        $venta->save();

        $datos_movimientos = array_map(function ($item) use ($venta) {
            return [
                "venta_id" => $venta->id,
                "metodo_pago_id" => $item["metodo_pago_id"],
                "monto" => $item["monto"],
            ];
        }, $venta_metodos);
        $venta->venta_metodos()->createMany($datos_movimientos);

        foreach ($datos["venta_detalles"] as $item) {
            $datos_venta_detalle = [
                "venta_id" => $venta->id,
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
                "precio" => $item["precio"],
                "descuento_uni" => $item["descuento_uni"],
                "porcen_du" => $item["porcen_du"],
                "descuento_promocion" => $item["descuento_promocion"],
                "porcen_promocion" => $item["porcen_promocion"],
                "tm_descuento_uni" => $item["tm_descuento_uni"],
                "tp_descuento_uni" => $item["tp_descuento_uni"],
                "descuento_total" => $item["descuento_total"],
                "porcen_dt" => $item["porcen_dt"],
                "precio_uni" => $item["precio_uni"],
                "precio_total" => $item["precio_total"],
                "total_sd" => $item["total_sd"],
                "total_uni" => $item["total_uni"],
                "desc_final_monto" => $item["desc_final_monto"],
                "desc_final_porcentaje" => $item["desc_final_porcentaje"],
                "costo_total" => 0,
                "total" => $item["total"],
            ];

            $venta_detalle = VentaDetalle::create($datos_venta_detalle);
            $producto = Producto::findOrFail($venta_detalle->producto_id);

            // VERIFICAR STOCK
            if ($producto->tipo == 'PRODUCTO') {
                $verifica_stock = $this->producto_service->verificaStockCantidad($venta->sucursal_id, $producto->id, $item["cantidad"]);

                if (!$verifica_stock[0]) {
                    throw new Exception("Stock insuficiente para el producto $producto->nombre. Disponible: $verifica_stock[1]");
                }
            }

            // REGISTRAR PROMOCIONES
            $detalle_promocions = $item["detalle_promocions"] ?? [];
            if ($detalle_promocions) {
                $datos_promociones = array_map(function ($elem) {
                    return [
                        "promocion_id" => $elem["promocion_id"],
                        "porcentaje_monto" => $elem["porcentaje_monto"],
                        "porcentaje" => $elem["porcentaje"],
                        "monto" => $elem["monto"],
                    ];
                }, $detalle_promocions);

                $venta_detalle->detalle_promocions()->createMany($datos_promociones);
            }

            // REGISTRAR EGRESO STOCK LOTE SI ES UN PRODUCTO
            if ($producto->tipo == 'PRODUCTO') {
                $salidasFIFO = $this->producto_sucursal_service->obtenerLotesFIFO(
                    sucursalId: $venta->sucursal_id,
                    productoId: $producto->id,
                    cantidadSolicitada: $venta_detalle->cantidad
                );
                $costoTotalVenta = 0;
                foreach ($salidasFIFO as $salida) {
                    $lote = IngresoDetalle::query()
                        ->whereKey($salida['ingreso_detalle_id'])
                        ->lockForUpdate()
                        ->firstOrFail();

                    $cantidadSalida = (float) $salida['cantidad'];

                    if ((float) $lote->disponible < $cantidadSalida) {
                        throw new \Exception(
                            "Stock insuficiente en el lote {$lote->ingreso_producto->codigo}."
                        );
                    }

                    $costoUnitario = (float) $lote->costo;
                    $costoTotal = $cantidadSalida * $costoUnitario;
                    $lote->update([
                        'cantidad_salida' => (float) $lote->cantidad_salida
                            + $cantidadSalida,

                        'disponible' => (float) $lote->disponible
                            - $cantidadSalida,
                    ]);

                    $venta_detalle->venta_lotes()->create([
                        'venta_id' => $venta->id,
                        'venta_detalle_id' => $venta_detalle->id,
                        'ingreso_detalle_id' => $lote->id,
                        'cantidad' => $cantidadSalida,
                        'costo_unitario' => $costoUnitario,
                        'costo_total' => $costoTotal,
                    ]);

                    $costoTotalVenta += $costoTotal;
                }

                $venta_detalle->update([
                    'costo_total' => $costoTotalVenta,
                ]);
            }

            // INSCRIPCIONES
            if ($producto->tipo == 'PLAN') {
                $datos_inscripcions = array_map(function ($elem) use ($venta, $venta_detalle, $producto, $fecha_actual, $hora_actual, $user) {
                    // crear su usuario
                    $cliente = Cliente::find($elem["cliente_id"]);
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

                    $fecha_fin = null;
                    if ($producto->indefinido == 0) {
                        $fecha_fin = Carbon::parse($elem["fecha_inicio"])
                            ->addDays($producto->duracion_dias - 1)
                            ->format('Y-m-d');
                    }
                    $dato_registro = [
                        "sucursal_id" => $venta->sucursal_id,
                        "user_cliente_id" => $user_cliente->id,
                        "cliente_id" => $cliente->id,
                        "producto_id" => $venta_detalle->producto_id,
                        "venta_detalle_id" => $venta_detalle->id,
                        "fecha_inicio" => $elem["fecha_inicio"],
                        "estado" => 1,
                        "dias_restantes" => $producto->duracion_dias,
                        "fecha_fin" => $fecha_fin,
                        "fecha" => $fecha_actual,
                        "hora" => $hora_actual,
                        "user_id" => $user->id,
                    ];
                    return $dato_registro;
                }, $item["inscripcions"]);

                $venta_detalle->inscripcions()->createMany($datos_inscripcions);
            }


            // SERVICIOS
            if ($producto->tipo == 'SERVICIO') {
                $datos_cliente_servicios = $item["cliente_servicios"] ?? [];
                // VERIFICAR QUE EXISTA UN BENEFICIARIO POR CADA UNIDAD
                if (count($datos_cliente_servicios) != (int) $item["cantidad"]) {
                    throw new Exception(
                        "Debes registrar un beneficiario por cada unidad del servicio {$producto->nombre}."
                    );
                }
                foreach ($datos_cliente_servicios as $elem) {

                    if (empty($elem["cliente_id"])) {
                        throw new Exception(
                            "Debes seleccionar un cliente para cada unidad del servicio {$producto->nombre}."
                        );
                    }

                    $this->cliente_servicio_service->crear(
                        $elem,
                        $venta_detalle
                    );
                }
            }
        }

        // MOVIMIENTO CAJA
        if ((float)$total_cancelado > 0) {
            $this->cajaService->registrarMovimiento(
                [
                    "sucursal_id" => $venta->sucursal_id,
                    "tipo" => "VENTA",
                    "modulo" => "Venta",
                    "registro_id" => $venta->id,
                    "monto_total" => $venta->cancelado,
                    "tipo_movimiento" => "INGRESO",
                    "descripcion" => "INGRESO POR VENTA",
                    "fecha" => $venta->fecha,
                    "hora" => $venta->hora,
                    "metodos" => $venta->venta_metodos->toArray()
                ],
                $user
            );
        }

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "CREACIÓN", "REGISTRO UNA VENTA", $venta, null, ["venta_detalles"]);

        return $venta;
    }

    /**
     * Actualizar venta
     *
     * @param array $datos
     * @param Venta $venta
     * @return Venta
     */
    public function actualizar(array $datos, Venta $venta): Venta
    {
        $old_venta = clone $venta;
        $old_venta = $old_venta->loadMissing(["venta_detalles"]);

        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);
        $cliente = Cliente::findOrFail($datos["cliente_id"]);

        $tipo_pago = '';
        if ((float)$datos["cancelado_efectivo"] > 0) {
            $tipo_pago = 'EFECTIVO';
        }
        if ((float)$datos["cancelado_qr"] > 0) {
            $tipo_pago = 'QR';
        }
        if ((float)$datos["cancelado_efectivo"] > 0 && (float)$datos["cancelado_qr"] > 0) {
            $tipo_pago = 'EFECTIVO-QR';
        }

        $total_cancelado = (float)($datos["cancelado_efectivo"] ?? 0) + (float)($datos["cancelado_qr"] ?? 0);

        // verificar cobros por venta
        if ($old_venta->tipo_venta == 'CRÉDITO') {
            $cobros = VentaCobro::where("venta_id", $venta->id)->count();
            if ($cobros > 0) {
                throw new Exception("No se puede eliminar la venta $venta->codigo_venta; porque tiene $cobros registrados");
            }
        }

        if ($datos["tipo_venta"] == 'AL CONTADO') {
            if ((float)$datos["total"] != (float)$total_cancelado || $datos["saldo"] > 0) {
                throw new Exception("El monto cancelado en venta AL CONTADO debe ser igual al total y el saldo debe ser 0");
            }

            if (!$datos["cancelado_efectivo"] && !$datos["cancelado_qr"]) {
                throw new Exception("No puedes dejar vacíos los campos EFECTIVO y QR");
            }

            if ((float)$datos["cancelado_efectivo"] <= 0 && (float)$datos["cancelado_qr"] <= 0) {
                throw new Exception("No puedes registrar EFECTIVO y QR con un valor menor o igual a 0");
            }
        }

        $venta->update([
            "sucursal_id" => $sucursal->id,
            "cliente_id" => $cliente->id,
            "tipo_documento_id" => $cliente->tipo_documento_id,
            "nit_ci" => $cliente->full_ci,
            "tipo_venta" => mb_strtoupper($datos["tipo_venta"]),
            "tipo_pago" => $tipo_pago ?? NULL,
            "subtotal" => $datos["subtotal"],
            "descuento" => $datos["descuento"] ?? 0,
            "porcentaje_descuento" => $datos["porcentaje_descuento"] ?? 0,
            "total" => $datos["total"],
            "cancelado_efectivo" => $datos["cancelado_efectivo"],
            "cancelado_qr" => $datos["cancelado_qr"],
            "total_cancelado" => $total_cancelado,
            "saldo" => $datos["saldo"],
        ]);

        foreach ($datos["venta_detalles"] as $item) {
            $datos_venta_detalle = [
                "venta_id" => $venta->id,
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
                "precio" => $item["precio"],
                "descuento_uni" => $item["descuento_uni"],
                "porcen_du" => $item["porcen_du"],
                "descuento_total" => $item["descuento_total"],
                "porcen_dt" => $item["porcen_dt"],
                "precio_final" => $item["precio_final"],
                "total" => $item["total"],
                "total_uni" => $item["total_uni"],
            ];

            $producto = Producto::findOrFail($item["producto_id"]);
            if ($item["id"] == 0) {
                // CREAR
                $venta_detalle = VentaDetalle::create($datos_venta_detalle);
                // VERIFICAR STOCK
                $verifica_stock = $this->producto_service->verificaStockCantidad($venta->sucursal_id, $producto->id, $item["cantidad"]);

                if (!$verifica_stock[0]) {
                    throw new Exception("Stock insuficiente para el producto $producto->nombre. Disponible: $verifica_stock[1]");
                }

                // REGISTRAR EGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $venta->sucursal_id,
                    "VENTA DE PRODUCTO",
                    "EGRESO",
                    NULL,
                    $producto,
                    $venta_detalle->cantidad,
                    $venta_detalle->precio_final,
                    "SALIDA POR VENTA",
                    "VentaDetalle",
                    $venta_detalle->id
                );
            } else {
                $venta_detalle = VentaDetalle::findOrFail($item["id"]);
                // REGISTRAR INGRESO STOCK POR MODIFICACIÓN $old_venta
                $this->kardex_producto_service->registrarMovimiento(
                    $old_venta->sucursal_id,
                    "VENTA DE PRODUCTO",
                    "INGRESO",
                    NULL,
                    $producto,
                    $venta_detalle->cantidad,
                    $venta_detalle->precio_final,
                    "INGRESO POR MODIFICACIÓN DE VENTA",
                    "VentaDetalle",
                    $venta_detalle->id,
                );

                $venta_detalle->update($datos_venta_detalle);

                // REGISTRAR EGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $venta->sucursal_id,
                    "VENTA DE PRODUCTO",
                    "EGRESO",
                    NULL,
                    $producto,
                    $venta_detalle->cantidad,
                    $venta_detalle->precio_final,
                    "SALIDA POR VENTA",
                    "VentaDetalle",
                    $venta_detalle->id
                );
            }
        }

        // ELIMINADOS
        if (isset($datos["eliminados"])) {
            foreach ($datos["eliminados"] as $id) {
                $venta_detalle = VentaDetalle::findOrFail($id);
                // REGISTRAR INGRESO STOCK POR ELIMINACIÓN
                $this->kardex_producto_service->registrarMovimiento(
                    $old_venta->sucursal_id,
                    "VENTA DE PRODUCTO",
                    "INGRESO",
                    NULL,
                    $producto,
                    $venta_detalle->cantidad,
                    $venta_detalle->precio_final,
                    "INGRESO POR MODIFICACIÓN DE VENTA",
                    "VentaDetalle",
                    $venta_detalle->id,
                );
                // $venta_detalle->status = 0;
                $venta_detalle->delete();
            }
        }

        // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
        $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
            ->where("sucursal_id", $old_venta->sucursal_id)
            ->where("tipo", "VENTA")
            ->where("modulo", "Venta")
            ->where("registro_id", $venta->id)
            ->get()->first();

        if ($movimiento_caja) {
            $movimiento_caja->status = 0;
            $movimiento_caja->save();
        }

        // MOVIMIENTO CAJA
        if ((float)$total_cancelado > 0) {
            $movimiento_caja = [
                "sucursal_id" => $venta->sucursal_id,
                "tipo" => "VENTA",
                "modulo" => "Venta",
                "registro_id" => $venta->id,
                "monto_efectivo" => $venta->cancelado_efectivo,
                "monto_qr" => $venta->cancelado_qr,
                "tipo_movimiento" => "INGRESO",
                "tipo_pago" => $venta->tipo_pago,
                "descripcion" => "INGRESO POR VENTA",
                "fecha" => $venta->fecha,
                "hora" => $venta->hora,
            ];
            $this->movimiento_caja_service->crear($movimiento_caja);
        }

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA VENTA", $old_venta, $venta->withoutRelations(), ["venta_detalles"]);

        return $venta;
    }

    public function restaurar(Venta $venta): bool|Exception
    {
        $old_venta = clone $venta;
        // verificar cobros por venta
        $cobros = VentaCobro::where("venta_id", $venta->id)->count();
        $cobros = VentaCobro::where("venta_id", $venta->id)->count();
        if ($cobros > 0) {
            foreach ($cobros as $item) {
                // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
                $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
                    ->where("sucursal_id", $old_venta->sucursal_id)
                    ->where("tipo", "COBRO POR VENTA DE PRODUCTOS")
                    ->where("modulo", "VentaCobro")
                    ->where("registro_id", $item->id)
                    ->get()->first();

                $movimiento_caja->status = 1;
                $movimiento_caja->save();
            }
        }
        foreach ($venta->venta_detalles as $venta_detalle) {
            $venta_detalle = VentaDetalle::findOrFail($venta_detalle->id);
            $producto = Producto::findOrFail($venta_detalle->producto_id);
            // REGISTRAR EGRESO STOCK POR ELIMINACIÓN
            $this->kardex_producto_service->registrarMovimiento(
                $old_venta->sucursal_id,
                "VENTA DE PRODUCTO",
                "EGRESO",
                NULL,
                $producto,
                $venta_detalle->cantidad,
                $venta_detalle->precio_final,
                "EGRESO POR RESTAURACIÓN DE VENTA",
                "VentaDetalle",
                $venta_detalle->id,
            );
            $venta_detalle->status = 1;
            $venta_detalle->save();
        }

        // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
        $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
            ->where("sucursal_id", $old_venta->sucursal_id)
            ->where("tipo", "VENTA")
            ->where("modulo", "Venta")
            ->where("registro_id", $venta->id)
            ->get()->first();

        if ($movimiento_caja) {
            $movimiento_caja->status = 1;
            $movimiento_caja->save();
        }

        $venta->status = 1;
        $venta->save();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "RESTAURÓ UNA VENTA", $old_venta, $venta, ["venta_detalles"]);

        return true;
    }

    /**
     * Eliminar venta
     *
     * @param Venta $venta
     * @return boolean
     */
    public function eliminar(Venta $venta): bool|Exception
    {
        $old_venta = clone $venta;
        // verificar cobros por venta
        $cobros = VentaCobro::where("venta_id", $venta->id)->count();
        if ($cobros > 0) {
            throw new Exception("No se puede eliminar la venta $venta->codigo_venta; porque tiene $cobros registrados");
        }
        foreach ($venta->venta_detalles as $venta_detalle) {
            $venta_detalle = VentaDetalle::findOrFail($venta_detalle->id);
            $producto = Producto::findOrFail($venta_detalle->producto_id);
            // REGISTRAR INGRESO STOCK POR ELIMINACIÓN
            $this->kardex_producto_service->registrarMovimiento(
                $old_venta->sucursal_id,
                "VENTA DE PRODUCTO",
                "INGRESO",
                NULL,
                $producto,
                $venta_detalle->cantidad,
                $venta_detalle->precio_final,
                "INGRESO POR ELIMINACIÓN DE VENTA",
                "VentaDetalle",
                $venta_detalle->id,
            );
            $venta_detalle->status = 0;
            $venta_detalle->save();
        }

        // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
        $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
            ->where("sucursal_id", $old_venta->sucursal_id)
            ->where("tipo", "VENTA")
            ->where("modulo", "Venta")
            ->where("registro_id", $venta->id)
            ->get()->first();

        if ($movimiento_caja) {
            $movimiento_caja->status = 0;
            $movimiento_caja->save();
        }

        $venta->status = 0;
        $venta->save();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA VENTA", $old_venta, $venta, ["venta_detalles"]);

        return true;
    }

    public function eliminar_permanente(Venta $venta): bool|Exception
    {
        $old_venta = clone $venta;
        $old_venta = $old_venta->loadMissing(["venta_detalles"]);
        // verificar cobros por venta
        $cobros = VentaCobro::where("venta_id", $venta->id)->count();
        if ($cobros > 0) {
            foreach ($cobros as $item) {
                // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
                $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
                    ->where("sucursal_id", $old_venta->sucursal_id)
                    ->where("tipo", "COBRO POR VENTA DE PRODUCTOS")
                    ->where("modulo", "VentaCobro")
                    ->where("registro_id", $item->id)
                    ->get()->first();

                $movimiento_caja->delete();
                $item->delete();
            }
        }

        foreach ($venta->venta_detalles_todos as $venta_detalle) {
            $venta_detalle = VentaDetalle::findOrFail($venta_detalle->id);
            $venta_detalle->delete();
        }

        // SI TIENE MOVIMIENTO DE CAJA ELIMINARLO Y REGISTRAR CON LOS NUEVOS DATOS
        $movimiento_caja = MovimientoCaja::where("sucursal_id", $old_venta->sucursal_id)
            ->where("sucursal_id", $old_venta->sucursal_id)
            ->where("tipo", "VENTA")
            ->where("modulo", "Venta")
            ->where("registro_id", $venta->id)
            ->get()->first();

        if ($movimiento_caja) {
            $movimiento_caja->delete();
        }

        $venta->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ PERMANENTEMENTE UNA VENTA", $old_venta, null, ["venta_detalles"]);

        return true;
    }
}
