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
        Schema::create('asistencias', function (Blueprint $table) {
            $table->id();
            $table->foreignId('inscripcion_id')
                ->nullable()
                ->constrained('inscripcions')
                ->nullOnDelete();

            $table->foreignId('cliente_servicio_id')
                ->nullable()
                ->constrained('cliente_servicios')
                ->nullOnDelete();

            $table->foreignId('cliente_id')
                ->constrained('clientes');

            $table->foreignId('sucursal_id')
                ->constrained('sucursals');

            $table->date('fecha');
            $table->time('hora');

            $table->foreignId('user_id')
                ->nullable()
                ->constrained('users');

            $table->string('observacion')->nullable();

            $table->timestamps();

            // Una asistencia por inscripción y día
            $table->unique(
                ['inscripcion_id', 'fecha'],
                'asistencias_inscripcion_fecha_unique'
            );

            $table->index(['cliente_id', 'fecha']);
            $table->index(['sucursal_id', 'fecha']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('asistencias');
    }
};
