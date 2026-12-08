<?php

namespace App\Services;

use App\Models\AperturaCaja;
use App\Models\MovimientoCaja;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class ArqueoCajaService
{
    public function calcular(AperturaCaja $apertura): array
    {
        $movimientos = MovimientoCaja::query()
            ->with([
                'movimiento_metodos.metodo_pago',
            ])
            ->where('apertura_caja_id', $apertura->id)
            ->where('status', 1)
            ->orderBy('id')
            ->get();

        $metodos = [];

        $totalIngresos = 0.0;
        $totalEgresos = 0.0;

        $ingresosEfectivo = 0.0;
        $egresosEfectivo = 0.0;

        foreach ($movimientos as $movimiento) {
            $montoMovimiento = (float) $movimiento->monto_total;

            if ($movimiento->tipo_movimiento === 'INGRESO') {
                $totalIngresos += $montoMovimiento;
            }

            if ($movimiento->tipo_movimiento === 'EGRESO') {
                $totalEgresos += $montoMovimiento;
            }

            foreach ($movimiento->movimiento_metodos as $movimientoMetodo) {
                $metodoId = $movimientoMetodo->metodo_pago_id;
                $montoMetodo = (float) $movimientoMetodo->monto;
                $afectaEfectivo = (bool) $movimientoMetodo->afecta_efectivo;

                if (!isset($metodos[$metodoId])) {
                    $metodos[$metodoId] = [
                        'metodo_pago_id' => $metodoId,
                        'metodo' => optional($movimientoMetodo->metodo_pago)
                            ->nombre ?? 'Desconocido',
                        'afecta_efectivo' => $afectaEfectivo,
                        'ingresos' => 0.0,
                        'egresos' => 0.0,
                    ];
                }

                if ($movimiento->tipo_movimiento === 'INGRESO') {
                    $metodos[$metodoId]['ingresos'] += $montoMetodo;

                    if ($afectaEfectivo) {
                        $ingresosEfectivo += $montoMetodo;
                    }
                }

                if ($movimiento->tipo_movimiento === 'EGRESO') {
                    $metodos[$metodoId]['egresos'] += $montoMetodo;

                    if ($afectaEfectivo) {
                        $egresosEfectivo += $montoMetodo;
                    }
                }
            }
        }

        $montoApertura = (float) $apertura->monto_apertura;

        $saldoEfectivo = $montoApertura
            + $ingresosEfectivo
            - $egresosEfectivo;

        $metodos = array_values(array_map(
            function ($metodo) {
                $metodo['ingresos'] = round($metodo['ingresos'], 2);
                $metodo['egresos'] = round($metodo['egresos'], 2);

                return $metodo;
            },
            $metodos
        ));

        return [
            'metodos' => $metodos,

            'total_ingresos' => round($totalIngresos, 2),
            'total_egresos' => round($totalEgresos, 2),

            'ingresos_efectivo' => round($ingresosEfectivo, 2),
            'egresos_efectivo' => round($egresosEfectivo, 2),

            'monto_apertura' => round($montoApertura, 2),
            'saldo_efectivo' => round($saldoEfectivo, 2),
        ];
    }
}
