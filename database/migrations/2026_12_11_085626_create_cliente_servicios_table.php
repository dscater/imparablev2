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
        Schema::create('cliente_servicios', function (Blueprint $table) {
            $table->id();
            $table->foreignId('sucursal_id')
                ->constrained('sucursals')
                ->restrictOnDelete();

            $table->foreignId('user_cliente_id')
                ->constrained('users')
                ->restrictOnDelete();

            $table->foreignId('cliente_id')
                ->constrained('clientes')
                ->restrictOnDelete();

            $table->foreignId('producto_id')
                ->constrained('productos')
                ->restrictOnDelete();

            $table->foreignId('venta_detalle_id')
                ->constrained('venta_detalles')
                ->restrictOnDelete();

            $table->date('fecha_inicio');

            $table->date('fecha_fin')->nullable();

            // 0: Tiene fecha de finalización
            // 1: Servicio indefinido
            $table->boolean('indefinido')->default(false);

            // Para futuros servicios por sesiones
            $table->unsignedInteger('sesiones_totales')->nullable();
            $table->unsignedInteger('sesiones_utilizadas')->default(0);

            $table->integer("estado")->default(1); //0: //0: FINALIZADO, 1:ACTIVO, 2: PAUSADO, 3:PENDIENTE

            $table->text('observacion')->nullable();

            $table->dateTime('fecha_registro')->nullable();

            $table->foreignId('user_id')
                ->constrained('users')
                ->restrictOnDelete();

            $table->integer("status")->default(1); //0: ELIMINADO, 1:ACTIVO
            $table->timestamps();

            $table->index(['cliente_id', 'estado']);
            $table->index(['producto_id', 'estado']);
            $table->index(['fecha_fin']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('cliente_servicios');
    }
};
