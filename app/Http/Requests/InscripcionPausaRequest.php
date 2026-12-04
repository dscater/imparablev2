<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class InscripcionPausaRequest extends FormRequest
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
            "fecha_pausa" => "required|date",
            "dias_pausa" => "required|integer|min:1",
            "justificacion_pausa" => "required|string|min:2",
        ];
    }

    public function messages()
    {
        return [
            "fecha_pausa.required" => "Debes indicar la fecha en que inicia la pausa",
            "fecha_pausa.date" => "Debes indicar una fecha valida",
            "dias_pausa.required" => "Debes indicar los días de pausa",
            "dias_pausa.integer" => "Debes indicar un valor entero positivo",
            "dias_pausa.min" => "Debes indicar un valor como minímo de :min",
            "justificacion_pausa.required" => "Debes indicar la justificación de pausa",
        ];
    }
}
