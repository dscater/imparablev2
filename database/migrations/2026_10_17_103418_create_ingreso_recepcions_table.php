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
        Schema::create('ingreso_recepcions', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger("ingreso_producto_id");
            $table->unsignedBigInteger("ingreso_detalle_id");
            $table->unsignedBigInteger("sucursal_id");
            $table->unsignedBigInteger("producto_id");
            $table->double("cantidad", 8, 2);
            $table->double("cantidad_fisica", 8, 2)->nullable(); // Cantidad que ingresa al stock
            $table->double("cantidad_salida", 8, 2)->nullable()->default(0); // Cantidad salida del lote
            $table->double("disponible", 8, 2)->nullable(); // Cantidad disponible del lote
            $table->date("fecha_vencimiento")->nullable();
            $table->decimal("costo", 24, 2);
            $table->decimal("subtotal", 24, 2);
            $table->string("tipo_origen", 255)->default("INGRESO"); // INGRESO, TRASPASO
            $table->unsignedBigInteger("traspaso_detalle_id")->nullable();
            $table->string("tipo"); // RECEPCION, FALTANTE
            $table->date("fecha")->nullable();
            $table->time("hora")->nullable();
            $table->unsignedBigInteger("user_id");
            $table->timestamps();

            $table->foreign("ingreso_producto_id")->on("ingreso_productos")->references("id");
            $table->foreign("ingreso_detalle_id")->on("ingreso_detalles")->references("id");
            $table->foreign("sucursal_id")->on("sucursals")->references("id");
            $table->foreign("producto_id")->on("productos")->references("id");
            $table->foreign("traspaso_detalle_id")->on("traspaso_detalles")->references("id");
            $table->foreign("user_id")->on("users")->references("id");
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('ingreso_recepcions');
    }
};
