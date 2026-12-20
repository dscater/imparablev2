<?php

namespace App\Http\Controllers;

use App\Models\Caja;
use App\Models\AperturaCaja;
use App\Services\ArqueoCajaService;
use App\Services\CajaService;
use App\Services\SucursalService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response as ResponseInertia;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\IOFactory;
use App\Services\ReporteServiceTcpdf;
use PhpOffice\PhpSpreadsheet\Style\Alignment;
use PhpOffice\PhpSpreadsheet\Style\Border;
use PhpOffice\PhpSpreadsheet\Style\Fill;
use PDF;

class AperturaCajaController extends Controller
{

    public function __construct(
        private CajaService  $caja_service,
        private SucursalService $sucursal_service
    ) {}

    public function index(Request $request): ResponseInertia
    {
        $sucursals = $this->sucursal_service->listado(1);

        $sucursalSeleccionada = $request->input('sucursal_id');
        $sucursalIds = $sucursals->pluck('id')->all();
        // Validar la sucursal cuando se selecciona una específica.
        if (
            !empty($sucursalSeleccionada) &&
            !$sucursals->contains('id', (int) $sucursalSeleccionada)
        ) {
            abort(403, 'No tienes autorización para consultar esta sucursal.');
        }

        $cajas = $this->caja_service->listado($sucursalIds, $sucursalSeleccionada);

        $miApertura = $this->caja_service->miApertura($sucursalSeleccionada);

        return Inertia::render('Admin/OperacionCajas/Index', [
            'cajas' => $cajas,
            'sucursales' => $sucursals,
            'sucursalSeleccionada' => $sucursalSeleccionada
                ? (string) $sucursalSeleccionada
                : '',
            'miApertura' => $miApertura,
        ]);
    }

    public function abrir(Request $request)
    {
        $datos = $request->validate([
            'caja_id' => 'required|exists:cajas,id',
            'monto_apertura' => 'required|numeric|min:0',
            'observacion_apertura' => 'nullable|string|max:1000',
        ]);

        $caja = Caja::findOrFail($datos['caja_id']);

        // Gate::authorize(
        //     'operar-sucursal',
        //     $caja->sucursal_id
        // );

        DB::transaction(function () use ($datos, $request) {

            $caja = Caja::where('id', $datos['caja_id'])
                ->lockForUpdate()
                ->firstOrFail();

            if (!$caja->status) {
                throw ValidationException::withMessages([
                    'caja_id' => 'La caja se encuentra inactiva.',
                ]);
            }

            // Comprobar si ya existe una apertura.
            $existe = AperturaCaja::where('caja_id', $caja->id)
                ->where('status', 1)
                ->exists();

            if ($existe) {
                throw ValidationException::withMessages([
                    'caja_id' => 'Esta caja ya se encuentra abierta.',
                ]);
            }

            $ahora = now();

            AperturaCaja::create([
                'caja_id' => $caja->id,
                'sucursal_id' => $caja->sucursal_id,
                'user_id' => $request->user()->id,
                'fecha_apertura' => $ahora->toDateString(),
                'hora_apertura' => $ahora->format('H:i:s'),
                'monto_apertura' => $datos['monto_apertura'],
                'observacion_apertura' =>
                $datos['observacion_apertura'] ?? null,

                'status' => 1,
            ]);
        }, 3);

        return back()->with(
            'bien',
            'Caja abierta correctamente.'
        );
    }

    public function ultimoCierre(Caja $caja)
    {
        $ultimoCierre = AperturaCaja::where('caja_id', $caja->id)
            ->where('status', false)
            ->whereNotNull('fecha_cierre')
            ->latest('id')
            ->first();

        return response()->json([
            'existe_cierre' => $ultimoCierre !== null,

            'monto_sugerido' => $ultimoCierre
                ? $ultimoCierre->monto_real
                : 0,

            'ultimo_cierre' => $ultimoCierre ? [
                'fecha' => $ultimoCierre->fecha_cierre?->format('Y-m-d'),
                'hora' => $ultimoCierre->hora_cierre,
                'monto_apertura' => $ultimoCierre->monto_apertura,
                'monto_sistema' => $ultimoCierre->monto_sistema,
                'monto_real' => $ultimoCierre->monto_real,
                'diferencia' => $ultimoCierre->diferencia,
            ] : null,
        ]);
    }

