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
        Schema::create('apertura_cajas', function (Blueprint $table) {
            $table->id();

            $table->unsignedBigInteger('caja_id');
            $table->unsignedBigInteger('sucursal_id');

            // Usuario responsable de apertura
            $table->unsignedBigInteger('user_id');

            // Usuario responsable del cierre
            $table->unsignedBigInteger('user_cierre_id')->nullable();

            // Apertura
            $table->date('fecha_apertura');
            $table->time('hora_apertura');

            $table->decimal('monto_apertura', 24, 2)->default(0);

            // Cierre
            $table->date('fecha_cierre')->nullable();
            $table->time('hora_cierre')->nullable();

            $table->decimal('total_ingresos', 24, 2)->nullable();
            $table->decimal('total_egresos', 24, 2)->nullable();

            $table->decimal('monto_sistema', 24, 2)->nullable();
            $table->decimal('monto_real', 24, 2)->nullable();
            $table->decimal('diferencia', 24, 2)->nullable();

            $table->text('observacion_apertura')->nullable();
            $table->text('observacion_cierre')->nullable();

            // 1 = Abierta, 0 = Cerrada
            $table->boolean('status')->default(true);

            $table->timestamps();

            $table->foreign('caja_id')
                ->references('id')
                ->on('cajas');

            $table->foreign('sucursal_id')
                ->references('id')
                ->on('sucursals');

            $table->foreign('user_id')
                ->references('id')
                ->on('users');

            $table->foreign('user_cierre_id')
                ->references('id')
                ->on('users');

            $table->index(['sucursal_id', 'status']);
            $table->index(['user_id', 'status']);

            // Impedir dos aperturas simultáneas para una misma caja.
            $table->unsignedBigInteger('caja_abierta_id')
                ->nullable()
                ->storedAs(
                    'CASE WHEN status = 1 THEN caja_id ELSE NULL END'
                );

            $table->unique(
                'caja_abierta_id',
                'aperturas_caja_unica_activa'
            );
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('apertura_cajas');
    }
};
