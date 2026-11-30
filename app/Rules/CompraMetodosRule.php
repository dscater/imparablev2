<?php

namespace App\Rules;

use App\Models\MetodoPago;
use App\Services\TipoCompraService;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Translation\PotentiallyTranslatedString;

class CompraMetodosRule implements ValidationRule
{
    protected $tipoCompra;

    public function __construct(TipoCompraService $tipo_compra_service, $tipoCompra = NULL)
    {
        $this->tipoCompra = $tipoCompra;
        if (!$tipoCompra) {
            $this->tipoCompra = $tipo_compra_service->listado()[0]['value'];
        }
    }

    /**
     * Run the validation rule.
     *
     * @param  Closure(string, ?string=): PotentiallyTranslatedString  $fail
     */
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if ($this->tipoCompra == 'AL CONTADO' && empty($value)) {
            $fail('Debes ingresar al menos 1 método de pago');
            return;
        }

        foreach ($value as $index => $detalle_metodo) {
            if ($this->tipoCompra == 'AL CONTADO') {
                $metodo_pago = MetodoPago::find($detalle_metodo["metodo_pago_id"]);
                // monto
                if ($detalle_metodo['monto'] === "" || $detalle_metodo['monto'] === null) {
                    $fail("El monto del método de pago {$metodo_pago->nombre} es obligatorio.");
                }

                if (!is_numeric($detalle_metodo['monto']) || $detalle_metodo['monto'] <= 0) {
                    $fail("El monto del método de pago {$metodo_pago->nombre} no puede ser menor a 0.");
                }
            }
        }
    }
}
