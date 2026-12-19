<?php

namespace App\Http\Requests;

use App\Rules\TraspasoDetalleRule;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class TraspasoStoreRequest extends FormRequest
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
            'fecha' => [
                'required',
                'date',
            ],

            'hora' => [
                'required',
                'date_format:H:i:s',
            ],

            'sucursal_origen_id' => [
                'required',
                'exists:sucursals,id',
            ],

            'sucursal_destino_id' => [
                'required',
                'different:sucursal_origen_id',
                'exists:sucursals,id',
            ],

            'codigo' => [
                'nullable',
                'string',
                'unique:traspasos,codigo',
            ],

            'cantidad' => [
                'required',
                'numeric',
                'gt:0',
            ],

            'descripcion' => [
                'required',
                'string',
            ],

            'traspaso_detalles' => [
                'required',
                'array',
                'min:1',
                new TraspasoDetalleRule(),
            ],

            'traspaso_detalles.*.ingreso_recepcion_id' => [
                'required',
                'integer',
                'distinct',
                'exists:ingreso_recepcions,id',
            ],

            'traspaso_detalles.*.producto_id' => [
                'required',
                'integer',
                'exists:productos,id',
            ],

            'traspaso_detalles.*.cantidad' => [
                'required',
                'numeric',
                'gt:0',
            ],
        ];
    }


    public function messages()
    {
        return [
            "sucursal_origen_id.required" => "Debes indicar la sucursal de origen",
            "sucursal_destino_id.required" => "Debes indicar la sucursal de destino",
            "codigo.required" => "Debes ingresar el código del nuevo lote",
            "codigo.unique" => "El código del nuevo lote ya existe",
            "descripcion.required" => "Debes completar la descripción del traspaso",
            "cantidad.required" => "No se encontró el total de la compra",

            'fecha.required' =>
            'Debes ingresar una fecha de recepción.',

            'fecha.date' =>
            'Debes ingresar una fecha de recepción valida.',

            'hora.required' =>
            'Debes ingresar la hora de recepción.',
        ];
    }
}
