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


    public function __construct($ingreso_producto_id)
    {
        $this->ingreso_producto_id = $ingreso_producto_id;
    }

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

        foreach ($value as $index => $detalle) {

            // Validar que el detalle exista y pertenezca a la orden.
            if (empty($detalle['id'])) {
                $fail('No se identificó correctamente uno de los productos.');
                continue;
            }

            $item = IngresoDetalle::with('producto')
                ->where('ingreso_producto_id', $this->ingreso_producto_id)
                ->find($detalle['id']);

            if (!$item) {
                $fail('Uno de los productos no pertenece a esta orden de ingreso.');
                continue;
            }

            $producto = $item->producto;

            // Si no tiene faltantes pendientes, no necesita recepción.
            if ((float) $item->faltantes <= 0) {
                continue;
            }

            // En este formulario solamente usamos esta relación.
            $recepciones = $detalle['ingreso_recepcions_faltantes'] ?? [];

            // Se permite enviar un detalle sin recepciones.
            if (empty($recepciones)) {
                continue;
            }

            if (!is_array($recepciones)) {
                $fail("Las recepciones del producto {$producto->nombre} no tienen un formato válido.");
                continue;
            }

            $total_nuevo = 0;

            foreach ($recepciones as $key => $recepcion) {

                // Sucursal
                if (
                    empty($recepcion['sucursal_id']) ||
                    !is_numeric($recepcion['sucursal_id'])
                ) {
                    $fail("El almacén del producto {$producto->nombre} es obligatorio.");
                    continue;
                }

                $sucursal = Sucursal::find($recepcion['sucursal_id']);

                if (!$sucursal) {
                    $fail("El almacén seleccionado para el producto {$producto->nombre} no existe.");
                    continue;
                }

                // Cantidad
                if (
                    !isset($recepcion['cantidad']) ||
                    !is_numeric($recepcion['cantidad']) ||
                    (float) $recepcion['cantidad'] <= 0
                ) {
                    $fail(
                        "La cantidad del producto {$producto->nombre}, en el almacén {$sucursal->nombre}, debe ser mayor a cero."
                    );

                    continue;
                }

                $cantidad = round((float) $recepcion['cantidad'], 4);

                $total_nuevo += $cantidad;

                // Costo
                if (
                    isset($recepcion['costo']) &&
                    $recepcion['costo'] !== '' &&
                    (
                        !is_numeric($recepcion['costo']) ||
                        (float) $recepcion['costo'] < 0
                    )
                ) {
                    $fail(
                        "El costo del producto {$producto->nombre}, en el almacén {$sucursal->nombre}, no es válido."
                    );
                }

                // Fecha de vencimiento
                if (
                    !empty($recepcion['fecha_vencimiento']) &&
                    !\Illuminate\Support\Facades\Validator::make(
                        ['fecha' => $recepcion['fecha_vencimiento']],
                        ['fecha' => 'date_format:Y-m-d']
                    )->passes()
                ) {
                    $fail(
                        "La fecha de vencimiento del producto {$producto->nombre}, en el almacén {$sucursal->nombre}, no es válida."
                    );
                }
            }

            // No permitir recibir más de lo que falta.
            // if ($total_nuevo > (float) $item->faltantes) {
            //     $fail(
            //         "La cantidad que intentas recibir del producto {$producto->nombre} supera los faltantes pendientes ({$item->faltantes})."
            //     );
            // }
        }
    }
}
