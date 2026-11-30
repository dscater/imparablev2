<?php

namespace App\Rules;

use App\Models\Sucursal;
use App\Models\IngresoDetalle;
use App\Models\Producto;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Support\Facades\Log;
use Illuminate\Translation\PotentiallyTranslatedString;

class IngresoDetalleFaltantesRule implements ValidationRule
{
    /**
     * Run the validation rule.
     *
     * @param  Closure(string, ?string=): PotentiallyTranslatedString  $fail
     */
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!is_array($value)) {
            $fail('Debes ingresar al menos 1 producto');
            return;
        }

        foreach ($value as $index => $detalle) {
            $item = IngresoDetalle::findOrFail($detalle["id"]);
            $producto = Producto::find($detalle["producto_id"]);
            if ($item->faltantes <= 0) {
                continue;
            }
            if (!isset($detalle["ingreso_recepcions_faltantes"]))
                continue;

            foreach ($detalle["ingreso_recepcions_faltantes"] as $key_recepcion => $recepcion) {
                // sucursal_id
                if ($recepcion['sucursal_id'] === "" || $recepcion['sucursal_id'] === null) {
                    $fail("El almacén del producto {$producto->nombre} es obligatorio.");
                }
                $sucursal = Sucursal::find($recepcion["sucursal_id"]);
                // cantidad
                if (!is_numeric($recepcion['cantidad']) || $recepcion['cantidad'] <= 0) {
                    $fail("La cantidad del producto {$producto->nombre}, en el almacén {$sucursal->nombre} es obligatorio.");
                }
            }
        }
    }
}
