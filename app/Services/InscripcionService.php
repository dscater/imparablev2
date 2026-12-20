<?php

namespace App\Services;

use App\Models\Cliente;
use App\Models\Configuracion;
use App\Services\HistorialAccionService;
use App\Models\Inscripcion;
use App\Models\Producto;
use App\Models\InscripcionPausa;
use App\Models\User;
use App\Models\VentaDetalle;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Validation\ValidationException;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

class InscripcionService
{
    private $modulo = "INSCRIPCIONES";

    public function __construct(
        private  CargarArchivoService $cargarArchivoService,
        private HistorialAccionService $historialAccionService,
        private UserService $user_service
    ) {}

    public function listado(): Collection
    {
        $inscripcions = Inscripcion::select("inscripcions.*")
            ->with([
                'sucursal:id,nombre',
                'user_cliente:id,nombre,paterno,materno',
                'user:id,nombre,paterno,materno',
                'cliente:id,nombre,paterno,materno,ci,ci_exp,fecha_nac,fono,correo,foto',
                'producto:id,nombre,indefinido,duracion_dias',
                'venta_detalle:id,venta_id,producto_id',
            ]);

        $inscripcions = $inscripcions->get();
        return $inscripcions;
    }
    /**
     * Lista de inscripcions paginado con filtros
     *
     * @param integer $length
     * @param integer $page
     * @param string $search
     * @param array $columnsSerachLike
     * @param array $columnsFilter
     * @return LengthAwarePaginator
     */
    public function listadoPaginado(
        int $length,
        int $page,
        string $search,
        $estado,
        $producto_id,
        array $orderBy = []
    ): LengthAwarePaginator {
        $inscripcions = Inscripcion::select("inscripcions.*")
            ->where("status", 1)
            ->with([
                'sucursal:id,nombre',
                'user_cliente:id,codigo,nombre,paterno,materno',
                'user:id,nombre,paterno,materno',
                'cliente:id,nombre,paterno,materno,ci,ci_exp,fecha_nac,fono,correo,foto',
                'producto:id,nombre,indefinido,duracion_dias',
                'pausaActiva',
                'pausaProgramada',
                'venta_detalle:id,venta_id,producto_id',
            ]);

        $inscripcions->when(trim($search ?? '') !== '', function ($q) use ($search) {
            $q->whereHas('cliente', function ($q2) use ($search) {
                $q2->buscarNombre($search);
            });
        });

        $inscripcions->when(isset($producto_id) && trim($producto_id) != '', function ($q) use ($producto_id) {
            $q->where("producto_id", $producto_id);
        });

        $inscripcions->when(isset($estado) && trim($estado) != '', function ($q) use ($estado) {
            $q->where("estado", $estado);
        });

        // Ordenamiento
        foreach ($orderBy as $value) {
            if (isset($value[0], $value[1])) {
                $inscripcions->orderBy($value[0], $value[1]);
            }
        }


        $inscripcions = $inscripcions->paginate($length, ['*'], 'page', $page);
        return $inscripcions;
    }

