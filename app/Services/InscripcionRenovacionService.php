<?php

namespace App\Services;

use App\Models\Inscripcion;
use App\Models\Producto;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class InscripcionRenovacionService
{
    public function __construct(
        protected VentaService $ventaService
    ) {}

    public function renovar(Inscripcion $inscripcion, array $datos)
    {

        // Bloquear la inscripción para evitar renovaciones
        // simultáneas mientras se procesa esta operación.
        $actual = Inscripcion::query()
            ->lockForUpdate()
            ->findOrFail($inscripcion->id);

        // Solo ACTIVA (1) o FINALIZADA (0).
        if (!in_array((int) $actual->estado, [0, 1], true)) {
            throw ValidationException::withMessages([
                'inscripcion' => 'Solo se pueden renovar inscripciones activas o finalizadas.',
            ]);
        }

        // No permitir renovar una inscripción anulada.
        if ((int) $actual->status !== 1) {
            throw ValidationException::withMessages([
                'inscripcion' => 'La inscripción no se encuentra disponible para renovar.',
            ]);
        }

        $producto = Producto::query()
            ->where('tipo', 'PLAN')
            ->where('activo', 1)
            ->findOrFail($datos['producto_id']);

        $fechaInicio = Carbon::parse($datos['fecha_inicio'])->startOfDay();

        // La fecha debe ser posterior a la fecha final de
        // la inscripción que se está renovando.
        if (
            $actual->fecha_fin &&
            $fechaInicio->lte(Carbon::parse($actual->fecha_fin)->startOfDay())
        ) {
            throw ValidationException::withMessages([
                'fecha_inicio' => 'La fecha de inicio debe ser posterior a la fecha final de la inscripción actual.',
            ]);
        }

        // Todas las renovaciones de una misma cadena apuntan
        // a la inscripción original.
        $inscripcionOrigenId = $actual->inscripcion_origen_id
            ?? $actual->id;

        $precio = round((float) $datos['precio'], 2);

        if ($precio <= 0) {
            throw ValidationException::withMessages([
                'precio' => 'El precio debe ser mayor a cero.',
            ]);
        }

        $user = Auth::user();

        $fecha = now()->format('Y-m-d');
        $hora = now()->format('H:i:s');

        /*
             * Construimos un detalle de venta con una sola inscripción.
             * El precio acordado se guarda en VentaDetalle, no en Producto.
             */
        $detalle = [
            'id' => 0,
            'venta_id' => '',
            'producto_id' => $producto->id,
            'producto' => $producto,
            'cantidad' => 1,
            'precio' => $precio,

            'descuento_uni' => 0,
            'porcen_du' => 0,
            'descuento_total' => 0,
            'porcen_dt' => 0,
            'descuento_promocion' => 0,
            'porcen_promocion' => 0,
            'tm_descuento_uni' => 0,
            'tp_descuento_uni' => 0,

            'precio_uni' => $precio,
            'precio_total' => $precio,
            'total_sd' => $precio,
            'total_uni' => $precio,
            'desc_final_monto' => 0,
            'desc_final_porcentaje' => 0,
            'costo_total' => 0,
            'total' => $precio,
            'status' => 1,

            'venta_lotes' => [],
            'detalle_promocions' => [],
            'cliente_servicios' => [],

            'inscripcions' => [
                [
                    'id' => 0,
                    'cliente_id' => $actual->cliente_id,
                    'producto_id' => $producto->id,
                    'fecha_inicio' => $fechaInicio->format('Y-m-d'),
                    'declaracion_jurada' => $datos['declaracion_jurada'] ?? null,
                    'inscripcion_origen_id' => $inscripcionOrigenId,
                ],
            ],
        ];

        /*
             * Se delega la creación de la venta al servicio existente.
             * Así se reutilizan las reglas de pagos y caja.
             */

        $cancelado = array_sum(array_column($datos["venta_metodos"], "monto"));
        $saldo = $precio - $cancelado;

        $datosVenta = [
            'sucursal_id' => $actual->sucursal_id,
            'cliente_id' => $actual->cliente_id,
            'nit_ci' => $datos['nit_ci'] ?? null,
            'tipo_venta' => $datos['tipo_venta'],
            'subtotal' => $precio,
            'descuento' => 0,
            'total' => $precio,
            'saldo' => $saldo,
            'porcentaje_descuento' => 0,
            'venta_detalles' => [$detalle],
            'venta_metodos' => $datos['venta_metodos'] ?? [],
        ];

        // VentaService debe recibir el usuario autenticado como
        // lo hace actualmente en tu implementación.
        return $this->ventaService->crear($datosVenta);
    }
}
