<?php

namespace App\Http\Requests;

use App\Rules\VentaMetodosRule;
use App\Services\TipoVentaService;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class VentaCobroStoreRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        $tipo_venta_service = new TipoVentaService();

        return [
            "sucursal_id" => "required|exists:sucursals,id",

            "venta_metodos" => [
                "required",
                "array",
                new VentaMetodosRule($tipo_venta_service, 'AL CONTADO')
            ],
        ];
    }

    public function messages()
    {
        return [
            "sucursal_id.required" => "Debes seleccionar una Sucursal",
            "monto_efectivo.required" => "Debes completar el campo de monto efectivo.",
            "monto_efectivo.decimal" => "Debes ingresar un valor númerico de hasta 2 decimales",
            "monto_efectivo.min" => "Debes ingresar un valor númerico no puede ser menor :min",
            "monto_qr.required" => "Debes completar el campo de monto qr.",
            "monto_qr.decimal" => "Debes ingresar un valor númerico de hasta 2 decimales",
            "monto_qr.min" => "Debes ingresar un valor númerico no puede ser menor :min",
        ];
    }
}