    /**
     * Crear inscripcion
     *
     * @param array $datos
     * @return Inscripcion
     */
    public function crear(array $datos, VentaDetalle $venta_detalle)
    {
        $cliente = Cliente::findOrFail($datos["cliente_id"]);

        // Obtener o crear usuario del cliente
        $user_cliente = $this->user_service
            ->obtenerOCrearUsuarioCliente($cliente);

        $fecha_inicio = Carbon::parse($datos["fecha_inicio"])
            ->startOfDay();

        $hoy = Carbon::today();

        // Obtener producto
        $producto = $venta_detalle->producto;

        $inscripcionOrigen = null;

        if (!empty($datos['inscripcion_origen_id'])) {
            $inscripcionOrigen = Inscripcion::where('status', 1)
                ->lockForUpdate()
                ->findOrFail($datos['inscripcion_origen_id']);

            // La fecha debe ser posterior a la fecha final
            // solamente cuando la inscripción anterior tiene fecha_fin.
            if ($inscripcionOrigen->fecha_fin) {
                $fechaFinActual = Carbon::parse(
                    $inscripcionOrigen->fecha_fin
                )->startOfDay();

                if ($fecha_inicio->lte($fechaFinActual)) {
                    throw ValidationException::withMessages([
                        'fecha_inicio' => 'La fecha de inicio debe ser posterior al '
                            . $fechaFinActual->format('d/m/Y'),
                    ]);
                }
            }
        }


        // Calcular fecha de finalización
        $fecha_fin = null;

        if (!$producto->indefinido) {
            $fecha_fin = $fecha_inicio->copy()
                ->addDays($producto->duracion_dias - 1);
        }

        // Determinar estado inicial
        if ($fecha_inicio->gt($hoy)) {

            // Fecha futura
            $estado = 3;
        } elseif (
            $fecha_fin !== null &&
            $fecha_fin->lt($hoy)
        ) {

            // Fecha de finalización vencida
            $estado = 0;
        } else {

            // Fecha actual o anterior todavía vigente
            $estado = 1;
        }

        // Calcular días restantes
        if ((int) $producto->indefinido === 1) {
            // Plan por días de consumo, sin fecha de vencimiento.
            $dias_restantes = (int) $producto->duracion_dias;
        } elseif ($estado == 3) {
            // Plan fijo con inicio futuro.
            $dias_restantes = (int) $producto->duracion_dias;
        } elseif ($estado == 1 && $fecha_fin !== null) {
            // Plan fijo actualmente vigente.
            $dias_restantes = (int) $hoy->diffInDays($fecha_fin) + 1;
        } else {
            $dias_restantes = 0;
        }

        return $venta_detalle->inscripcions()->create([
            "sucursal_id" => $datos["sucursal_id"],
            "user_cliente_id" => $user_cliente->id,
            'inscripcion_origen_id' => $inscripcionOrigen?->id,
            "cliente_id" => $cliente->id,
            "producto_id" => $producto->id,
            "fecha_inicio" => $fecha_inicio->format('Y-m-d'),
            "estado" => $estado,
            "dias_restantes" => $dias_restantes,
            "fecha_fin" => $fecha_fin?->format('Y-m-d'),
            "declaracion_jurada" => $datos["declaracion_jurada"] ?? null,
            "fecha" => $datos["fecha"],
            "hora" => $datos["hora"],
            "user_id" => $datos["user_id"],
        ]);
    }

