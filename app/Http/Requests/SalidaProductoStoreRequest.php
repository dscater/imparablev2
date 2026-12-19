<?php

namespace App\Http\Requests;

use App\Rules\SalidaDetalleRule;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class SalidaProductoStoreRequest extends FormRequest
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
        return [
            "sucursal_id" => [
                "required",
                "integer",
                "exists:sucursals,id",
            ],

            "descripcion" => [
                "nullable",
                "string",
                "max:500",
            ],

            "cantidad" => [
                "required",
                "numeric",
                "min:0.01",
            ],

            "salida_detalles" => [
                "required",
                "array",
                "min:1",
                new SalidaDetalleRule(),
            ],
        ];
    }

    public function messages()
    {
        return [
            "sucursal_id.required" => "Debes indicar la sucursal",
            "tipo_salida_id.required" => "Debes seleccionar el tipo de salida",
            "descripcion.required" => "Debes completar este campo",
            "cantidad.required" => "No se encontró el total de la compra",
        ];
    }
}
