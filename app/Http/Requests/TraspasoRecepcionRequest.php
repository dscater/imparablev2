<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class TraspasoRecepcionRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'fecha_recepcion' => [
                'required',
                'date',
            ],
            'hora_recepcion' => [
                'required',
            ],
            'detalles' => [
                'required',
                'array',
                'min:1',
            ],

            'detalles.*.traspaso_detalle_id' => [
                'required',
                'integer',
                'distinct',
                'exists:traspaso_detalles,id',
            ],

            'detalles.*.cantidad_recibida' => [
                'required',
                'numeric',
                'min:0',
            ],

            'detalles.*.observacion' => [
                'nullable',
                'string',
                'max:500',
            ],
        ];
    }

    public function messages(): array
    {
        return [
            'detalles.required' =>
            'Debe registrar los productos recibidos.',

            'detalles.*.traspaso_detalle_id.required' =>
            'No se identificó el detalle del traspaso.',

            'detalles.*.cantidad_recibida.required' =>
            'Debe ingresar la cantidad recibida.',

            'detalles.*.cantidad_recibida.min' =>
            'La cantidad recibida no puede ser negativa.',

            'fecha_recepcion.required' =>
            'Debes ingresar una fecha de recepción.',

            'fecha_recepcion.date' =>
            'Debes ingresar una fecha de recepción valida.',

            'hora_recepcion.required' =>
            'Debes ingresar la hora de recepción.',
        ];
    }
}
