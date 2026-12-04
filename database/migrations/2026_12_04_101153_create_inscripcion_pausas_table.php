<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('inscripcion_pausas', function (Blueprint $table) {
            $table->id();
            $table->foreignId('inscripcion_id')
                ->constrained('inscripcions')
                ->cascadeOnDelete();

            // Solicitud de pausa
            $table->date('fecha_solicitud');
            $table->date('fecha_inicio');
            $table->date('fecha_fin_pausa');

            // Duración y vigencia
            $table->unsignedInteger('dias_pausa');
            $table->unsignedInteger('dias_restantes')->nullable();

            // Auditoría de la fecha de finalización de la inscripción
            $table->date('fecha_fin_anterior')->nullable();
            $table->date('fecha_fin_nueva')->nullable();

            $table->text('justificacion');

            // PROGRAMADA, ACTIVA, FINALIZADA, CANCELADA
            $table->string('estado', 20)->default('PROGRAMADA');

            // Usuario que solicitó la pausa
            $table->foreignId('user_id')
                ->constrained('users');

            // Usuario que aplicó la pausa (nullable para procesos automáticos)
            $table->foreignId('user_aplicacion_id')
                ->nullable()
                ->constrained('users');

            $table->dateTime('fecha_aplicacion')->nullable();
            $table->dateTime('fecha_reactivacion')->nullable();

            $table->timestamps();

            $table->index(['inscripcion_id', 'estado']);
            $table->index(['estado', 'fecha_inicio']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('inscripcion_pausas');
    }
};
