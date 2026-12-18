<?php

namespace App\Rules;

use App\Models\Sucursal;
use App\Models\Producto;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Translation\PotentiallyTranslatedString;

class IngresoDetalleVerificarRule implements ValidationRule
{
    /**
     * Run the validation rule.
     *
     * @param  Closure(string, ?string=): PotentiallyTranslatedString  $fail
     */

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!is_array($value) || empty($value)) {
            $fail('Debes ingresar al menos un producto.');
            return;
        }

        // Obtener todos los productos enviados en una sola consulta.
        $productoIds = collect($value)
            ->pluck('producto_id')
            ->filter()
            ->unique();

        $productos = Producto::whereIn('id', $productoIds)
            ->get()
            ->keyBy('id');

        // Obtener todas las sucursales en una sola consulta.
        $sucursalIds = collect($value)
            ->flatMap(fn($detalle) => $detalle['ingreso_recepcions'] ?? [])
            ->pluck('sucursal_id')
            ->filter()
            ->unique();

        $sucursales = Sucursal::whereIn('id', $sucursalIds)
            ->get()
            ->keyBy('id');

        foreach ($value as $detalle) {
            $producto = $productos->get($detalle['producto_id'] ?? null);

            if (!$producto) {
                $fail('No se encontró el producto solicitado.');
                continue;
            }

            // Se permite verificar solamente algunos productos.
            if (empty($detalle['ingreso_recepcions'])) {
                continue;
            }

            foreach ($detalle['ingreso_recepcions'] as $recepcion) {
                $sucursal = $sucursales->get(
                    $recepcion['sucursal_id'] ?? null
                );

                if (!$sucursal) {
                    $fail("Debes seleccionar una sucursal válida para el producto {$producto->nombre}.");
                    continue;
                }

                $cantidad = $recepcion['cantidad'] ?? null;

                if (!is_numeric($cantidad) || (float) $cantidad <= 0) {
                    $fail("La cantidad del producto {$producto->nombre}, en la sucursal {$sucursal->nombre}, debe ser mayor a cero.");
                }

                $costo = $recepcion['costo'] ?? null;

                if (
                    $costo !== null && $costo !== '' &&
                    (!is_numeric($costo) || (float) $costo < 0)
                ) {
                    $fail("El costo del producto {$producto->nombre}, en la sucursal {$sucursal->nombre}, no es válido.");
                }

                $fecha = $recepcion['fecha_vencimiento'] ?? null;

                if (
                    $fecha !== null && $fecha !== '' &&
                    !\Illuminate\Support\Facades\Validator::make(
                        ['fecha' => $fecha],
                        ['fecha' => 'date_format:Y-m-d']
                    )->passes()
                ) {
                    $fail("La fecha de vencimiento del producto {$producto->nombre}, en la sucursal {$sucursal->nombre}, no es válida.");
                }
            }
        }
    }
}
