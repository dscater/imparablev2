<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <title>Código QR de acceso</title>
</head>

<body style="font-family: Arial, sans-serif; color: #333;">

    <div style="max-width: 600px; margin: auto; padding: 25px;">

        <h2 style="color: #198754;">
            ¡Bienvenido a nuestro gimnasio!
        </h2>

        <p>
            Hola
            <strong>
                {{ $inscripcion->cliente->full_name }}
            </strong>,
        </p>

        <p>
            Tu inscripción ha sido registrada correctamente.
            Adjuntamos tu código QR personal para identificar
            tu inscripción en el gimnasio.
        </p>

        <div style="background: #f8f9fa; padding: 20px;
                    border-radius: 8px; margin: 20px 0;">

            <h3>Información de tu inscripción</h3>

            <p>
                <strong>Plan:</strong>
                {{ $inscripcion->producto->nombre }}
            </p>

            <div
                style="
    text-align: center;
    padding: 20px;
    border: 1px solid #ddd;
    border-radius: 10px;
    margin-top: 20px;
">

                <h3>Tu código de acceso</h3>

                <p style="font-size: 13px; color: #666;">
                    Presenta tu código QR al ingresar.
                </p>

                <h2 style="
        font-size: 26px;
        letter-spacing: 2px;
        color: #198754;
    ">
                    {{ $inscripcion->user_cliente->codigo }}
                </h2>

                <p style="font-size: 12px; color: #777;">
                    CÓDIGO DE CLIENTE PARA REGISTRO MANUAL
                </p>

            </div>

            <p>
                <strong>Fecha de inicio:</strong>
                {{ $inscripcion->fecha_inicio }}
            </p>

            <p>
                <strong>Fecha de finalización:</strong>
                {{ $inscripcion->fecha_fin ?? 'Indefinida' }}
            </p>

        </div>

        <p>
            <strong>Importante:</strong>
            Conserva el archivo QR adjunto y preséntalo
            cuando sea necesario identificar tu inscripción.
        </p>

        <p>
            Saludos cordiales.
        </p>

    </div>

</body>

</html>
