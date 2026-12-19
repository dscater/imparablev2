<?php

namespace App\Services;

use App\Models\IngresoDetalle;
use App\Models\Sucursal;
use App\Models\Producto;
use App\Models\SalidaDetalle;
use App\Services\HistorialAccionService;
use App\Models\SalidaProducto;
use App\Models\TipoSalida;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class SalidaProductoService
{
    private $modulo = "SALIDA DE PRODUCTOS";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private KardexProductoService $kardex_producto_service
    ) {}

    public function listado(): Collection
    {
        $salida_productos = SalidaProducto::select("salida_productos.*")->get();
        return $salida_productos;
    }
    /**
     * Lista de salida_productos paginado con filtros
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
        $salida_productos = SalidaProducto::with([
            "sucursal:id,nombre",
            "user:id,nombre,paterno,materno",
        ])
            ->select("salida_productos.*");

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $salida_productos->where("salida_productos.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $salida_productos->whereBetween("salida_productos.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $salida_productos->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $salida_productos->orderBy($value[0], $value[1]);
            }
        }


        $salida_productos = $salida_productos->paginate($length, ['*'], 'page', $page);
        return $salida_productos;
    }

    /**
     * Crear salida_producto
     *
     * @param array $datos
     * @return SalidaProducto
     */
    public function crear(array $datos): SalidaProducto
    {

        $sucursal = Sucursal::findOrFail($datos["sucursal_id"]);

        $user = Auth::user();

        /*
        |--------------------------------------------------------------------------
        | Registrar cabecera
        |--------------------------------------------------------------------------
        */

        $salidaProducto = SalidaProducto::create([
            "sucursal_id" => $sucursal->id,
            "cantidad" => $datos["cantidad"],
            "descripcion" => !empty($datos["descripcion"])
                ? mb_strtoupper($datos["descripcion"])
                : null,
            "fecha_registro" => now()->toDateString(),
            "user_id" => $user->id,
        ]);

        /*
        |--------------------------------------------------------------------------
        | Registrar detalles y descontar inventario
        |--------------------------------------------------------------------------
        */

        foreach ($datos["salida_detalles"] as $item) {

            $lote = null;

            if (!empty($item["ingreso_detalle_id"])) {

                // Bloquear el lote para evitar descuentos simultáneos.
                $lote = IngresoDetalle::query()
                    ->with('ingreso_producto')
                    ->lockForUpdate()
                    ->findOrFail($item["ingreso_detalle_id"]);

                $cantidadSalida = (float) $item["cantidad"];

                if ($lote->ingreso_producto->sucursal_id != $sucursal->id) {
                    throw new \Exception(
                        "El lote seleccionado no pertenece a la sucursal de la salida."
                    );
                }

                /*
                |--------------------------------------------------------------------------
                | Validar stock
                |--------------------------------------------------------------------------
                */

                if ((float) $lote->disponible < $cantidadSalida) {
                    throw new \Exception(
                        "Stock insuficiente en el lote {$lote->ingreso_producto->codigo}."
                    );
                }

                /*
                |--------------------------------------------------------------------------
                | Validar producto
                |--------------------------------------------------------------------------
                */

                if ($lote->producto_id != $item["producto_id"]) {
                    throw new \Exception(
                        "El lote seleccionado no corresponde al producto indicado."
                    );
                }

                /*
                |--------------------------------------------------------------------------
                | Actualizar lote
                |--------------------------------------------------------------------------
                */

                $lote->update([
                    'cantidad_salida' =>
                    (float) $lote->cantidad_salida + $cantidadSalida,

                    'disponible' =>
                    (float) $lote->disponible - $cantidadSalida,
                ]);
            }

            /*
            |--------------------------------------------------------------------------
            | Registrar detalle
            |--------------------------------------------------------------------------
            */

            $totalDetalles = collect($datos['salida_detalles'])
                ->sum(fn($item) => (float) $item['cantidad']);

            if (abs($totalDetalles - (float) $datos['cantidad']) > 0.000001) {
                throw new \Exception(
                    "El total de la salida no coincide con la suma de sus detalles."
                );
            }

            $salidaDetalle = SalidaDetalle::create([
                "salida_producto_id" => $salidaProducto->id,
                "tipo_salida_id" => $item["tipo_salida_id"],
                "ingreso_detalle_id" => $item["ingreso_detalle_id"] ?? null,
                // "ingreso_recepcion_id" => $recepcion->id,
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
                "observacion" => $item["observacion"] ?? null,
            ]);

            /*
            |--------------------------------------------------------------------------
            | Registrar Kardex
            |--------------------------------------------------------------------------
            */

            if ($lote) {

                $producto = Producto::findOrFail(
                    $salidaDetalle->producto_id
                );

                $tipoSalida = TipoSalida::findOrFail(
                    $salidaDetalle->tipo_salida_id
                );

                $this->kardex_producto_service->registrarMovimiento(
                    $salidaProducto->sucursal_id,
                    "SALIDA DE PRODUCTO",
                    "EGRESO",
                    $lote->id,
                    $producto,
                    $cantidadSalida,
                    $lote->costo,
                    $tipoSalida->nombre,
                    "SalidaDetalle",
                    $salidaDetalle->id
                );
            }
        }

        /*
        |--------------------------------------------------------------------------
        | Registrar historial
        |--------------------------------------------------------------------------
        */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            "CREACIÓN",
            "REGISTRÓ UNA SALIDA DE PRODUCTOS",
            $salidaProducto,
            null,
            ["salida_detalles"]
        );

        return $salidaProducto->load([
            'salida_detalles.producto',
            'salida_detalles.tipo_salida',
            'sucursal',
            'user',
        ]);
    }

    /**
     * Actualizar salida_producto
     *
     * @param array $datos
     * @param SalidaProducto $salida_producto
     * @return SalidaProducto
     */
    public function actualizar(array $datos, SalidaProducto $salida_producto): SalidaProducto
    {
        $old_salida_producto = clone $salida_producto;

        $salida_producto->update([
            "nombre" => mb_strtoupper($datos["nombre"]),
            "ventas" => $datos["ventas"],
            "activo" => $datos["activo"],
            "descripcion" => mb_strtoupper($datos["descripcion"]) ?? null,
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA SALIDA DE PRODUCTOS", $old_salida_producto, $salida_producto->withoutRelations());

        return $salida_producto;
    }

    /**
     * Eliminar salida_producto
     *
     * @param SalidaProducto $salida_producto
     * @return boolean
     */
    public function eliminar(SalidaProducto $salida_producto): bool|Exception
    {
        $old_salida_producto = clone $salida_producto;
        $salida_producto->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA SALIDA DE PRODUCTOS", $old_salida_producto, $salida_producto);

        return true;
    }
}