    public function arqueo(AperturaCaja $apertura)
    {
        // Gate::authorize(
        //     'operar-sucursal',
        //     $apertura->sucursal_id
        // );

        if (!$apertura->status) {
            throw ValidationException::withMessages([
                'apertura' => 'Esta caja ya se encuentra cerrada.',
            ]);
        }

        $resumen = app(ArqueoCajaService::class)
            ->calcular($apertura);

        return response()->json([
            'apertura' => $apertura->load([
                'caja',
                'usuario',
            ]),

            'resumen' => $resumen,
        ]);
    }
    public function arqueoPdf(AperturaCaja $apertura)
    {
        $datos = $this->datosArqueo($apertura);

        $pdf = Pdf::loadView('reportes.arqueo_caja', $datos)
            ->setPaper('A4', 'portrait');

        return $pdf->stream(
            'arqueo_caja_' . $apertura->id . '.pdf'
        );
    }

    public function arqueoExcel(AperturaCaja $apertura)
    {
        $datos = $this->datosArqueo($apertura);

        $resumen = $datos['resumen'];
        $apertura = $datos['apertura'];

        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        $sheet->setTitle('Arqueo de caja');

        // Encabezado
        $sheet->mergeCells('A1:D1');
        $sheet->setCellValue('A1', 'ARQUEO DE CAJA');

        $sheet->mergeCells('A2:D2');
        $sheet->setCellValue(
            'A2',
            'Caja: ' . ($apertura->caja->nombre ?? 'Sin nombre')
        );

        $sheet->mergeCells('A3:D3');
        $sheet->setCellValue(
            'A3',
            'Responsable: ' . ($apertura->usuario->full_name ?? 'Sin usuario')
        );

        $sheet->setCellValue('A5', 'Monto de apertura');
        $sheet->setCellValue('B5', $resumen['monto_apertura']);

        // Detalle por método de pago
        $sheet->setCellValue('A7', 'MÉTODO DE PAGO');
        $sheet->setCellValue('B7', 'INGRESOS');
        $sheet->setCellValue('C7', 'EGRESOS');
        $sheet->setCellValue('D7', 'NETO');

        $fila = 8;

        foreach ($resumen['metodos'] as $metodo) {
            $sheet->setCellValue('A' . $fila, $metodo['metodo']);
            $sheet->setCellValue('B' . $fila, $metodo['ingresos']);
            $sheet->setCellValue('C' . $fila, $metodo['egresos']);
            $sheet->setCellValue(
                'D' . $fila,
                $metodo['ingresos'] - $metodo['egresos']
            );

            $fila++;
        }

        // Totales
        $fila += 1;

        $sheet->setCellValue('A' . $fila, 'TOTAL INGRESOS');
        $sheet->setCellValue('B' . $fila, $resumen['total_ingresos']);

        $fila++;

        $sheet->setCellValue('A' . $fila, 'TOTAL EGRESOS');
        $sheet->setCellValue('B' . $fila, $resumen['total_egresos']);

        $fila++;

        $sheet->setCellValue('A' . $fila, 'INGRESOS EN EFECTIVO');
        $sheet->setCellValue('B' . $fila, $resumen['ingresos_efectivo']);

        $fila++;

        $sheet->setCellValue('A' . $fila, 'EGRESOS EN EFECTIVO');
        $sheet->setCellValue('B' . $fila, $resumen['egresos_efectivo']);

        $fila += 2;

        $sheet->setCellValue('A' . $fila, 'EFECTIVO ESPERADO EN CAJA');
        $sheet->setCellValue('B' . $fila, $resumen['saldo_efectivo']);

        // Estilos
        $sheet->getStyle('A1:D1')->applyFromArray([
            'font' => [
                'bold' => true,
                'size' => 16,
                'color' => ['rgb' => 'FFFFFF'],
            ],
            'fill' => [
                'fillType' => Fill::FILL_SOLID,
                'startColor' => ['rgb' => '198754'],
            ],
            'alignment' => [
                'horizontal' => Alignment::HORIZONTAL_CENTER,
            ],
        ]);

        $sheet->getStyle('A7:D7')->applyFromArray([
            'font' => ['bold' => true, 'color' => ['rgb' => 'FFFFFF']],
            'fill' => [
                'fillType' => Fill::FILL_SOLID,
                'startColor' => ['rgb' => '343A40'],
            ],
            'alignment' => [
                'horizontal' => Alignment::HORIZONTAL_CENTER,
            ],
        ]);

        $sheet->getStyle('A7:D' . ($fila - 2))->applyFromArray([
            'borders' => [
                'allBorders' => [
                    'borderStyle' => Border::BORDER_THIN,
                    'color' => ['rgb' => 'CCCCCC'],
                ],
            ],
        ]);

        $sheet->getStyle('B5:B' . $fila)
            ->getNumberFormat()
            ->setFormatCode('"Bs. "#,##0.00');

        $sheet->getStyle('A' . $fila . ':B' . $fila)->applyFromArray([
            'font' => ['bold' => true, 'size' => 12],
            'fill' => [
                'fillType' => Fill::FILL_SOLID,
                'startColor' => ['rgb' => 'D1E7DD'],
            ],
        ]);

        foreach (range('A', 'D') as $columna) {
            $sheet->getColumnDimension($columna)->setAutoSize(true);
        }

        $writer = new Xlsx($spreadsheet);

        return response()->streamDownload(
            function () use ($writer) {
                $writer->save('php://output');
            },
            'arqueo_caja_' . $apertura->id . '.xlsx',
            [
                'Content-Type' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ]
        );
    }

