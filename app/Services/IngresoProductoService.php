<?php

namespace App\Services;

use App\Models\Sucursal;
use App\Models\IngresoDetalle;
use App\Services\HistorialAccionService;
use App\Models\IngresoProducto;
use App\Models\IngresoRecepcion;
use App\Models\Producto;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Facades\DB;

class IngresoProductoService
{
    private $modulo = "INGRESO DE PRODUCTOS";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private KardexProductoService $kardex_producto_service,
        private MovimientoCajaService $movimiento_caja_service,
        private IngresoFaltanteService $ingreso_faltante_service
    ) {}

    public function listado(): Collection
    {
        $ingreso_productos = IngresoProducto::select("ingreso_productos.*");

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $ingreso_productos->where("sucursal_id", Auth::user()->sucursal_id);
        }

        $ingreso_productos = $ingreso_productos->get();
        return $ingreso_productos;
    }
    /**
     * Lista de ingreso_productos paginado con filtros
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
        $ingreso_productos = IngresoProducto::with([
            "sucursal:id,nombre",
            "proveedor:id,nombre",
            "tipo_ingreso:id,nombre",
        ])
            ->select("ingreso_productos.*")
            ->where("status", 1);

        if (Auth::user()->tipo != 'ADMINISTRACIÓN') {
            $ingreso_productos->where("sucursal_id", Auth::user()->sucursal_id);
        }

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $ingreso_productos->where("ingreso_productos.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $ingreso_productos->whereBetween("ingreso_productos.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $ingreso_productos->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $ingreso_productos->orderBy($value[0], $value[1]);
            }
        }


        $ingreso_productos = $ingreso_productos->paginate($length, ['*'], 'page', $page);
        return $ingreso_productos;
    }

    /**
     * Crear ingreso_producto
     *
     * @param array $datos
     * @return IngresoProducto
     */
    public function crear(array $datos): IngresoProducto
    {
        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);

        if ($datos["tipo_compra"] == 'AL CONTADO') {
            if (empty($datos["ingreso_metodos"])) {
                throw new Exception("Debes agregar al menos un método de pago en una compra AL CONTADO");
            }
        }

        $ingreso_metodos = $datos["ingreso_metodos"] ?? [];
        $total_cancelado = array_sum(array_column($ingreso_metodos, "monto"));

        if ($datos["tipo_compra"] == 'AL CONTADO') {
            if ((float)$datos["total"] != (float)$total_cancelado || $datos["saldo"] > 0) {
                throw new Exception("El monto cancelado en una compra AL CONTADO debe ser igual al total y el saldo debe ser 0");
            }
        }

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");
        $user = Auth::user();

        $ingreso_producto = IngresoProducto::create([
            "codigo" => mb_strtoupper($datos["codigo"]),
            "sucursal_id" => $sucursal->id,
            "tipo_ingreso_id" => $datos["tipo_ingreso_id"],
            "proveedor_id" => $datos["proveedor_id"],
            "descripcion" => mb_strtoupper($datos["descripcion"]) ?? NULL,
            "total" => $datos["total"],
            "cancelado" => $total_cancelado,
            "saldo" => $datos["saldo"],
            "tipo_compra" => mb_strtoupper($datos["tipo_compra"]),
            "fecha" => $datos["fecha"] ?? $fecha_actual,
            "hora" => $datos["hora"] ?? NULL,
            "fecha_registro" => $fecha_actual,
            "user_id" => $user->id,
        ]);

        if (!$ingreso_producto->codigo) {
            $ingreso_producto->codigo = $this->generarCodigoIngreso($ingreso_producto->id);
            $ingreso_producto->save();
        }

        $datos_movimientos = array_map(function ($item) use ($ingreso_producto) {
            return [
                "ingreso_producto_id" => $ingreso_producto->id,
                "metodo_pago_id" => $item["metodo_pago_id"],
                "monto" => $item["monto"],
            ];
        }, $ingreso_metodos);
        $ingreso_producto->ingreso_metodos()->createMany($datos_movimientos);

        foreach ($datos["ingreso_detalles"] as $item) {
            $dato_ingreso_detalle = [
                "sucursal_id" => $ingreso_producto->sucursal_id,
                "ingreso_producto_id" => $ingreso_producto->id,
                "tipo_ingreso_id" => $ingreso_producto->tipo_ingreso_id,
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
                "verificado" => NULL, // AÚN NO SE VERIFICO
                "faltantes" => NULL, // AÚN NO SE VERIFICO
                "respuesto" => NULL, // AÚN NO SE VERIFICO
                "observacion" => NULL, // AÚN NO SE VERIFICO
                "cantidad_fisica" => NULL, // AÚN NO SE VERIFICO
                "cantidad_salida" => NULL, // AÚN NO SE VERIFICO
                "disponible" => NULL, // AÚN NO SE VERIFICO
                "fecha_vencimiento" => $item["fecha_vencimiento"] ?? NULL,
                "costo" => $item["costo"],
                "subtotal" => $item["subtotal"],
            ];

            $ingreso_detalle = IngresoDetalle::create($dato_ingreso_detalle);

            // $producto = Producto::findOrFail($ingreso_detalle->producto_id);
            // REGISTRAR INGRESO STOCK
            // $this->kardex_producto_service->registrarMovimiento(
            //     $ingreso_producto->sucursal_id,
            //     $ingreso_producto->sucursal_id,
            //     "INGRESO DE PRODUCTO",
            //     "INGRESO",
            //     $ingreso_detalle->id,
            //     $producto,
            //     $ingreso_detalle->cantidad,
            //     $ingreso_detalle->costo,
            //     $ingreso_producto->descripcion,
            //     "IngresoDetalle",
            //     $ingreso_detalle->id
            // );
        }

        // REGISTRAR VALOR CANCELADO EN MOVIMIENTO DE CAJAS
        if ((float)$total_cancelado > 0) {
            $movimiento_caja = [
                "sucursal_id" => $ingreso_producto->sucursal_id,
                "tipo" => "COMPRA DE PRODUCTOS",
                "modulo" => "IngresoProducto",
                "registro_id" => $ingreso_producto->id,
                "monto_total" => $ingreso_producto->cancelado,
                "tipo_movimiento" => "EGRESO",
                "descripcion" => "COMPRA DE PRODUCTOS",
                "movimiento_metodos" => $ingreso_producto->ingreso_metodos->toArray()
            ];
            $this->movimiento_caja_service->crear($movimiento_caja);
        }

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "CREACIÓN", "REGISTRO UNA COMPRA DE PRODUCTOS", $ingreso_producto, null, ["ingreso_detalles"]);
        return $ingreso_producto;
    }

    public function generarCodigoIngreso($id)
    {
        $codigo = "L-" . $id;
        if ($id < 10) {
            $codigo = "L-0000" . $id;
        } elseif ($id < 100) {
            $codigo = "L-000" . $id;
        } elseif ($id < 1000) {
            $codigo = "L-00" . $id;
        } elseif ($id < 10000) {
            $codigo = "L-0" . $id;
        }

        return $codigo;
    }

    public function verificar(array $datos, IngresoProducto $ingreso_producto)
    {
        $fecha = Carbon::now('America/La_Paz');

        $total_recepciones = 0;

        foreach ($datos['ingreso_detalles_pendientes'] ?? [] as $detalle) {

            if (empty($detalle['ingreso_recepcions'])) {
                continue;
            }

            $ingreso_detalle = IngresoDetalle::where(
                'ingreso_producto_id',
                $ingreso_producto->id
            )
                ->whereKey($detalle['id'])
                ->lockForUpdate()
                ->firstOrFail();

            if ($ingreso_detalle->estado_ingreso === 'VERIFICADO') {
                throw new Exception(
                    "El producto {$ingreso_detalle->producto->nombre} ya fue verificado."
                );
            }

            $producto = $ingreso_detalle->producto;

            $total_verificado = 0;
            $subtotal_detalle = 0;

            foreach ($detalle['ingreso_recepcions'] as $recepcion) {

                $cantidad = round((float) $recepcion['cantidad'], 4);

                if ($cantidad <= 0) {
                    continue;
                }

                $sucursal = Sucursal::findOrFail(
                    $recepcion['sucursal_id']
                );

                $costo = round(
                    (float) (
                        ($recepcion['costo'] ?? '') !== ''
                        ? $recepcion['costo']
                        : $ingreso_detalle->costo
                    ),
                    2
                );

                $fecha_vencimiento =
                    $recepcion['fecha_vencimiento'] ?: null;

                $subtotal = round($cantidad * $costo, 2);

                $total_verificado += $cantidad;
                $subtotal_detalle += $subtotal;
                $total_recepciones++;

                $ingreso_recepcion = IngresoRecepcion::create([
                    'ingreso_producto_id' => $ingreso_producto->id,
                    'ingreso_detalle_id' => $ingreso_detalle->id,
                    'sucursal_id' => $sucursal->id,
                    'producto_id' => $producto->id,

                    'cantidad' => $cantidad,
                    'cantidad_fisica' => $cantidad,
                    'cantidad_salida' => 0,
                    'disponible' => $cantidad,

                    'costo' => $costo,
                    'subtotal' => $subtotal,
                    'fecha_vencimiento' => $fecha_vencimiento,

                    'tipo_origen' => 'INGRESO',
                    'tipo' => 'RECEPCION',
                    'fecha' => $fecha->format('Y-m-d'),
                    'hora' => $fecha->format('H:i:s'),
                    'user_id' => Auth::id(),
                ]);

                $this->kardex_producto_service->registrarMovimiento(
                    $sucursal->id,
                    'INGRESO DE PRODUCTO',
                    'INGRESO',
                    $ingreso_recepcion->id,
                    $producto,
                    $cantidad,
                    $costo,
                    $ingreso_producto->tipo_ingreso->nombre,
                    'IngresoRecepcion',
                    $ingreso_recepcion->id
                );
            }

            if ($total_verificado <= 0) {
                continue;
            }

            $total_verificado = round($total_verificado, 4);

            // // No permitir superar la cantidad solicitada.
            // if ($total_verificado > (float) $ingreso_detalle->cantidad) {
            //     throw new Exception(
            //         "La cantidad recibida del producto {$producto->nombre} supera la cantidad solicitada."
            //     );
            // }

            $faltantes = max(
                0,
                round(
                    (float) $ingreso_detalle->cantidad - $total_verificado,
                    4
                )
            );
            $excedente = max(
                0,
                round($total_verificado - (float) $ingreso_detalle->cantidad, 4)
            );

            $ingreso_detalle->update([
                'verificado' => $total_verificado,
                'faltantes' => $faltantes,
                'observacion' => $detalle['observacion'] ?? null,
                'cantidad_fisica' => $total_verificado,
                'cantidad_salida' => 0,
                'disponible' => $total_verificado,
                'excedente' => $excedente,
                'subtotal' => round($subtotal_detalle, 2),
                'estado_ingreso' => 'VERIFICADO',
                'estado_faltantes' => $faltantes > 0
                    ? 'PENDIENTE'
                    : null,
            ]);
        }

        if ($total_recepciones === 0) {
            throw new Exception(
                'Debes registrar al menos una recepción de productos.'
            );
        }

        // Comprobar si todavía existen detalles sin verificar.
        $detalles_pendientes = IngresoDetalle::where(
            'ingreso_producto_id',
            $ingreso_producto->id
        )
            ->where(function ($query) {
                $query->whereNull('estado_ingreso')
                    ->orWhere('estado_ingreso', '!=', 'VERIFICADO');
            })
            ->exists();

        // Calcular el importe acumulado de todas las recepciones.
        $total_compra = round(
            IngresoRecepcion::where(
                'ingreso_producto_id',
                $ingreso_producto->id
            )->sum('subtotal'),
            2
        );

        $total_cancelado = round(
            (float) $ingreso_producto->ingreso_metodos()->sum('monto'),
            2
        );

        $saldo = round($total_compra - $total_cancelado, 2);

        // Los pagos se comprueban al terminar la verificación inicial.
        if (!$detalles_pendientes) {

            if ($ingreso_producto->tipo_compra === 'AL CONTADO') {
                if ($saldo != 0) {
                    throw new Exception(
                        'El total de la mercadería recibida no coincide con los pagos registrados. Debes ajustar los pagos antes de finalizar la verificación.'
                    );
                }

                $saldo = 0;
            } else {
                if ($saldo < 0) {
                    throw new Exception(
                        'Los pagos registrados superan el total de la mercadería recibida.'
                    );
                }
            }
        }

        // Estado global de faltantes.
        $tiene_faltantes = IngresoDetalle::where(
            'ingreso_producto_id',
            $ingreso_producto->id
        )
            ->where('estado_faltantes', 'PENDIENTE')
            ->exists();

        $ingreso_producto->update([
            'total' => $total_compra,
            'cancelado' => $total_cancelado,
            'saldo' => $saldo,

            'estado_ingreso' => $detalles_pendientes
                ? 'PENDIENTE'
                : 'VERIFICADO',

            'estado_faltantes' => !$detalles_pendientes
                ? ($tiene_faltantes ? 'PENDIENTE' : 'SIN FALTANTES')
                : $ingreso_producto->estado_faltantes,
        ]);

        // Comprobar si todavía existen detalles pendientes de verificación inicial.
        $detalles_pendientes = IngresoDetalle::where(
            'ingreso_producto_id',
            $ingreso_producto->id
        )
            ->where(function ($query) {
                $query->whereNull('estado_ingreso')
                    ->orWhere('estado_ingreso', '!=', 'VERIFICADO');
            })
            ->exists();

        // Comprobar si todavía existen faltantes pendientes.
        $tiene_faltantes = IngresoDetalle::where(
            'ingreso_producto_id',
            $ingreso_producto->id
        )
            ->where('estado_faltantes', 'PENDIENTE')
            ->exists();

        // Calcular el total real desde todas las recepciones registradas.
        // No utilizar solamente las recepciones de esta ejecución.
        $total_compra = IngresoRecepcion::where(
            'ingreso_producto_id',
            $ingreso_producto->id
        )->sum('subtotal');

        $total_compra = round((float) $total_compra, 2);

        $total_cancelado = round(
            (float) $ingreso_producto->ingreso_metodos()->sum('monto'),
            2
        );

        $saldo = round($total_compra - $total_cancelado, 2);

        // Validar pagos solamente cuando toda la mercadería esté recibida.
        if (!$detalles_pendientes && !$tiene_faltantes) {

            if ($ingreso_producto->tipo_compra === 'AL CONTADO') {

                if (abs($saldo) > 0.009) {
                    throw new Exception(
                        'El total de la mercadería recibida no coincide con los pagos registrados.'
                    );
                }

                $saldo = 0;
            } else {

                if ($saldo < -0.009) {
                    throw new Exception(
                        'Los pagos registrados superan el total de la mercadería recibida.'
                    );
                }
            }
        }

        // Actualizar la orden.
        $ingreso_producto->update([
            'total' => $total_compra,
            'cancelado' => $total_cancelado,
            'saldo' => $saldo,

            // La orden se verifica cuando ya no quedan detalles pendientes.
            'estado_ingreso' => $detalles_pendientes
                ? 'PENDIENTE'
                : 'VERIFICADO',

            // No marcar como sin faltantes mientras existan detalles sin verificar.
            'estado_faltantes' => $detalles_pendientes
                ? $ingreso_producto->estado_faltantes
                : ($tiene_faltantes ? 'PENDIENTE' : 'SIN FALTANTES'),
        ]);

        return $ingreso_producto;
    }





    public function faltante(array $datos, IngresoProducto $ingreso_producto)
    {
        $fecha = Carbon::now('America/La_Paz');

        // IMPORTANTE: este método debe ejecutarse dentro de una transacción.
        // Bloqueamos la orden para evitar recepciones simultáneas.
        $ingreso_producto = IngresoProducto::query()
            ->whereKey($ingreso_producto->id)
            ->lockForUpdate()
            ->firstOrFail();

        foreach ($datos['ingreso_detalles_faltantes'] ?? [] as $detalle) {

            if (empty($detalle['ingreso_recepcions_faltantes'])) {
                continue;
            }

            /*
        |--------------------------------------------------------------------------
        | Obtener y bloquear el detalle general
        |--------------------------------------------------------------------------
        */

            $ingreso_detalle = IngresoDetalle::query()
                ->where('ingreso_producto_id', $ingreso_producto->id)
                ->whereKey($detalle['id'])
                ->lockForUpdate()
                ->firstOrFail();

            $producto = $ingreso_detalle->producto;

            if ($ingreso_detalle->estado_ingreso !== 'VERIFICADO') {
                throw new Exception(
                    "El producto {$producto->nombre} todavía no fue verificado inicialmente."
                );
            }

            if ($ingreso_detalle->estado_faltantes !== 'PENDIENTE') {
                throw new Exception(
                    "El producto {$producto->nombre} no tiene faltantes pendientes."
                );
            }

            /*
        |--------------------------------------------------------------------------
        | Calcular faltantes pendientes
        |--------------------------------------------------------------------------
        */

            $total_verificado = (float) $ingreso_detalle->verificado;

            $total_repuesto_anterior = (float) $ingreso_detalle
                ->ingreso_recepcions_faltantes()
                ->sum('cantidad');

            $pendiente = round(
                (float) $ingreso_detalle->cantidad
                    - $total_verificado
                    - $total_repuesto_anterior,
                4
            );

            if ($pendiente <= 0) {
                throw new Exception(
                    "El producto {$producto->nombre} ya no tiene cantidades pendientes."
                );
            }

            /*
        |--------------------------------------------------------------------------
        | Preparar las nuevas recepciones
        |--------------------------------------------------------------------------
        */

            $recepciones_nuevas = [];
            $total_nuevo = 0;

            foreach ($detalle['ingreso_recepcions_faltantes'] as $recepcion) {

                $cantidad = round(
                    (float) ($recepcion['cantidad'] ?? 0),
                    4
                );

                if ($cantidad <= 0) {
                    continue;
                }

                $sucursal = Sucursal::findOrFail(
                    $recepcion['sucursal_id']
                );

                $costo = round(
                    (float) (
                        ($recepcion['costo'] ?? '') !== ''
                        ? $recepcion['costo']
                        : $ingreso_detalle->costo
                    ),
                    2
                );

                if ($costo < 0) {
                    throw new Exception(
                        "El costo del producto {$producto->nombre} no es válido."
                    );
                }

                $fecha_vencimiento = $recepcion['fecha_vencimiento'] ?? null;

                $fecha_vencimiento = $fecha_vencimiento !== ''
                    ? $fecha_vencimiento
                    : null;

                $recepciones_nuevas[] = [
                    'sucursal_id' => $sucursal->id,
                    'cantidad' => $cantidad,
                    'costo' => $costo,
                    'fecha_vencimiento' => $fecha_vencimiento,
                    'subtotal' => round($cantidad * $costo, 2),
                ];

                $total_nuevo += $cantidad;
            }

            $total_nuevo = round($total_nuevo, 4);

            if ($total_nuevo <= 0) {
                continue;
            }

            /*
        |--------------------------------------------------------------------------
        | Validación de cantidades
        |--------------------------------------------------------------------------
        |
        | Actualmente permitimos excedentes porque tu sistema contempla
        | el campo "excedente".
        |
        | Si no quieres permitir recibir más de lo pendiente, activa:
        |
        | if ($total_nuevo > $pendiente) {
        |     throw new Exception(
        |         "La cantidad asignada del producto {$producto->nombre}
        |         supera los {$pendiente} faltantes pendientes."
        |     );
        | }
        |
        */

            /*
        |--------------------------------------------------------------------------
        | Crear recepciones físicas y registrar Kardex
        |--------------------------------------------------------------------------
        */

            foreach ($recepciones_nuevas as $recepcion) {

                // Cada recepción representa un nuevo lote físico.
                $ingreso_recepcion = IngresoRecepcion::create([

                    'ingreso_producto_id' => $ingreso_producto->id,
                    'ingreso_detalle_id' => $ingreso_detalle->id,

                    'sucursal_id' => $recepcion['sucursal_id'],
                    'producto_id' => $producto->id,

                    'cantidad' => $recepcion['cantidad'],
                    'cantidad_fisica' => $recepcion['cantidad'],
                    'cantidad_salida' => 0,
                    'disponible' => $recepcion['cantidad'],

                    'costo' => $recepcion['costo'],
                    'subtotal' => $recepcion['subtotal'],

                    'fecha_vencimiento' => $recepcion['fecha_vencimiento'],

                    'tipo_origen' => 'INGRESO',
                    'traspaso_detalle_id' => null,

                    'tipo' => 'FALTANTE',

                    'fecha' => $fecha->format('Y-m-d'),
                    'hora' => $fecha->format('H:i:s'),

                    'user_id' => Auth::id(),
                ]);

                /*
            |--------------------------------------------------------------------------
            | Registrar Kardex
            |--------------------------------------------------------------------------
            |
            | IMPORTANTE:
            | Ahora enviamos el ID de IngresoRecepcion.
            | Este es el lote físico que acaba de crearse.
            |
            */

                $this->kardex_producto_service->registrarMovimiento(
                    sucursal_id: $recepcion['sucursal_id'],
                    tipo_registro: 'INGRESO DE PRODUCTO',
                    ingreso_salida: 'INGRESO',
                    ingreso_recepcion_id: $ingreso_recepcion->id,
                    producto: $producto,
                    cantidad: $recepcion['cantidad'],
                    precio: $recepcion['costo'],
                    detalle: $ingreso_producto->tipo_ingreso->nombre,
                    modulo: 'IngresoRecepcion',
                    registro_id: $ingreso_recepcion->id
                );
            }

            /*
        |--------------------------------------------------------------------------
        | Calcular acumulados de faltantes
        |--------------------------------------------------------------------------
        */

            $total_repuesto = round(
                $total_repuesto_anterior + $total_nuevo,
                4
            );

            $total_recibido = round(
                $total_verificado + $total_repuesto,
                4
            );

            $total_faltantes = max(
                0,
                round(
                    (float) $ingreso_detalle->cantidad - $total_recibido,
                    4
                )
            );

            /*
        |--------------------------------------------------------------------------
        | Actualizar resumen del detalle general
        |--------------------------------------------------------------------------
        |
        | Sumamos todas las recepciones físicas de este detalle,
        | independientemente de la sucursal.
        |
        */

            $recepciones = IngresoRecepcion::query()
                ->where('ingreso_detalle_id', $ingreso_detalle->id);

            $cantidad_fisica = (clone $recepciones)
                ->sum('cantidad_fisica');

            $cantidad_salida = (clone $recepciones)
                ->sum('cantidad_salida');

            $disponible = (clone $recepciones)
                ->sum('disponible');

            $subtotal_detalle = (clone $recepciones)
                ->sum('subtotal');

            $excedente = max(
                0,
                round(
                    $total_recibido - (float) $ingreso_detalle->cantidad,
                    4
                )
            );

            $ingreso_detalle->update([

                'faltantes' => $total_faltantes,

                'repuesto' => $total_repuesto,

                'cantidad_fisica' => $cantidad_fisica,

                'cantidad_salida' => $cantidad_salida,

                'disponible' => $disponible,

                'excedente' => $excedente,

                'subtotal' => $subtotal_detalle,

                'estado_faltantes' => $total_faltantes > 0
                    ? 'PENDIENTE'
                    : 'COMPLETO',
            ]);

            /*
        |--------------------------------------------------------------------------
        | Registrar historial de recepción de faltantes
        |--------------------------------------------------------------------------
        */

            $this->ingreso_faltante_service->crear([
                'ingreso_producto_id' => $ingreso_producto->id,
                'ingreso_detalle_id' => $ingreso_detalle->id,
                'cantidad' => $total_nuevo,
            ]);
        }

        /*
    |--------------------------------------------------------------------------
    | Comprobar faltantes pendientes de toda la orden
    |--------------------------------------------------------------------------
    */

        $tiene_faltantes = IngresoDetalle::query()
            ->where('ingreso_producto_id', $ingreso_producto->id)
            ->where('estado_faltantes', 'PENDIENTE')
            ->exists();

        /*
    |--------------------------------------------------------------------------
    | Actualizar importes de toda la orden
    |--------------------------------------------------------------------------
    */

        $total_compra = round(
            (float) IngresoRecepcion::query()
                ->where('ingreso_producto_id', $ingreso_producto->id)
                ->sum('subtotal'),
            2
        );

        $total_cancelado = round(
            (float) $ingreso_producto->ingreso_pagos()
                ->sum('monto'),
            2
        );

        $ingreso_producto->update([

            'total' => $total_compra,

            'total_cancelado' => $total_cancelado,

            'saldo' => round(
                $total_compra - $total_cancelado,
                2
            ),

            'estado_faltantes' => $tiene_faltantes
                ? 'PENDIENTE'
                : 'COMPLETO',
        ]);

        return $ingreso_producto->fresh();
    }


    /**
     * Actualizar ingreso_producto
     *
     * @param array $datos
     * @param IngresoProducto $ingreso_producto
     * @return IngresoProducto
     */
    public function actualizar(array $datos, IngresoProducto $ingreso_producto): IngresoProducto
    {

        $fecha_actual = Carbon::now("America/La_Paz")->format("Y-m-d");
        $hora_actual = Carbon::now("America/La_Paz")->format("H:i:s");

        $old_ingreso_producto = clone $ingreso_producto;
        $old_ingreso_producto->loadMissing(["ingreso_detalles"]);
        $ingreso_producto->update([
            "codigo" => mb_strtoupper($datos["codigo"]),
            "sucursal_id" => $datos["sucursal_id"],
            "tipo_ingreso_id" => $datos["tipo_ingreso_id"],
            "proveedor_id" => $datos["proveedor_id"],
            "descripcion" => mb_strtoupper($datos["descripcion"]) ?? NULL,
            "tipo_compra" => $datos["tipo_compra"],
            "fecha" => $datos["fecha"] ?? $fecha_actual,
            "hora" => $datos["hora"] ?? NULL,
            "total" => $datos["total"],
            "cancelado" => $datos["cancelado"],
            "saldo" => $datos["saldo"],
        ]);

        if (!$ingreso_producto->codigo) {
            $ingreso_producto->codigo = $this->generarCodigoIngreso($ingreso_producto->id);
            $ingreso_producto->save();
        }

        foreach ($datos["ingreso_detalles"] as $item) {
            $dato_ingreso_detalle = [
                "ingreso_producto_id" => $ingreso_producto->id,
                "tipo_ingreso_id" => $ingreso_producto->tipo_ingreso_id,
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
                "costo" => $item["costo"],
                "subtotal" => $item["subtotal"],
                "disponible" => $item["cantidad"],
                "fecha_vencimiento" => $item["fecha_vencimiento"] ?? NULL,
            ];

            $producto = Producto::findOrFail($ingreso_detalle->producto_id);
            if ($item["id"] == 0) {
                $ingreso_detalle = IngresoDetalle::create($dato_ingreso_detalle);
                // REGISTRAR INGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $ingreso_producto->sucursal_id,
                    "INGRESO DE PRODUCTO",
                    "INGRESO",
                    $ingreso_detalle->id,
                    $producto,
                    $ingreso_detalle->cantidad,
                    $ingreso_detalle->costo,
                    $ingreso_producto->descripcion,
                    "IngresoDetalle",
                    $ingreso_detalle->id
                );
            } else {
                // descontar stock y actualizar
                $ingreso_detalle = IngresoDetalle::findOrFail($item["id"]);
                if ($ingreso_detalle->cantidad != $ingreso_detalle->disponible) {
                    // se uso un producto del lote no se puede actualizar
                    throw new Exception("No es posible modificar el LOTE " . $ingreso_producto->codigo . " porque ya se utilizó el producto " . $ingreso_detalle->producto->nombre);
                }
                // REGISTRAR EGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $ingreso_producto->sucursal_id,
                    "INGRESO DE PRODUCTO",
                    "EGRESO",
                    $ingreso_detalle->id,
                    $producto,
                    $ingreso_detalle->cantidad,
                    $ingreso_detalle->costo,
                    "Egreso por ajuste de Ingreso/Compra de Producto",
                    "IngresoDetalle",
                    $ingreso_detalle->id
                );

                // ACTUALIZAR CANTIDAD
                $ingreso_detalle->update($dato_ingreso_detalle);
                // REGISTRAR INGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $ingreso_producto->sucursal_id,
                    "INGRESO DE PRODUCTO",
                    "INGRESO",
                    $ingreso_detalle->id,
                    $producto,
                    $ingreso_detalle->cantidad,
                    $ingreso_detalle->costo,
                    $ingreso_producto->descripcion,
                    "IngresoDetalle",
                    $ingreso_detalle->id
                );
            }
        }


        if (isset($datos["eliminados"]) && count($datos["eliminados"]) > 0) {
            // ELIMINADOS
            foreach ($datos["eliminados"] as $value) {
                $ingreso_detalle = IngresoDetalle::findOrFail($value);
                if ($ingreso_detalle->cantidad != $ingreso_detalle->disponible) {
                    // se uso un producto del lote no se puede actualizar
                    throw new Exception("No es posible eliminar el detalle del LOTE " . $ingreso_detalle->ingreso_producto->codigo . " porque ya se utilizó el producto " . $ingreso_detalle->producto->nombre);
                }

                $producto = Producto::findOrFail($ingreso_detalle->producto_id);
                // REGISTRAR EGRESO STOCK
                $this->kardex_producto_service->registrarMovimiento(
                    $ingreso_detalle->ingreso_producto->sucursal_id,
                    "INGRESO DE PRODUCTO",
                    "EGRESO",
                    $ingreso_detalle->id,
                    $producto,
                    $ingreso_detalle->cantidad,
                    $ingreso_detalle->costo,
                    "Egreso por ajuste de Ingreso/Compra de Producto",
                    "IngresoDetalle",
                    $ingreso_detalle->id
                );
                $ingreso_detalle->delete();
            }
        }

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA INGRESO DE PRODUCTO", $old_ingreso_producto, $ingreso_producto, ["ingreso_detalles"]);

        return $ingreso_producto;
    }

    /**
     * Eliminar ingreso_producto
     *
     * @param IngresoProducto $ingreso_producto
     * @return boolean
     */
    public function eliminar(IngresoProducto $ingreso_producto): bool|Exception
    {
        $old_ingreso_producto = clone $ingreso_producto;

        foreach ($ingreso_producto->ingreso_detalles as $ingreso_detalle) {
            $ingreso_detalle = IngresoDetalle::findOrFail($ingreso_detalle->id);
            if ($ingreso_detalle->cantidad != $ingreso_detalle->disponible) {
                // se uso un producto del lote no se puede actualizar
                throw new Exception("No es posible eliminar el LOTE " . $ingreso_producto->codigo . " porque ya se utilizó el producto " . $ingreso_detalle->producto->nombre);
            }

            $producto = Producto::findOrFail($ingreso_detalle->producto_id);
            // REGISTRAR EGRESO STOCK
            $this->kardex_producto_service->registrarMovimiento(
                $ingreso_producto->sucursal_id,
                "INGRESO DE PRODUCTO",
                "EGRESO",
                $ingreso_detalle->id,
                $producto,
                $ingreso_detalle->cantidad,
                $ingreso_detalle->costo,
                "Egreso por eliminación de Ingreso/Compra de Producto",
                "IngresoDetalle",
                $ingreso_detalle->id
            );
            $ingreso_detalle->delete();
        }

        $ingreso_producto->status = 0;
        $ingreso_producto->save();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA INGRESO DE PRODUCTO", $old_ingreso_producto, $ingreso_producto, ["ingreso_detalles"]);

        return true;
    }
}
