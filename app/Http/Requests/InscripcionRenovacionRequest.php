<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class InscripcionRenovacionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'producto_id' => [
                'required',
                'integer',
                'exists:productos,id',
            ],

            'precio' => [
                'required',
                'numeric',
                'gt:0',
            ],

            'fecha_inicio' => [
                'required',
                'date_format:Y-m-d',
            ],

            'declaracion_jurada' => [
                'nullable',
                'string',
            ],

            'nit_ci' => [
                'nullable',
                'string',
                'max:50',
            ],

            'tipo_venta' => [
                'required',
                'in:AL CONTADO,CRÉDITO',
            ],

            'venta_metodos' => [
                'required_if:tipo_venta,AL CONTADO',
                'array',
            ],

            'venta_metodos.*.metodo_pago_id' => [
                'required_if:tipo_venta,AL CONTADO',
                'integer',
            ],

            'venta_metodos.*.monto' => [
                'required_if:tipo_venta,AL CONTADO',
                'numeric',
                'gt:0',
            ],
        ];
    }

    public function messages(): array
    {
        return [
            'producto_id.required' => 'Debe seleccionar un plan.',
            'precio.required' => 'Debe ingresar el precio.',
            'precio.gt' => 'El precio debe ser mayor a cero.',
            'fecha_inicio.required' => 'Debe seleccionar la fecha de inicio.',
            'tipo_venta.required' => 'Debe seleccionar el tipo de venta.',
            'venta_metodos.required_if' => 'Debe agregar al menos un método de pago.',
        ];
    }
}
