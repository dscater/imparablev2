<?php

namespace App\Services;

use App\Services\HistorialAccionService;
use App\Models\VentaLote;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Container\Attributes\Auth;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Validation\ValidationException;

class VentaLoteService
{
    private $modulo = "VENTA LOTES";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService
    ) {}


    /**
     * Crear venta_lote
     *
     * @param array $datos
     * @return VentaLote
     */
    public function crear(array $datos): VentaLote
    {
        $venta_lote = VentaLote::create([
            "venta_id" => $datos["venta_id"],
            "venta_detalle_id" => $datos["venta_detalle_id"],
            "ingreso_detalle_id" => $datos["ingreso_detalle_id"],
            "cantidad" => $datos["cantidad"],
            "costo_unitario" => $datos["costo_unitario"],
            "costo_total" => $datos["costo_total"],
        ]);

        return $venta_lote;
    }
}
