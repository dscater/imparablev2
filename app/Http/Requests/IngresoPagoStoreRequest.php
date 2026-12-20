<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class IngresoPagoStoreRequest extends FormRequest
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
            "sucursal_id" => "required|exists:sucursals,id",
            "venta_metodos" => "required|array|min:1",

            "venta_metodos.*.metodo_pago_id" => [
                "required",
                "integer",
                "distinct",
                "exists:metodo_pagos,id",
            ],

            "venta_metodos.*.monto" => [
                "required",
                "numeric",
                "gt:0",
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