    private function datosArqueo(AperturaCaja $apertura): array
    {
        if (!$apertura->status) {
            throw ValidationException::withMessages([
                'apertura' => 'Esta caja ya se encuentra cerrada.',
            ]);
        }

        $apertura->load([
            'caja',
            'usuario',
        ]);

        $resumen = app(ArqueoCajaService::class)
            ->calcular($apertura);

        return compact('apertura', 'resumen');
    }

    public function cerrar(
        Request $request,
        AperturaCaja $apertura,
        ArqueoCajaService $arqueoService
    ) {
        $datos = $request->validate([
            'monto_real' => 'required|numeric|min:0',
            'observacion_cierre' => 'nullable|string|max:1000',
        ]);

        // Gate::authorize(
        //     'operar-sucursal',
        //     $apertura->sucursal_id
        // );

        DB::transaction(function () use (
            $apertura,
            $datos,
            $request,
            $arqueoService
        ) {

            // Bloquear la caja.
            Caja::where('id', $apertura->caja_id)
                ->lockForUpdate()
                ->firstOrFail();

            // Bloquear la apertura.
            $apertura = AperturaCaja::where('id', $apertura->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (!$apertura->status) {
                throw ValidationException::withMessages([
                    'apertura' => 'Esta caja ya fue cerrada.',
                ]);
            }

            // Calcular nuevamente los datos en el servidor.
            $resumen = $arqueoService->calcular($apertura);

            $montoSistema = $resumen['saldo_efectivo'];

            $montoReal = round((float) $datos['monto_real'], 2);

            $diferencia = round(
                $montoReal - $montoSistema,
                2
            );

            $ahora = now();

            $apertura->update([
                'user_cierre_id' => $request->user()->id,
                'fecha_cierre' => $ahora->toDateString(),
                'hora_cierre' => $ahora->format('H:i:s'),
                'total_ingresos' => $resumen['total_ingresos'],
                'total_egresos' => $resumen['total_egresos'],
                'monto_sistema' => $montoSistema,
                'monto_real' => $montoReal,
                'diferencia' => $diferencia,
                'observacion_cierre' =>
                $datos['observacion_cierre'] ?? null,
                'status' => 0,
            ]);
        }, 3);

        return back()->with(
            'bien',
            'Caja cerrada correctamente.'
        );
    }

    public function reporte(Request $request, AperturaCaja $apertura)
    {
        $request->validate([
            'formato' => 'required|in:pdf,excel',
        ]);

        // Solo permitir reportes de cajas cerradas
        abort_if($apertura->status, 403, 'La caja todavía está abierta.');

        $apertura->load([
            'caja',
            'sucursal',
            'usuario',
            'usuarioCierre',
            'movimientos' => function ($query) {
                $query->where('status', 1)
                    ->with([
                        'user',
                        'movimiento_metodos.metodo_pago',
                    ])
                    ->orderBy('fecha')
                    ->orderBy('hora');
            },
        ]);

        $movimientos = $apertura->movimientos;

        // Resumen de métodos de pago
        $metodos = [];

        foreach ($movimientos as $movimiento) {
            foreach ($movimiento->movimiento_metodos as $detalle) {
                $nombre = $detalle->metodo_pago?->nombre ?? 'Sin método';

                if (!isset($metodos[$nombre])) {
                    $metodos[$nombre] = [
                        'nombre' => $nombre,
                        'ingresos' => 0,
                        'egresos' => 0,
                        'afecta_efectivo' => $detalle->afecta_efectivo,
                    ];
                }

                if ($movimiento->tipo_movimiento === 'INGRESO') {
                    $metodos[$nombre]['ingresos'] += (float) $detalle->monto;
                } else {
                    $metodos[$nombre]['egresos'] += (float) $detalle->monto;
                }
            }
        }

        $metodos = collect($metodos)->values();

        $datos = [
            'apertura' => $apertura,
            'movimientos' => $movimientos,
            'metodos' => $metodos,
        ];

        if ($request->formato === 'pdf') {
            return $this->generarReportePdf($datos);
        }

        return $this->generarReporteExcel($datos);
    }

    private function generarReportePdf($datos)
    {
        $apertura = $datos['apertura'];
        $movimientos = $datos['movimientos'];
        $metodos = $datos['metodos'];

        $pdf = new ReporteServiceTcpdf();

        $pdf->SetTitle('Acta de Cierre de Caja');
        $pdf->setPrintHeader(false);
        $pdf->setPrintFooter(false);
        $pdf->SetMargins(10, 10, 10);
        $pdf->AddPage();

        $pdf->SetFont('helvetica', 'B', 14);
        $pdf->Cell(0, 8, 'ACTA DE APERTURA Y CIERRE DE CAJA', 0, 1, 'C');

        $pdf->SetFont('helvetica', '', 9);
        $pdf->Cell(0, 6, 'Sucursal: ' . $apertura->sucursal?->nombre, 0, 1);
        $pdf->Cell(0, 6, 'Caja: ' . $apertura->caja?->nombre, 0, 1);
        $pdf->Cell(0, 6, 'Fecha de emisión: ' . now()->format('d/m/Y H:i'), 0, 1);

        // Datos de apertura
        $pdf->Ln(3);
        $pdf->SetFont('helvetica', 'B', 11);
        $pdf->Cell(0, 7, '1. DATOS DE APERTURA', 0, 1);

        $pdf->SetFont('helvetica', '', 9);

        $pdf->Cell(95, 6, 'Responsable: ' . $apertura->usuario?->full_name, 0);
        $pdf->Cell(95, 6, 'Monto inicial: Bs. ' . number_format($apertura->monto_apertura, 2), 0, 1);

        $pdf->Cell(95, 6, 'Fecha: ' . $apertura->fecha_apertura?->format('d/m/Y'), 0);
        $pdf->Cell(95, 6, 'Hora: ' . $apertura->hora_apertura, 0, 1);

        $pdf->MultiCell(0, 6, 'Observación: ' . ($apertura->observacion_apertura ?: 'Sin observaciones'), 0, 'L');

        // Datos de cierre
        $pdf->Ln(3);
        $pdf->SetFont('helvetica', 'B', 11);
        $pdf->Cell(0, 7, '2. RESUMEN DEL CIERRE', 0, 1);

        $pdf->SetFont('helvetica', '', 9);

        $resumen = [
            ['Total ingresos', $apertura->total_ingresos],
            ['Total egresos', $apertura->total_egresos],
            ['Efectivo esperado', $apertura->monto_sistema],
            ['Efectivo contado', $apertura->monto_real],
            ['Diferencia', $apertura->diferencia],
        ];

        foreach ($resumen as $item) {
            $pdf->Cell(120, 6, $item[0], 1);
            $pdf->Cell(60, 6, 'Bs. ' . number_format((float) $item[1], 2), 1, 1, 'R');
        }

        $pdf->Cell(95, 7, 'Responsable del cierre: ' . $apertura->usuarioCierre?->full_name, 0);
        $pdf->Cell(95, 7, 'Hora: ' . $apertura->hora_cierre, 0, 1);

        $pdf->MultiCell(0, 6, 'Observación: ' . ($apertura->observacion_cierre ?: 'Sin observaciones'), 0, 'L');

        // Métodos de pago
        $pdf->Ln(3);
        $pdf->SetFont('helvetica', 'B', 11);
        $pdf->Cell(0, 7, '3. RESUMEN POR MÉTODO DE PAGO', 0, 1);

        $pdf->SetFont('helvetica', 'B', 8);
        $pdf->Cell(70, 7, 'MÉTODO', 1);
        $pdf->Cell(35, 7, 'INGRESOS', 1, 0, 'R');
        $pdf->Cell(35, 7, 'EGRESOS', 1, 0, 'R');
        $pdf->Cell(40, 7, 'AFECTA EFECTIVO', 1, 1, 'C');

        $pdf->SetFont('helvetica', '', 8);

        foreach ($metodos as $metodo) {
            $pdf->Cell(70, 7, $metodo['nombre'], 1);
            $pdf->Cell(35, 7, number_format($metodo['ingresos'], 2), 1, 0, 'R');
            $pdf->Cell(35, 7, number_format($metodo['egresos'], 2), 1, 0, 'R');
            $pdf->Cell(40, 7, $metodo['afecta_efectivo'] ? 'SÍ' : 'NO', 1, 1, 'C');
        }

        // Detalle de movimientos
        $pdf->Ln(3);
        $pdf->SetFont('helvetica', 'B', 11);
        $pdf->Cell(0, 7, '4. DETALLE DE MOVIMIENTOS', 0, 1);

        $pdf->SetFont('helvetica', 'B', 7);

        $pdf->Cell(20, 7, 'FECHA', 1);
        $pdf->Cell(15, 7, 'HORA', 1);
        $pdf->Cell(25, 7, 'TIPO', 1);
        $pdf->Cell(65, 7, 'DESCRIPCIÓN', 1);
        $pdf->Cell(35, 7, 'USUARIO', 1);
        $pdf->Cell(25, 7, 'IMPORTE', 1, 1, 'R');

        $pdf->SetFont('helvetica', '', 7);

        foreach ($movimientos as $movimiento) {
            $pdf->Cell(20, 7, $movimiento->fecha, 1);
            $pdf->Cell(15, 7, $movimiento->hora, 1);
            $pdf->Cell(25, 7, $movimiento->tipo_movimiento, 1);
            $pdf->Cell(65, 7, $movimiento->descripcion, 1);
            $pdf->Cell(35, 7, $movimiento->user?->full_name ?? '', 1);
            $pdf->Cell(25, 7, number_format((float) $movimiento->monto_total, 2), 1, 1, 'R');
        }

        $pdf->Ln(15);

        $pdf->Cell(85, 6, '____________________________', 0, 0, 'C');
        $pdf->Cell(85, 6, '____________________________', 0, 1, 'C');

        $pdf->Cell(85, 6, 'Responsable de apertura', 0, 0, 'C');
        $pdf->Cell(85, 6, 'Responsable de cierre', 0, 1, 'C');

        return response($pdf->Output('cierre_caja.pdf', 'S'), 200, [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'inline; filename="cierre_caja.pdf"',
        ]);
    }

    private function generarReporteExcel($datos)
    {
        $apertura = $datos['apertura'];
        $movimientos = $datos['movimientos'];
        $metodos = $datos['metodos'];

        $spreadsheet = new Spreadsheet();

        // HOJA 1: RESUMEN
        $sheet = $spreadsheet->getActiveSheet();
        $sheet->setTitle('Resumen');

        $sheet->setCellValue('A1', 'ACTA DE APERTURA Y CIERRE DE CAJA');
        $sheet->mergeCells('A1:B1');

        $sheet->setCellValue('A3', 'Sucursal');
        $sheet->setCellValue('B3', $apertura->sucursal?->nombre);

        $sheet->setCellValue('A4', 'Caja');
        $sheet->setCellValue('B4', $apertura->caja?->nombre);

        $sheet->setCellValue('A5', 'Usuario apertura');
        $sheet->setCellValue('B5', $apertura->usuario?->full_name);

        $sheet->setCellValue('A6', 'Fecha apertura');
        $sheet->setCellValue('B6', $apertura->fecha_apertura?->format('d/m/Y'));

        $sheet->setCellValue('A7', 'Hora apertura');
        $sheet->setCellValue('B7', $apertura->hora_apertura);

        $sheet->setCellValue('A8', 'Monto inicial');
        $sheet->setCellValue('B8', (float) $apertura->monto_apertura);

        $sheet->setCellValue('A10', 'Usuario cierre');
        $sheet->setCellValue('B10', $apertura->usuarioCierre?->name);

        $sheet->setCellValue('A11', 'Fecha cierre');
        $sheet->setCellValue('B11', $apertura->fecha_cierre?->format('d/m/Y'));

        $sheet->setCellValue('A12', 'Hora cierre');
        $sheet->setCellValue('B12', $apertura->hora_cierre);

        $sheet->setCellValue('A14', 'CONCEPTO');
        $sheet->setCellValue('B14', 'IMPORTE');

        $resumen = [
            ['Total ingresos', $apertura->total_ingresos],
            ['Total egresos', $apertura->total_egresos],
            ['Efectivo esperado', $apertura->monto_sistema],
            ['Efectivo contado', $apertura->monto_real],
            ['Diferencia', $apertura->diferencia],
        ];

        $fila = 15;

        foreach ($resumen as $item) {
            $sheet->setCellValue('A' . $fila, $item[0]);
            $sheet->setCellValue('B' . $fila, (float) $item[1]);
            $fila++;
        }

        $sheet->setCellValue('A21', 'Observación apertura');
        $sheet->setCellValue('B21', $apertura->observacion_apertura);

        $sheet->setCellValue('A22', 'Observación cierre');
        $sheet->setCellValue('B22', $apertura->observacion_cierre);

        $sheet->getStyle('A1:B1')->getFont()->setBold(true)->setSize(14);
        $sheet->getStyle('A14:B14')->getFont()->setBold(true);
        $sheet->getStyle('B15:B19')->getNumberFormat()->setFormatCode('#,##0.00');

        foreach (['A' => 25, 'B' => 35] as $columna => $ancho) {
            $sheet->getColumnDimension($columna)->setWidth($ancho);
        }

        // HOJA 2: MÉTODOS DE PAGO
        $sheetMetodos = $spreadsheet->createSheet();
        $sheetMetodos->setTitle('Metodos de pago');

        $sheetMetodos->fromArray(
            ['Método', 'Ingresos', 'Egresos', 'Afecta efectivo'],
            null,
            'A1'
        );

        $fila = 2;

        foreach ($metodos as $metodo) {
            $sheetMetodos->fromArray([
                [
                    $metodo['nombre'],
                    $metodo['ingresos'],
                    $metodo['egresos'],
                    $metodo['afecta_efectivo'] ? 'SÍ' : 'NO',
                ],
            ], null, 'A' . $fila);

            $fila++;
        }

        $sheetMetodos->getStyle('A1:D1')->getFont()->setBold(true);
        $sheetMetodos->getStyle('B2:C' . max(2, $fila - 1))
            ->getNumberFormat()->setFormatCode('#,##0.00');

        foreach (['A' => 25, 'B' => 18, 'C' => 18, 'D' => 20] as $columna => $ancho) {
            $sheetMetodos->getColumnDimension($columna)->setWidth($ancho);
        }

        // HOJA 3: MOVIMIENTOS
        $sheetMovimientos = $spreadsheet->createSheet();
        $sheetMovimientos->setTitle('Movimientos');

        $sheetMovimientos->fromArray([
            [
                'Fecha',
                'Hora',
                'Tipo',
                'Módulo',
                'Descripción',
                'Usuario',
                'Importe',
            ],
        ], null, 'A1');

        $fila = 2;

        foreach ($movimientos as $movimiento) {
            $sheetMovimientos->fromArray([
                [
                    $movimiento->fecha,
                    $movimiento->hora,
                    $movimiento->tipo_movimiento,
                    $movimiento->modulo,
                    $movimiento->descripcion,
                    $movimiento->user?->full_name,
                    (float) $movimiento->monto_total,
                ],
            ], null, 'A' . $fila);

            $fila++;
        }

        $sheetMovimientos->getStyle('A1:G1')->getFont()->setBold(true);
        $sheetMovimientos->getStyle('G2:G' . max(2, $fila - 1))
            ->getNumberFormat()->setFormatCode('#,##0.00');

        foreach (
            [
                'A' => 15,
                'B' => 12,
                'C' => 15,
                'D' => 20,
                'E' => 40,
                'F' => 25,
                'G' => 18,
            ] as $columna => $ancho
        ) {
            $sheetMovimientos->getColumnDimension($columna)->setWidth($ancho);
        }

        $writer = new Xlsx($spreadsheet);

        return response()->streamDownload(
            function () use ($writer) {
                $writer->save('php://output');
            },
            'cierre_caja_' . $apertura->id . '.xlsx',
            [
                'Content-Type' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ]
        );
    }
}
