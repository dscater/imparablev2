<?php

namespace App\Services;

use App\Models\IngresoDetalle;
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
        $fecha_actual = Carbon::now()->format('Y-m-d H:i:s');
        $user = Auth::user();

        $sucursal_origen = Sucursal::findOrFail($datos["sucursal_origen_id"]);
        $sucursal_destino = Sucursal::findOrFail($datos["sucursal_destino_id"]);
        $traspaso = Traspaso::create([
            "codigo" => $datos["codigo"],
            "sucursal_origen_id" => $sucursal_origen->id,
            "sucursal_destino_id" => $sucursal_destino->id,
            "cantidad" => $datos["cantidad"],
            "descripcion" => mb_strtoupper($datos["descripcion"]) ?? NULL,
            "fecha_registro" => $fecha_actual,
            "user_id" => $user->id,
        ]);

        foreach ($datos["traspaso_detalles"] as $item) {
            $dato_traspaso_detalle = [
                "traspaso_id" => $traspaso->id,
                "ingreso_detalle_id" => $item["ingreso_detalle_id"],
                "producto_id" => $item["producto_id"],
                "cantidad" => $item["cantidad"],
            ];

            $traspaso_detalle = TraspasoDetalle::create($dato_traspaso_detalle);
            $producto = Producto::findOrFail($traspaso_detalle->producto_id);

            // REGISTRAR EGRESO STOCK SUCURSAL ORIGEN
            $lote = IngresoDetalle::query()
                ->whereKey($item['ingreso_detalle_id'])
                ->lockForUpdate()
                ->firstOrFail();
            $cantidadSalida = (float) $item['cantidad'];

            if ((float) $lote->disponible < $cantidadSalida) {
                throw new \Exception(
                    "Stock insuficiente en el lote {$lote->ingreso_producto->codigo}."
                );
            }
            $lote->update([
                'cantidad_salida' => (float) $lote->cantidad_salida
                    + $cantidadSalida,

                'disponible' => (float) $lote->disponible
                    - $cantidadSalida,
            ]);

            $ingreso_detalle = IngresoDetalle::findOrFail($traspaso_detalle->ingreso_detalle_id);

            $this->kardex_producto_service->registrarMovimiento(
                $traspaso->sucursal_origen_id,
                "TRASPASO DE PRODUCTOS",
                "EGRESO",
                $traspaso_detalle->ingreso_detalle_id,
                $producto,
                $traspaso_detalle->cantidad,
                $ingreso_detalle->costo,
                $traspaso->descripcion,
                "TraspasoDetalle",
                $traspaso_detalle->id
            );

            // REGISTRAR INGRESO STOCK SUCURSAL DESTINO
            $tipo_ingreso = TipoIngreso::firstOrCreate([
                "nombre" => "TRASPASO"
            ]);
            $traspaso_ingreso_detalle = IngresoDetalle::create([
                "sucursal_id" => $traspaso->sucursal_destino_id,
                "ingreso_producto_id" => $ingreso_detalle->ingreso_producto_id,
                "tipo_ingreso_id" => $tipo_ingreso->id,
                "producto_id" => $traspaso_detalle->producto_id,
                "cantidad" => $traspaso_detalle->cantidad,
                "verificado" => $traspaso_detalle->cantidad,
                "observacion" => $traspaso->descripcion,
                "cantidad_fisica" => $traspaso_detalle->cantidad,
                "cantidad_salida" => 0,
                "disponible" => $traspaso_detalle->cantidad,
                "fecha_vencimiento" => $ingreso_detalle->fecha_vencimiento ?? NULL,
                "costo" => $ingreso_detalle->costo,
                "subtotal" => $ingreso_detalle->costo * $traspaso_detalle->cantidad
            ]);

            $this->kardex_producto_service->registrarMovimiento(
                $traspaso->sucursal_destino_id,
                "TRASPASO DE PRODUCTOS",
                "INGRESO",
                $traspaso_ingreso_detalle->id,
                $producto,
                $traspaso_ingreso_detalle->cantidad_fisica,
                $ingreso_detalle->costo,
                $traspaso->descripcion,
                "IngresoDetalle",
                $traspaso_ingreso_detalle->id
            );
        }

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "CREACIÓN", "REGISTRO UN TRASPASO DE PRODUCTOS DE " . $sucursal_origen->nombre . " A " . $sucursal_destino->nombre, $traspaso, null, ["traspaso_detalles"]);

        return $traspaso;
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
