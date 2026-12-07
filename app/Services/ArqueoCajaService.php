<?php

namespace App\Services;

use App\Models\AperturaCaja;
use Illuminate\Support\Facades\DB;

class ArqueoCajaService
{
    public function calcular(AperturaCaja $apertura): array
    {
        $resumen = DB::table('movimiento_metodos as mm')
            ->join(
                'movimiento_cajas as mc',
                'mc.id',
                '=',
                'mm.movimiento_caja_id'
            )
            ->where('mc.apertura_caja_id', $apertura->id)
            ->where('mc.status', 1)
            ->select(
                'mm.metodo_pago_id',
                'mm.afecta_efectivo',
                'mc.tipo_movimiento',
                DB::raw('SUM(mm.monto) as total')
            )
            ->groupBy(
                'mm.metodo_pago_id',
                'mm.afecta_efectivo',
                'mc.tipo_movimiento'
            )
            ->get();

        // Obtener nombres de los métodos.
        $metodosPago = DB::table('metodo_pagos')
            ->whereIn(
                'id',
                $resumen->pluck('metodo_pago_id')->unique()
            )
            ->pluck('nombre', 'id');

        $metodos = [];

        $totalIngresos = 0;
        $totalEgresos = 0;

        $ingresosEfectivo = 0;
        $egresosEfectivo = 0;

        foreach ($resumen as $item) {

            $monto = (float) $item->total;

            $idMetodo = $item->metodo_pago_id;

            if (!isset($metodos[$idMetodo])) {

                $metodos[$idMetodo] = [
                    'metodo_pago_id' => $idMetodo,
                    'metodo' => $metodosPago[$idMetodo] ?? 'Desconocido',
                    'afecta_efectivo' => (bool) $item->afecta_efectivo,
                    'ingresos' => 0,
                    'egresos' => 0,
                ];
            }

            if ($item->tipo_movimiento === 'INGRESO') {

                $metodos[$idMetodo]['ingresos'] += $monto;

                $totalIngresos += $monto;

                if ($item->afecta_efectivo) {
                    $ingresosEfectivo += $monto;
                }
            } elseif ($item->tipo_movimiento === 'EGRESO') {

                $metodos[$idMetodo]['egresos'] += $monto;

                $totalEgresos += $monto;

                if ($item->afecta_efectivo) {
                    $egresosEfectivo += $monto;
                }
            }
        }

        $montoApertura = (float) $apertura->monto_apertura;

        $saldoEfectivo = $montoApertura
            + $ingresosEfectivo
            - $egresosEfectivo;

        return [
            'metodos' => array_values($metodos),

            'total_ingresos' => round($totalIngresos, 2),
            'total_egresos' => round($totalEgresos, 2),

            'ingresos_efectivo' => round($ingresosEfectivo, 2),
            'egresos_efectivo' => round($egresosEfectivo, 2),

            'monto_apertura' => $montoApertura,

            'saldo_efectivo' => round($saldoEfectivo, 2),
        ];
    }
}
