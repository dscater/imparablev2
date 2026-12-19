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
        Schema::create('traspasos', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger("sucursal_origen_id");
            $table->unsignedBigInteger("sucursal_destino_id");
            $table->string("codigo")->unique()->nullable(); // CÓDIGO DE LOTE
            $table->double("cantidad", 8, 2);
            $table->string("descripcion", 900);
            $table->string("estado", 255)->default("PENDIENTE"); // PENDIENTE, ENVIADO, RECIBIDO, ANULADO
            $table->date("fecha")->nullable();
            $table->time("hora")->nullable();
            $table->date("fecha_recepcion")->nullable();
            $table->time("hora_recepcion")->nullable();
            $table->date("fecha_registro");
            $table->unsignedBigInteger("user_id");
            $table->unsignedBigInteger("user_verifico_id")->nullable();
            $table->timestamps();

            $table->foreign("sucursal_origen_id")->on("sucursals")->references("id");
            $table->foreign("sucursal_destino_id")->on("sucursals")->references("id");
            $table->foreign("user_id")->on("users")->references("id");
            $table->foreign("user_verifico_id")->on("users")->references("id");
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('traspasos');
    }
};