    public function actualizarEstados()
    {
        $hoy = Carbon::today();

        $resultado = [
            'activadas' => 0,
            'finalizadas' => 0,
            'pausas_aplicadas' => 0,
            'pausas_finalizadas' => 0,
            'reactivadas' => 0,
        ];

        /*
    |--------------------------------------------------------------------------
    | 1. ACTIVAR O FINALIZAR INSCRIPCIONES PENDIENTES
    |--------------------------------------------------------------------------
    */

        $pendientes = Inscripcion::where('estado', 3)
            ->where('status', 1)
            ->whereDate('fecha_inicio', '<=', $hoy)
            ->get();

        foreach ($pendientes as $inscripcion) {

            $fecha_fin = $inscripcion->fecha_fin
                ? Carbon::parse($inscripcion->fecha_fin)
                : null;

            // Si ya venció
            if ($fecha_fin && $fecha_fin->lt($hoy)) {

                $inscripcion->update([
                    'estado' => 0,
                    'dias_restantes' => 0,
                ]);

                $resultado['finalizadas']++;
            } else {

                // Todavía está vigente o es indefinida
                $dias_restantes = $fecha_fin
                    ? (int) $hoy->diffInDays($fecha_fin) + 1
                    : 0;

                $inscripcion->update([
                    'estado' => 1,
                    'dias_restantes' => $dias_restantes,
                ]);

                $resultado['activadas']++;
            }
        }

        /*
    |--------------------------------------------------------------------------
    | 2. FINALIZAR PAUSAS QUE YA TERMINARON
    |--------------------------------------------------------------------------
    */

        $this->finalizarPausasVencidas($hoy, $resultado);

        /*
    |--------------------------------------------------------------------------
    | 3. APLICAR PAUSAS PROGRAMADAS
    |--------------------------------------------------------------------------
    */
        $pausas_programadas = InscripcionPausa::with('inscripcion')
            ->where('estado', 'PROGRAMADA')
            ->whereDate('fecha_inicio', '<=', $hoy)
            ->orderBy('fecha_inicio')
            ->get();

        foreach ($pausas_programadas as $pausa) {

            $inscripcion = $pausa->inscripcion;

            if (!$inscripcion || $inscripcion->status != 1) {
                continue;
            }

            if ($inscripcion->estado != 1) {
                continue;
            }

            // Evitar pausas simultáneas
            $tiene_pausa_activa = InscripcionPausa::where(
                'inscripcion_id',
                $inscripcion->id
            )
                ->where('estado', 'ACTIVA')
                ->exists();

            if ($tiene_pausa_activa) {
                continue;
            }

            // Aplicar utilizando la lógica existente
            $this->aplicarPausa($pausa);

            $resultado['pausas_aplicadas']++;
        }

        /*
    |--------------------------------------------------------------------------
    | 4. FINALIZAR PAUSAS QUE TERMINARON
    |--------------------------------------------------------------------------
    |
    | Se ejecuta nuevamente porque podría existir una pausa
    | que comenzó y terminó mientras el usuario no ingresaba.
    |
    */

        $this->finalizarPausasVencidas($hoy, $resultado);

        /*
    |--------------------------------------------------------------------------
    | 5. FINALIZAR INSCRIPCIONES ACTIVAS VENCIDAS
    |--------------------------------------------------------------------------
    */

        $vencidas = Inscripcion::where('estado', 1)
            ->where('status', 1)
            ->whereNotNull('fecha_fin')
            ->whereDate('fecha_fin', '<', $hoy)
            ->get();

        foreach ($vencidas as $inscripcion) {

            $inscripcion->update([
                'estado' => 0,
                'dias_restantes' => 0,
            ]);

            $resultado['finalizadas']++;
        }

        return $resultado;
    }

    private function finalizarPausasVencidas(
        Carbon $hoy,
        array &$resultado
    ) {
        $pausas = InscripcionPausa::with('inscripcion')
            ->where('estado', 'ACTIVA')
            ->whereDate('fecha_fin_pausa', '<', $hoy)
            ->get();

        foreach ($pausas as $pausa) {

            $inscripcion = $pausa->inscripcion;

            if (!$inscripcion) {
                continue;
            }

            // La fecha nueva ya fue calculada al aplicar la pausa.
            $fechaFin = $pausa->fecha_fin_nueva
                ?? $pausa->fecha_fin_anterior;

            $fechaFin = $fechaFin
                ? Carbon::parse($fechaFin)->startOfDay()
                : null;

            if (
                $inscripcion->status == 1 &&
                $inscripcion->estado == 2
            ) {

                // Actualizar fecha de finalización.
                $inscripcion->fecha_fin = $fechaFin?->toDateString();

                if ($fechaFin && $fechaFin->lt($hoy)) {

                    // La inscripción ya venció.
                    $inscripcion->estado = 0;
                    $inscripcion->dias_restantes = 0;
                } else {

                    // Reactivar inscripción.
                    $inscripcion->estado = 1;

                    $inscripcion->dias_restantes = $fechaFin
                        ? (int) $hoy->diffInDays($fechaFin) + 1
                        : 0;

                    $resultado['reactivadas']++;
                }

                $inscripcion->save();
            }

            // Finalizar pausa.
            $pausa->update([
                'estado' => 'FINALIZADA',
                'fecha_reactivacion' => now(),
            ]);

            $resultado['pausas_finalizadas']++;
        }
    }

