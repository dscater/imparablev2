<?php

namespace App\Mail;

use App\Models\Inscripcion;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Attachment;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class InscripcionQrMail extends Mailable
{
    use Queueable, SerializesModels;

    /**
     * Create a new message instance.
     */
    public function __construct(
        public Inscripcion $inscripcion,
        // public string $qrSvg
        public string $tarjetaPng
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Tu código QR de acceso al gimnasio'
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        return new Content(
            view: 'mails.inscripcion-qr'
        );
    }

    /**
     * Get the attachments for the message.
     *
     * @return array<int, Attachment>
     */
    public function attachments(): array
    {
        return [
            Attachment::fromData(
                fn() => $this->tarjetaPng,
                'identificacion-gimnasio.png'
            )->withMime('image/png')
        ];
        // return [
        //     Attachment::fromData(
        //         fn() => $this->qrSvg,
        //         'codigo-qr-inscripcion-' . $this->inscripcion->id . '.svg'
        //     )->withMime('image/svg+xml')
        // ];
    }
}
