<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <style>
        body {
            font-family: DejaVu Sans, sans-serif;
            font-size: 11px;
            color: #333;
        }

        .titulo {
            text-align: center;
            font-size: 20px;
            font-weight: bold;
            margin-bottom: 20px;
        }

        .datos {
            margin-bottom: 20px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th,
        td {
            border: 1px solid #ccc;
            padding: 8px;
        }

        th {
            background: #343a40;
            color: white;
        }

        .text-right {
            text-align: right;
        }

        .total {
            background: #e8f5e9;
            font-weight: bold;
        }

        .resumen {
            margin-top: 25px;
        }

        .efectivo {
            background: #d1e7dd;
            font-weight: bold;
            font-size: 14px;
        }
    </style>
</head>

<body>

    <div class="titulo">
        ARQUEO DE CAJA
    </div>

    <div class="datos">
        <strong>Caja:</strong>
        {{ $apertura->caja->nombre ?? 'Sin nombre' }}
        <br>

        <strong>Responsable:</strong>
        {{ $apertura->usuario->full_name ?? 'Sin usuario' }}
        <br>

        <strong>Monto de apertura:</strong>
        Bs. {{ number_format($resumen['monto_apertura'], 2, ',', '.') }}
    </div>

    <table>
        <thead>
            <tr>
                <th>Método de pago</th>
                <th>Ingresos</th>
                <th>Egresos</th>
                <th>Neto</th>
            </tr>
        </thead>

        <tbody>
            @foreach ($resumen['metodos'] as $metodo)
                <tr>
                    <td>{{ $metodo['metodo'] }}</td>

                    <td class="text-right">
                        {{ number_format($metodo['ingresos'], 2, ',', '.') }}
                    </td>

                    <td class="text-right">
                        {{ number_format($metodo['egresos'], 2, ',', '.') }}
                    </td>

                    <td class="text-right">
                        {{ number_format($metodo['ingresos'] - $metodo['egresos'], 2, ',', '.') }}
                    </td>
                </tr>
            @endforeach
        </tbody>
    </table>

    <div class="resumen">
        <table>
            <tr>
                <td>Total ingresos</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['total_ingresos'], 2, ',', '.') }}
                </td>
            </tr>

            <tr>
                <td>Total egresos</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['total_egresos'], 2, ',', '.') }}
                </td>
            </tr>

            <tr>
                <td>Ingresos en efectivo</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['ingresos_efectivo'], 2, ',', '.') }}
                </td>
            </tr>

            <tr>
                <td>Egresos en efectivo</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['egresos_efectivo'], 2, ',', '.') }}
                </td>
            </tr>

            <tr class="total">
                <td>Monto de apertura</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['monto_apertura'], 2, ',', '.') }}
                </td>
            </tr>

            <tr class="efectivo">
                <td>EFECTIVO ESPERADO EN CAJA</td>
                <td class="text-right">
                    Bs. {{ number_format($resumen['saldo_efectivo'], 2, ',', '.') }}
                </td>
            </tr>
        </table>
    </div>

</body>

</html>