    public function generarQr(Inscripcion $inscripcion): string
    {
        $codigo = $inscripcion->user_cliente ?? NULL;
        if (!$codigo) {
            throw new \RuntimeException("No se encontró el código de usuario del cliente");
        }
        $configuracion = Configuracion::first();
        $logo = "/imgs/" . $configuracion->logo;
        // debido a la configuracion de QrCode que ya apunta a la ruta principal del sistema
        if (!file_exists(public_path($logo))) {
            throw new \RuntimeException('No se encontró el logo del gimnasio.');
        }

        return QrCode::format('png')
            ->errorCorrection('H')
            ->size(500)
            ->margin(2)
            // debido a la configuracion de QrCode que ya apunta a la ruta principal del sistema
            ->merge("/public/" . $logo, 0.20)
            ->generate($codigo);
    }

    public function generarTarjeta(Inscripcion $inscripcion): string
    {
        $codigo = $inscripcion->user_cliente->codigo ?? NULL;
        if (!$codigo) {
            throw new \RuntimeException("No se encontró el código de usuario del cliente");
        }

        // ==========================================
        // CONFIGURACIÓN
        // ==========================================

        $ancho = 900;
        $alto = 1200;

        $logoPath = public_path('imgs/logo.png');

        $fontRegular = public_path('imgs/fonts/DejaVuSans.ttf');
        $fontBold = public_path('imgs/fonts/DejaVuSans-Bold.ttf');

        foreach ([$logoPath, $fontRegular, $fontBold] as $archivo) {
            if (!file_exists($archivo)) {
                throw new \RuntimeException(
                    "No se encontró el archivo: {$archivo}"
                );
            }
        }

        if (!function_exists('imagettftext')) {
            throw new \RuntimeException(
                'GD necesita estar compilado con soporte FreeType.'
            );
        }

        // ==========================================
        // GENERAR QR
        // ==========================================

        $qrPng = QrCode::format('png')
            ->errorCorrection('H')
            ->size(600)
            ->margin(3)
            ->generate($codigo);

        $qr = imagecreatefromstring($qrPng);

        if (!$qr) {
            throw new \RuntimeException('No se pudo generar el QR.');
        }

        // ==========================================
        // CREAR LIENZO
        // ==========================================

        $imagen = imagecreatetruecolor($ancho, $alto);

        imagealphablending($imagen, true);
        imagesavealpha($imagen, true);

        $blanco = imagecolorallocate($imagen, 255, 255, 255);
        $negro = imagecolorallocate($imagen, 25, 29, 33);
        $gris = imagecolorallocate($imagen, 110, 115, 120);
        $grisClaro = imagecolorallocate($imagen, 245, 246, 247);
        $verde = imagecolorallocate($imagen, 42, 174, 70);

        imagefill($imagen, 0, 0, $blanco);

        // Franja superior
        imagefilledrectangle(
            $imagen,
            0,
            0,
            $ancho,
            18,
            $verde
        );

        // ==========================================
        // LOGO DEL GIMNASIO
        // ==========================================

        $logo = imagecreatefrompng($logoPath);

        if (!$logo) {
            throw new \RuntimeException('No se pudo abrir el logo.');
        }

        $logoW = imagesx($logo);
        $logoH = imagesy($logo);

        $maxLogoW = 330;
        $maxLogoH = 170;

        $ratio = min(
            $maxLogoW / $logoW,
            $maxLogoH / $logoH
        );

        $newLogoW = (int) ($logoW * $ratio);
        $newLogoH = (int) ($logoH * $ratio);

        $logoRedimensionado = imagecreatetruecolor(
            $newLogoW,
            $newLogoH
        );

        imagealphablending($logoRedimensionado, false);
        imagesavealpha($logoRedimensionado, true);

        $transparente = imagecolorallocatealpha(
            $logoRedimensionado,
            255,
            255,
            255,
            127
        );

        imagefill($logoRedimensionado, 0, 0, $transparente);

        imagecopyresampled(
            $logoRedimensionado,
            $logo,
            0,
            0,
            0,
            0,
            $newLogoW,
            $newLogoH,
            $logoW,
            $logoH
        );

        imagecopy(
            $imagen,
            $logoRedimensionado,
            (int) (($ancho - $newLogoW) / 2),
            55,
            0,
            0,
            $newLogoW,
            $newLogoH
        );

        // ==========================================
        // ENCABEZADO
        // ==========================================

        $this->textoCentrado(
            $imagen,
            'IDENTIFICACIÓN DE CLIENTE',
            270,
            25,
            $negro,
            $fontBold
        );

        $this->textoCentrado(
            $imagen,
            'Tu acceso al gimnasio',
            310,
            17,
            $gris,
            $fontRegular
        );

        // ==========================================
        // QR CON MARCO
        // ==========================================

        $qrSize = 490;
        $qrX = (int) (($ancho - $qrSize) / 2);
        $qrY = 355;

        // Fondo verde del marco
        imagefilledrectangle(
            $imagen,
            $qrX - 12,
            $qrY - 12,
            $qrX + $qrSize + 12,
            $qrY + $qrSize + 12,
            $verde
        );

        // Fondo blanco
        imagefilledrectangle(
            $imagen,
            $qrX - 5,
            $qrY - 5,
            $qrX + $qrSize + 5,
            $qrY + $qrSize + 5,
            $blanco
        );

        imagecopyresampled(
            $imagen,
            $qr,
            $qrX,
            $qrY,
            0,
            0,
            $qrSize,
            $qrSize,
            imagesx($qr),
            imagesy($qr)
        );

        // ==========================================
        // LOGO CENTRAL DEL QR
        // ==========================================

        // Fondo blanco para proteger el logo
        $centroX = (int) ($ancho / 2);
        $centroY = (int) ($qrY + $qrSize / 2);

        imagefilledellipse(
            $imagen,
            $centroX,
            $centroY,
            115,
            115,
            $blanco
        );

        $logoCentroW = 85;
        $logoCentroH = (int) (
            $logoCentroW * $logoH / $logoW
        );

        $logoCentroH = min($logoCentroH, 75);

        imagecopyresampled(
            $imagen,
            $logo,
            $centroX - (int) ($logoCentroW / 2),
            $centroY - (int) ($logoCentroH / 2),
            0,
            0,
            $logoCentroW,
            $logoCentroH,
            $logoW,
            $logoH
        );

        // ==========================================
        // CÓDIGO DEL CLIENTE
        // ==========================================

        // El código está almacenado en User
        $codigoCliente = $inscripcion->user_cliente?->codigo
            ?? 'SIN CÓDIGO';

        $codigoY = 910;

        imagefilledrectangle(
            $imagen,
            100,
            885,
            800,
            1015,
            $negro
        );

        $this->textoCentrado(
            $imagen,
            'CÓDIGO DE CLIENTE',
            935,
            20,
            $blanco,
            $fontBold
        );

        $this->textoCentrado(
            $imagen,
            $codigoCliente,
            985,
            40,
            $blanco,
            $fontBold
        );

        // ==========================================
        // INFORMACIÓN DEL PLAN
        // ==========================================

        imagefilledrectangle(
            $imagen,
            60,
            1040,
            840,
            1135,
            $grisClaro
        );

        $plan = $inscripcion->producto?->nombre ?? 'Sin plan';

        $this->textoCentrado(
            $imagen,
            $plan,
            1078,
            20,
            $negro,
            $fontBold
        );

        $fechaInicio = $inscripcion->fecha_inicio ?? '-';

        $fechaFin = $inscripcion->producto?->indefinido == 1
            ? 'VIGENCIA INDEFINIDA'
            : ($inscripcion->fecha_fin ?? '-');

        $this->textoCentrado(
            $imagen,
            "Inicio: {$fechaInicio}  |  Fin: {$fechaFin}",
            1115,
            15,
            $gris,
            $fontRegular
        );

        // ==========================================
        // PIE DE TARJETA
        // ==========================================

        $this->textoCentrado(
            $imagen,
            'PRESENTA ESTE CÓDIGO AL INGRESAR',
            1170,
            17,
            $verde,
            $fontBold
        );

        // ==========================================
        // EXPORTAR PNG EN MEMORIA
        // ==========================================

        ob_start();

        imagepng($imagen, null, 9);

        $resultado = ob_get_clean();

        // Liberar memoria
        imagedestroy($imagen);
        imagedestroy($qr);
        imagedestroy($logo);
        imagedestroy($logoRedimensionado);

        return $resultado;
    }

