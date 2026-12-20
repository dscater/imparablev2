<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class MovimientoCajaUpdateRequest extends FormRequest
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

            "tipo_movimiento" => "required|in:INGRESO,EGRESO",

            "descripcion" => "required|string",

            "fecha" => "required|date",

            "hora" => "required",

            "movimiento_metodos" => "required|array|min:1",

            "movimiento_metodos.*.metodo_pago_id" => [
                "required",
                "integer",
                "distinct",
                "exists:metodo_pagos,id",
            ],

            "movimiento_metodos.*.monto" => [
                "required",
                "numeric",
                "decimal:0,2",
                "gt:0",
            ],
        ];
    }



    public function messages(): array
    {
        return [
            "sucursal_id.required" => "Debes seleccionar una sucursal.",
            "sucursal_id.exists" => "La sucursal seleccionada no existe.",

            "tipo_movimiento.required" => "El tipo de movimiento es obligatorio.",
            "tipo_movimiento.in" => "El tipo de movimiento no es válido.",

            "descripcion.required" => "El campo Descripción es obligatorio.",
            "descripcion.string" => "La descripción debe ser un texto válido.",

            "fecha.required" => "El campo Fecha es obligatorio.",
            "fecha.date" => "Debes ingresar una fecha válida.",

            "hora.required" => "El campo Hora es obligatorio.",

            "movimiento_metodos.required" => "Debes agregar al menos un método de pago.",
            "movimiento_metodos.array" => "Los métodos de pago no tienen un formato válido.",
            "movimiento_metodos.min" => "Debes agregar al menos un método de pago.",

            "movimiento_metodos.*.metodo_pago_id.required" => "Debes seleccionar un método de pago.",
            "movimiento_metodos.*.metodo_pago_id.integer" => "El método de pago no es válido.",
            "movimiento_metodos.*.metodo_pago_id.distinct" => "No puedes repetir un método de pago.",
            "movimiento_metodos.*.metodo_pago_id.exists" => "El método de pago seleccionado no existe.",

            "movimiento_metodos.*.monto.required" => "Debes ingresar el monto.",
            "movimiento_metodos.*.monto.numeric" => "El monto debe ser numérico.",
            "movimiento_metodos.*.monto.decimal" => "El monto debe tener máximo 2 decimales.",
            "movimiento_metodos.*.monto.gt" => "El monto debe ser mayor a cero.",
        ];
    }
}
