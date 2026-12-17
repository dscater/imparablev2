<?php

namespace App\Services;

use App\Models\Asistencia;
use App\Models\Inscripcion;
use App\Models\ClienteServicio;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class AsistenciaService
{
    /**
     * Validar código QR y registrar acceso.
     *
     * tipo: PLAN | SERVICIO
     */
    public function validar(string $token, string $tipo): array
    {
        $tipo = strtoupper($tipo);

        if (!in_array($tipo, ['PLAN', 'SERVICIO'])) {
            throw ValidationException::withMessages([
                'error' => 'Tipo de validación no válido.'
            ]);
        }

        if (!preg_match('/^[0-9]+-[0-9]+$/', $token)) {
            throw ValidationException::withMessages([
                'error' => 'Código QR inválido.'
            ]);
        }

        [$clienteId, $ci] = explode('-', $token);

        return DB::transaction(function () use (
            $clienteId,
            $ci,
            $tipo
        ) {
            $registro = $tipo === 'PLAN'
                ? $this->buscarInscripcion($clienteId, $ci)
                : $this->buscarServicio($clienteId, $ci);

            // Bloquear el registro para evitar descuentos simultáneos.
            $registro = $tipo === 'PLAN'
                ? Inscripcion::whereKey($registro->id)
                ->lockForUpdate()
                ->first()
                : ClienteServicio::whereKey($registro->id)
                ->lockForUpdate()
                ->first();

            if (!$registro || !$registro->cliente) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró el registro del cliente.'
                ]);
            }

            $registro->loadMissing([
                'cliente',
                'producto',
                'sucursal'
            ]);

            $this->validarEstado($registro);

            $producto = $registro->producto;

            if (!$producto) {
                throw ValidationException::withMessages([
                    'error' => 'No se encontró el producto contratado.'
                ]);
            }

            $hoy = Carbon::now('America/La_Paz')->startOfDay();
            $ahora = Carbon::now('America/La_Paz');

            // Validaciones específicas.
            if ($tipo === 'PLAN') {
                $this->validarPlan($registro, $producto, $hoy, $ahora);
            } else {
                $this->validarServicio($registro, $producto, $hoy);
            }

            // Evitar dos registros del mismo tipo el mismo día.
            $consulta = Asistencia::whereDate('fecha', $hoy);

            if ($tipo === 'PLAN') {
                $consulta->where('inscripcion_id', $registro->id);
            } else {
                $consulta->where('cliente_servicio_id', $registro->id);
            }

            if ($consulta->exists()) {
                throw ValidationException::withMessages([
                    'error' => 'El cliente ya registró su acceso el día de hoy.'
                ]);
            }

            // Registrar asistencia.
            $asistencia = Asistencia::create([
                'inscripcion_id' => $tipo === 'PLAN'
                    ? $registro->id
                    : null,

                'cliente_servicio_id' => $tipo === 'SERVICIO'
                    ? $registro->id
                    : null,

                'cliente_id' => $registro->cliente_id,
                'sucursal_id' => $registro->sucursal_id,
                'fecha' => $hoy->toDateString(),
                'hora' => $ahora->format('H:i:s'),
                'user_id' => auth()->id(),
            ]);

            // Aplicar descuento correspondiente.
            if ($tipo === 'PLAN' && (int) $producto->indefinido === 1) {
                $registro->decrement('dias_restantes');
                $registro->refresh();
            }

            if (
                $tipo === 'SERVICIO' &&
                (bool) $registro->indefinido
            ) {
                $registro->increment('sesiones_utilizadas');
                $registro->refresh();
            }

            return $this->respuesta(
                $registro,
                $producto,
                $asistencia,
                $tipo
            );
        });
    }

    /**
     * Buscar inscripción por código de cliente.
     */
    private function buscarInscripcion(
        string $clienteId,
        string $ci
    ): Inscripcion {
        $registro = Inscripcion::with([
            'cliente',
            'producto',
            'sucursal'
        ])
            ->where('cliente_id', $clienteId)
            ->whereHas('cliente', function ($query) use ($ci) {
                $query->where('ci', $ci);
            })
            ->where('status', 1)
            ->first();

        if (!$registro) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró una inscripción para este cliente.'
            ]);
        }

        return $registro;
    }

    /**
     * Buscar servicio por código de cliente.
     */
    private function buscarServicio(
        string $clienteId,
        string $ci
    ): ClienteServicio {
        $registro = ClienteServicio::with([
            'cliente',
            'producto',
            'sucursal'
        ])
            ->where('cliente_id', $clienteId)
            ->whereHas('cliente', function ($query) use ($ci) {
                $query->where('ci', $ci);
            })
            ->where('status', 1)
            ->first();

        if (!$registro) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró un servicio para este cliente.'
            ]);
        }

        return $registro;
    }

    /**
     * Validar estado general.
     */
    private function validarEstado($registro): void
    {
        if ((int) $registro->status !== 1) {
            throw ValidationException::withMessages([
                'error' => 'El registro no está disponible.'
            ]);
        }

        if ((int) $registro->estado !== 1) {
            $mensaje = match ((int) $registro->estado) {
                0 => 'El registro se encuentra finalizado.',
                2 => 'El registro se encuentra pausado.',
                3 => 'El registro se encuentra pendiente.',
                default => 'El registro no está activo.',
            };

            throw ValidationException::withMessages([
                'error' => $mensaje
            ]);
        }
    }

    /**
     * Validaciones de PLAN.
     */
    private function validarPlan(
        Inscripcion $inscripcion,
        $producto,
        Carbon $hoy,
        Carbon $ahora
    ): void {
        if ((int) $producto->indefinido === 1) {

            if (
                $inscripcion->dias_restantes === null ||
                $inscripcion->dias_restantes <= 0
            ) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene días disponibles.'
                ]);
            }
        } else {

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

        $this->validarHorario($producto, $ahora);
    }

    /**
     * Validaciones de SERVICIO.
     */
    private function validarServicio(
        ClienteServicio $servicio,
        $producto,
        Carbon $hoy
    ): void {
        // Servicio por sesiones.
        if ((bool) $servicio->indefinido) {

            if (
                $servicio->sesiones_totales === null ||
                $servicio->sesiones_utilizadas >= $servicio->sesiones_totales
            ) {
                throw ValidationException::withMessages([
                    'error' => 'El servicio no tiene sesiones disponibles.'
                ]);
            }
        } else {

            // Servicio por fecha.
            if (!$servicio->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'El servicio no tiene fecha de vencimiento.'
                ]);
            }

            if (
                Carbon::parse($servicio->fecha_fin)
                ->startOfDay()
                ->lt($hoy)
            ) {
                throw ValidationException::withMessages([
                    'error' => 'El servicio se encuentra vencido.'
                ]);
            }
        }
    }

    /**
     * Validar horario del producto.
     */
    private function validarHorario($producto, Carbon $ahora): void
    {
        if (
            $producto->horario != 'COMPLETO' &&
            $producto->hora_ini &&
            $producto->hora_fin
        ) {
            $horaActual = $ahora->format('H:i:s');

            $horaInicio = Carbon::parse($producto->hora_ini)
                ->format('H:i:s');

            $horaFin = Carbon::parse($producto->hora_fin)
                ->format('H:i:s');

            if (
                $horaActual < $horaInicio ||
                $horaActual > $horaFin
            ) {
                throw ValidationException::withMessages([
                    'error' => 'El horario de ingreso no corresponde al plan contratado.'
                ]);
            }
        }
    }

    /**
     * Respuesta unificada para PLAN y SERVICIO.
     */
    private function respuesta(
        $registro,
        $producto,
        Asistencia $asistencia,
        string $tipo
    ): array {
        $cliente = $registro->cliente;

        return [
            'success' => true,
            'message' => $tipo === 'PLAN'
                ? 'Acceso permitido. Asistencia registrada.'
                : 'Servicio validado. Acceso registrado.',

            'data' => [
                'tipo' => $tipo,

                'cliente' => [
                    'id' => $cliente->id,
                    'nombre' => $cliente->full_name
                        ?? $cliente->nombre
                        ?? 'Cliente',
                    'correo' => $cliente->correo,
                ],

                'producto' => [
                    'nombre' => $producto->nombre,
                    'horario' => $producto->horario,
                    'hora_ini' => $producto->hora_ini,
                    'hora_fin' => $producto->hora_fin,
                    'indefinido' => (int) $producto->indefinido,
                ],

                'registro' => [
                    'id' => $registro->id,
                    'fecha_inicio' => $registro->fecha_inicio,
                    'fecha_fin' => $registro->fecha_fin,

                    // PLAN
                    'dias_restantes' => $tipo === 'PLAN'
                        ? $registro->dias_restantes
                        : null,

                    // SERVICIO
                    'sesiones_totales' => $tipo === 'SERVICIO'
                        ? $registro->sesiones_totales
                        : null,

                    'sesiones_utilizadas' => $tipo === 'SERVICIO'
                        ? $registro->sesiones_utilizadas
                        : null,

                    'sesiones_restantes' => $tipo === 'SERVICIO'
                        ? max(
                            0,
                            (int) $registro->sesiones_totales -
                                (int) $registro->sesiones_utilizadas
                        )
                        : null,

                    'indefinido' => $tipo === 'PLAN'
                        ? (bool) $producto->indefinido
                        : (bool) $registro->indefinido,
                ],

                'asistencia' => [
                    'id' => $asistencia->id,
                    'fecha' => Carbon::parse($asistencia->fecha)
                        ->format('d/m/Y'),
                    'hora' => Carbon::parse($asistencia->hora)
                        ->format('H:i'),
                ],
            ]
        ];
    }
}
