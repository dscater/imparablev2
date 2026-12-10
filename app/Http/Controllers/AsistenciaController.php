<?php

namespace App\Http\Controllers;

use App\Models\Inscripcion;
use App\Models\Asistencia;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response;

class AsistenciaController extends Controller
{
    /**
     * Pantalla principal del control de asistencia.
     */
    public function index(): Response
    {
        return Inertia::render('Asistencia/Index');
    }

    /**
     * Validar QR y registrar asistencia.
     */
    public function validar(Request $request): JsonResponse
    {
        $request->validate([
            'token' => [
                'required',
                'string',
                'max:50',
                'regex:/^[0-9]+-[0-9]+$/'
            ],
        ]);

        DB::beginTransaction();

        try {

            $partes = explode('-', $request->token);

            if (count($partes) !== 2) {
                return response()->json([
                    'success' => false,
                    'message' => 'Código QR inválido.'
                ], 422);
            }

            [$clienteId, $ci] = $partes;

            // Buscar inscripción y bloquear el registro
            $inscripcion = Inscripcion::where('cliente_id', $clienteId)
                ->whereHas('cliente', function ($query) use ($ci) {
                    $query->where('ci', $ci);
                })
                ->where('status', 1)
                ->where('estado', 1)
                ->with(['cliente', 'producto', 'sucursal'])
                ->first();

            if (!$inscripcion) {
                throw ValidationException::withMessages([
                    'error' => 'Código QR no reconocido.'
                ]);
            }

            // Cargar relaciones
            $inscripcion->load([
                'cliente',
                'producto',
                'sucursal'
            ]);

            // Verificar que no esté eliminada
            if ($inscripcion->status != 1) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no está disponible.'
                ]);
            }

            // Verificar estado
            if ($inscripcion->estado != 1) {
                $mensaje = match ((int) $inscripcion->estado) {
                    0 => 'La inscripción se encuentra inactiva.',
                    2 => 'La inscripción se encuentra pausada.',
                    default => 'La inscripción no está activa.',
                };

                throw ValidationException::withMessages([
                    'error' => $mensaje
                ]);
            }

            // Verificar cliente
            if (!$inscripcion->cliente) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró el cliente.'
                ]);
            }

            // Verificar producto
            if (!$inscripcion->producto) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró el producto de la inscripción.'
                ]);
            }

            $producto = $inscripcion->producto;

            $hoy = Carbon::today();

            // Verificar vigencia y disponibilidad
            if ($producto->indefinido == 1) {

                // Producto que descuenta días
                if (
                    $inscripcion->dias_restantes === null ||
                    $inscripcion->dias_restantes <= 0
                ) {
                    throw ValidationException::withMessages([
                        'error' => 'La inscripción no tiene días disponibles.'
                    ]);
                }
            } else {

                // Producto con fecha de vencimiento
                if (!$inscripcion->fecha_fin) {
                    throw ValidationException::withMessages([
                        'error' => 'La inscripción no tiene fecha de vencimiento.'
                    ]);
                }

                if (
                    Carbon::parse($inscripcion->fecha_fin)
                    ->startOfDay()
                    ->lt($hoy)
                ) {
                    throw ValidationException::withMessages([
                        'error' => 'La inscripción se encuentra vencida.'
                    ]);
                }
            }

            // Verificar si ya registró asistencia hoy
            $asistenciaExistente = Asistencia::where(
                'inscripcion_id',
                $inscripcion->id
            )
                ->whereDate('fecha', $hoy)
                ->exists();

            if ($asistenciaExistente) {
                throw ValidationException::withMessages([
                    'error' => 'El cliente ya registró su asistencia el día de hoy.'
                ]);
            }

            // Verificar horario del producto
            if (
                $producto->horario != 'COMPLETO' &&
                $producto->hora_ini &&
                $producto->hora_fin
            ) {

                $horaActual = Carbon::now()->format('H:i:s');

                $horaInicio = Carbon::parse(
                    $producto->hora_ini
                )->format('H:i:s');

                $horaFin = Carbon::parse(
                    $producto->hora_fin
                )->format('H:i:s');

                if (
                    $horaActual < $horaInicio ||
                    $horaActual > $horaFin
                ) {
                    throw ValidationException::withMessages([
                        'error' => 'El horario de ingreso no corresponde al plan contratado.'
                    ]);
                }
            }

            // Registrar asistencia
            $asistencia = Asistencia::create([
                'inscripcion_id' => $inscripcion->id,
                'cliente_id' => $inscripcion->cliente_id,
                'sucursal_id' => $inscripcion->sucursal_id,
                'fecha' => $hoy->toDateString(),
                'hora' => Carbon::now()->format('H:i:s'),
                'user_id' => auth()->id(),
            ]);

            // Descontar día si corresponde
            if ($producto->indefinido == 1) {

                $inscripcion->decrement('dias_restantes');

                $inscripcion->refresh();
            }

            DB::commit();

            // Respuesta para Vue
            return response()->json([
                'success' => true,
                'message' => 'Acceso permitido. Asistencia registrada.',

                'data' => [
                    'asistencia_id' => $asistencia->id,

                    'cliente' => [
                        'id' => $inscripcion->cliente->id,
                        'nombre' => $inscripcion->cliente->full_name
                            ?? $inscripcion->cliente->nombre
                            ?? 'Cliente',
                        'correo' => $inscripcion->cliente->correo,
                    ],

                    'producto' => [
                        'nombre' => $producto->nombre,
                        'horario' => $producto->horario,
                        'hora_ini' => $producto->hora_ini,
                        'hora_fin' => $producto->hora_fin,
                        'indefinido' => (int) $producto->indefinido,
                    ],

                    'inscripcion' => [
                        'id' => $inscripcion->id,
                        'fecha_inicio' => $inscripcion->fecha_inicio,
                        'fecha_fin' => $inscripcion->fecha_fin,
                        'dias_restantes' => $inscripcion->dias_restantes,
                        'dias_restantes_calculados' =>
                        $inscripcion->dias_restantes_calculados,
                    ],

                    'asistencia' => [
                        'fecha' => $asistencia->fecha->format('d/m/Y'),
                        'hora' => Carbon::parse(
                            $asistencia->hora
                        )->format('H:i'),
                    ],
                ]
            ]);
        } catch (ValidationException $e) {

            DB::rollBack();

            return response()->json([
                'success' => false,
                'message' => collect($e->errors())->flatten()->first(),
            ], 422);
        } catch (\Throwable $e) {

            DB::rollBack();

            report($e);

            return response()->json([
                'success' => false,
                'message' => 'No fue posible procesar la asistencia.'
            ], 500);
        }
    }

    /**
     * Historial reciente de asistencias.
     */
    public function historial(): JsonResponse
    {
        try {

            $asistencias = Asistencia::with([
                'cliente',
                'inscripcion.producto',
                'sucursal'
            ])
                ->orderByDesc('fecha')
                ->orderByDesc('hora')
                ->limit(10)
                ->get();

            return response()->json([
                'success' => true,
                'data' => $asistencias->map(function ($item) {

                    return [
                        'id' => $item->id,
                        'cliente' => $item->cliente?->nombre_completo
                            ?? $item->cliente?->nombre
                            ?? 'Cliente',
                        'producto' => $item->inscripcion?->producto?->nombre,
                        'sucursal' => $item->sucursal?->nombre,
                        'fecha' => Carbon::parse($item->fecha)->format('d/m/Y'),
                        'hora' => Carbon::parse($item->hora)->format('H:i'),
                    ];
                })
            ]);
        } catch (\Throwable $e) {

            report($e);

            return response()->json([
                'success' => false,
                'message' => 'No fue posible obtener el historial.'
            ], 500);
        }
    }
}