    private function textoCentrado(
        $imagen,
        string $texto,
        int $y,
        int $size,
        int $color,
        string $font
    ): void {
        $bbox = imagettfbbox($size, 0, $font, $texto);

        $textoAncho = $bbox[2] - $bbox[0];

        $x = (int) (
            (imagesx($imagen) - $textoAncho) / 2
        );

        imagettftext(
            $imagen,
            $size,
            0,
            $x,
            $y,
            $color,
            $font,
            $texto
        );
    }
    /**
     * Actualizar inscripcion
     *
     * @param array $datos
     * @param Inscripcion $inscripcion
     * @return Inscripcion
     */
    public function actualizar(array $datos, Inscripcion $inscripcion): Inscripcion
    {
        $old_inscripcion = clone $inscripcion;

        $inscripcion->update([
            "nombre" => mb_strtoupper($datos["nombre"]),
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "MODIFICACIÓN", "ACTUALIZÓ UNA INSCRIPCIÓN", $old_inscripcion, $inscripcion->withoutRelations());

        return $inscripcion;
    }

    public function pausar(array $datos, Inscripcion $inscripcion): Inscripcion
    {
        // Bloqueamos la inscripción para evitar solicitudes simultáneas.
        $inscripcion = Inscripcion::with('producto')
            ->lockForUpdate()
            ->findOrFail($inscripcion->id);
        // 1. La inscripción debe estar activa.
        if ($inscripcion->status != 1) {
            throw ValidationException::withMessages([
                'error' => 'No se puede pausar una inscripción eliminada.',
            ]);
        }
        if ($inscripcion->estado != 1) {
            throw ValidationException::withMessages([
                'error' => 'Solamente se pueden pausar inscripciones activas.',
            ]);
        }

        // 2. No permitir otra pausa programada o activa.
        $existePausa = InscripcionPausa::where('inscripcion_id', $inscripcion->id)
            ->whereIn('estado', ['PROGRAMADA', 'ACTIVA'])
            ->exists();

        if ($existePausa) {
            throw ValidationException::withMessages([
                'error' => 'Esta inscripción ya tiene una pausa programada o activa.',
            ]);
        }

        // 3. Obtener y validar los datos.
        $hoy = today();

        $fechaInicioPausa = Carbon::parse($datos['fecha_pausa'])->startOfDay();

        $diasPausa = (int) $datos['dias_pausa'];

        $justificacion = $datos['justificacion_pausa'];

        if ($diasPausa < 1) {
            throw ValidationException::withMessages([
                'dias_pausa' => 'Los días de pausa deben ser mayores a cero.',
            ]);
        }

        // La pausa no puede comenzar antes de hoy.
        if ($fechaInicioPausa->lt($hoy)) {
            throw ValidationException::withMessages([
                'fecha_pausa' => 'La fecha de inicio de la pausa no puede ser anterior a hoy.',
            ]);
        }

        // La pausa no puede comenzar antes de la inscripción.
        $fechaInicioInscripcion = Carbon::parse($inscripcion->fecha_inicio)->startOfDay();

        if ($fechaInicioPausa->lt($fechaInicioInscripcion)) {
            throw ValidationException::withMessages([
                'fecha_pausa' => 'La fecha de pausa no puede ser anterior al inicio de la inscripción.',
            ]);
        }

        // 4. Validaciones según el tipo de producto.
        $producto = $inscripcion->producto;

        if (!$producto) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró el producto asociado a la inscripción.',
            ]);
        }

        if ($producto->indefinido == 0) {

            // Producto de duración fija.
            if (!$inscripcion->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene una fecha de vencimiento registrada.',
                ]);
            }

            $fechaFinInscripcion = Carbon::parse($inscripcion->fecha_fin)->startOfDay();

            if ($fechaInicioPausa->gt($fechaFinInscripcion)) {
                throw ValidationException::withMessages([
                    'fecha_pausa' => 'La fecha de pausa debe estar dentro de la vigencia de la inscripción.',
                ]);
            }
        }

        // La fecha de finalización es inclusiva.
        // Ejemplo: 10 días desde el 10 hasta el 19 de diciembre.
        $fechaFinPausa = $fechaInicioPausa->copy()
            ->addDays($diasPausa - 1);

        // 5. Registrar la solicitud de pausa.
        $pausa = InscripcionPausa::create([
            'inscripcion_id' => $inscripcion->id,
            'fecha_solicitud' => $hoy->toDateString(),
            'fecha_inicio' => $fechaInicioPausa->toDateString(),
            'fecha_fin_pausa' => $fechaFinPausa->toDateString(),
            'dias_pausa' => $diasPausa,
            'justificacion' => $justificacion,
            'estado' => 'PROGRAMADA',
            'user_id' => Auth::id(),
        ]);

        // 6. Si comienza hoy, aplicar inmediatamente.
        if ($fechaInicioPausa->equalTo($hoy)) {

            $this->aplicarPausa($pausa);
        } else {

            // Si comienza en el futuro, solamente registramos la programación.
            // Todavía no modificamos la inscripción.
            $this->historialAccionService->registrarAccion(
                $this->modulo,
                'MODIFICACIÓN',
                'PROGRAMÓ UNA PAUSA DE INSCRIPCIÓN',
                clone $inscripcion,
                $inscripcion->withoutRelations()
            );
        }

        return $inscripcion->fresh();
    }

    public function aplicarPausa(InscripcionPausa $pausa): InscripcionPausa
    {
        // Bloquear la pausa para evitar que se aplique dos veces.
        $pausa = InscripcionPausa::lockForUpdate()
            ->findOrFail($pausa->id);

        if ($pausa->estado !== 'PROGRAMADA') {
            throw ValidationException::withMessages([
                'error' => 'Esta pausa ya fue aplicada, finalizada o cancelada.',
            ]);
        }

        $hoy = Carbon::today();

        $fechaInicioPausa = Carbon::parse($pausa->fecha_inicio)->startOfDay();

        $fechaFinPausa = Carbon::parse($pausa->fecha_fin_pausa)->startOfDay();

        // No aplicar una pausa antes de su fecha programada.
        if ($fechaInicioPausa->gt($hoy)) {
            throw ValidationException::withMessages([
                'error' => 'Todavía no corresponde aplicar esta pausa.',
            ]);
        }

        // Validar duración de la pausa.
        if ($pausa->dias_pausa < 1) {
            throw ValidationException::withMessages([
                'error' => 'Los días de pausa deben ser mayores a cero.',
            ]);
        }

        // Verificar que las fechas coincidan con los días registrados.
        $fechaFinEsperada = $fechaInicioPausa->copy()
            ->addDays($pausa->dias_pausa - 1);

        if (!$fechaFinPausa->equalTo($fechaFinEsperada)) {
            throw ValidationException::withMessages([
                'error' => 'Las fechas de la pausa no coinciden con su duración.',
            ]);
        }

        // Bloquear la inscripción.
        $inscripcion = Inscripcion::with('producto')
            ->lockForUpdate()
            ->findOrFail($pausa->inscripcion_id);

        if ($inscripcion->status != 1) {
            throw ValidationException::withMessages([
                'error' => 'No se puede pausar una inscripción eliminada.',
            ]);
        }

        if ($inscripcion->estado != 1) {
            throw ValidationException::withMessages([
                'error' => 'La inscripción ya no se encuentra activa.',
            ]);
        }

        $producto = $inscripcion->producto;

        if (!$producto) {
            throw ValidationException::withMessages([
                'error' => 'No se encontró el producto de la inscripción.',
            ]);
        }

        // Guardar estado anterior para el historial.
        $oldInscripcion = clone $inscripcion;

        /*
    |--------------------------------------------------------------------------
    | 1. PRODUCTOS DE DURACIÓN FIJA
    |--------------------------------------------------------------------------
    */

        if ($producto->indefinido == 0) {

            if (!$inscripcion->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene fecha de vencimiento.',
                ]);
            }

            $fechaFinAnterior = Carbon::parse($inscripcion->fecha_fin)
                ->startOfDay();

            // Verificar la vigencia al comenzar la pausa.
            if ($fechaInicioPausa->gt($fechaFinAnterior)) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción venció antes de comenzar la pausa programada.',
                ]);
            }

            // Calcular días restantes incluyendo el día de inicio y vencimiento.
            $diasRestantes = (int) $fechaInicioPausa
                ->diffInDays($fechaFinAnterior) + 1;

            // Extender la fecha por todos los días de pausa.
            $fechaFinNueva = $fechaFinAnterior->copy()
                ->addDays($pausa->dias_pausa);

            // Actualizar inscripción.
            $inscripcion->dias_restantes = $diasRestantes;
            $inscripcion->fecha_fin = $fechaFinNueva->toDateString();

            // Guardar auditoría.
            $pausa->dias_restantes = $diasRestantes;
            $pausa->fecha_fin_anterior = $fechaFinAnterior->toDateString();
            $pausa->fecha_fin_nueva = $fechaFinNueva->toDateString();
        }

        /*
    |--------------------------------------------------------------------------
    | 2. PRODUCTOS INDEFINIDOS
    |--------------------------------------------------------------------------
    |
    | No modificamos fecha_fin ni dias_restantes.
    |
    */

        /*
    |--------------------------------------------------------------------------
    | 3. ACTUALIZAR ESTADO DE INSCRIPCIÓN
    |--------------------------------------------------------------------------
    */

        $inscripcion->estado = 2;
        $inscripcion->save();

        /*
    |--------------------------------------------------------------------------
    | 4. ACTUALIZAR PAUSA
    |--------------------------------------------------------------------------
    */

        $pausa->estado = 'ACTIVA';
        $pausa->fecha_aplicacion = now();
        $pausa->user_aplicacion_id = Auth::id();

        $pausa->save();

        /*
    |--------------------------------------------------------------------------
    | 5. REGISTRAR HISTORIAL
    |--------------------------------------------------------------------------
    */

        $this->historialAccionService->registrarAccion(
            $this->modulo,
            'MODIFICACIÓN',
            'PAUSÓ UNA INSCRIPCIÓN',
            $oldInscripcion,
            $inscripcion->withoutRelations()
        );

        return $pausa->fresh();
    }

    /**
     * Eliminar inscripcion
     *
     * @param Inscripcion $inscripcion
     * @return boolean
     */
    public function eliminar(Inscripcion $inscripcion): bool|Exception
    {
        $old_inscripcion = clone $inscripcion;
        $usos = Producto::where("inscripcion_id", $inscripcion->id)->count();
        if ($usos > 0) {
            throw new Exception("No se puede eliminar este tipo de documento porque está siendo utilizado por $usos productos.");
        }

        $inscripcion->delete();

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "ELIMINACIÓN", "ELIMINÓ UNA INSCRIPCIÓN", $old_inscripcion, $inscripcion);

        return true;
    }
}
