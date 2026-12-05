<?php

namespace App\Services;

use App\Models\Configuracion;
use App\Services\HistorialAccionService;
use App\Models\Inscripcion;
use App\Models\Producto;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Exception;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Validation\ValidationException;
use Carbon\Carbon;
use Illuminate\Support\Facades\Auth;
use App\Models\InscripcionPausa;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

class InscripcionService
{
    private $modulo = "INSCRIPCIONES";

    public function __construct(private  CargarArchivoService $cargarArchivoService, private HistorialAccionService $historialAccionService) {}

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
    public function listadoPaginado(int $length, int $page, string $search, array $columnsSerachLike = [], array $columnsFilter = [], array $columnsBetweenFilter = [], array $orderBy = []): LengthAwarePaginator
    {
        $inscripcions = Inscripcion::select("inscripcions.*")
            ->where("status", 1)
            ->with([
                'sucursal:id,nombre',
                'user_cliente:id,nombre,paterno,materno',
                'user:id,nombre,paterno,materno',
                'cliente:id,nombre,paterno,materno,ci,ci_exp,fecha_nac,fono,correo,foto',
                'producto:id,nombre,indefinido,duracion_dias',
                'pausaActiva',
                'pausaProgramada',
                'venta_detalle:id,venta_id,producto_id',
            ]);

        // Filtros exactos
        foreach ($columnsFilter as $key => $value) {
            if (!is_null($value)) {
                $inscripcions->where("inscripcions.$key", $value);
            }
        }

        // Filtros por rango
        foreach ($columnsBetweenFilter as $key => $value) {
            if (isset($value[0], $value[1])) {
                $inscripcions->whereBetween("inscripcions.$key", $value);
            }
        }

        // Búsqueda en múltiples columnas con LIKE
        if (!empty($search) && !empty($columnsSerachLike)) {
            $inscripcions->where(function ($query) use ($search, $columnsSerachLike) {
                foreach ($columnsSerachLike as $col) {
                    $query->orWhere("$col", "LIKE", "%$search%");
                }
            });
        }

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
    public function crear(array $datos): Inscripcion
    {
        $inscripcion = Inscripcion::create([
            "nombre" => mb_strtoupper($datos["nombre"]),
        ]);

        // registrar accion
        $this->historialAccionService->registrarAccion($this->modulo, "CREACIÓN", "REGISTRO UNA INSCRIPCIÓN", $inscripcion);

        return $inscripcion;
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

        $hoy = today();

        $fechaInicioPausa = Carbon::parse($pausa->fecha_inicio)->startOfDay();

        // No aplicar una pausa antes de su fecha programada.
        if ($fechaInicioPausa->gt($hoy)) {
            throw ValidationException::withMessages([
                'error' => 'Todavía no corresponde aplicar esta pausa.',
            ]);
        }

        // Bloquear la inscripción.
        $inscripcion = Inscripcion::with('producto')
            ->lockForUpdate()
            ->findOrFail($pausa->inscripcion_id);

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

        // Guardar el estado anterior para el historial.
        $oldInscripcion = clone $inscripcion;

        // 1. Productos de duración fija.
        if ($producto->indefinido == 0) {

            if (!$inscripcion->fecha_fin) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción no tiene fecha de vencimiento.',
                ]);
            }

            $fechaFinAnterior = Carbon::parse($inscripcion->fecha_fin)->startOfDay();

            // Verificar nuevamente la vigencia al momento de aplicar la pausa.
            if ($fechaInicioPausa->gt($fechaFinAnterior)) {
                throw ValidationException::withMessages([
                    'error' => 'La inscripción venció antes de comenzar la pausa programada.',
                ]);
            }

            // Calcular los días restantes, incluyendo el día de inicio y vencimiento.
            $diasRestantes = $fechaInicioPausa->diffInDays($fechaFinAnterior) + 1;

            // Extender la fecha de vencimiento por los días de pausa.
            $fechaFinNueva = $fechaFinAnterior->copy()
                ->addDays($pausa->dias_pausa - 1);

            // Actualizar la inscripción.
            $inscripcion->dias_restantes = $diasRestantes;
            $inscripcion->fecha_fin = $fechaFinNueva->toDateString();

            // Guardar los datos históricos de la pausa.
            $pausa->dias_restantes = $diasRestantes;
            $pausa->fecha_fin_anterior = $fechaFinAnterior->toDateString();
            $pausa->fecha_fin_nueva = $fechaFinNueva->toDateString();
        }

        // 2. Productos indefinidos.
        // No modificamos fecha_fin ni dias_restantes.

        // 3. Actualizar el estado de la inscripción.
        $inscripcion->estado = 2;
        $inscripcion->save();

        // 4. Actualizar el historial de pausas.
        $pausa->estado = 'ACTIVA';
        $pausa->fecha_aplicacion = now();
        $pausa->user_aplicacion_id = Auth::id();

        $pausa->save();

        // 5. Registrar la acción.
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
