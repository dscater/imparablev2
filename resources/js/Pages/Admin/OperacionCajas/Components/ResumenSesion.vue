<script setup>
import { computed } from "vue";

const props = defineProps({
    apertura: {
        type: Object,
        required: true,
    },
});

const emit = defineEmits(["arqueo", "cerrar"]);
const fechaApertura = computed(() => {
    console.log(props.apertura.fecha_apertura);
    console.log(props.apertura.hora_apertura);
    const fecha = props.apertura?.fecha_apertura;
    const hora = props.apertura?.hora_apertura;

    if (!fecha) return "No disponible";

    const [year, month, day] = fecha.split("-");

    const horaFormato = hora ? hora.substring(0, 5) : "";

    return horaFormato
        ? `${day}/${month}/${year} ${horaFormato}`
        : `${day}/${month}/${year}`;
});

const montoApertura = computed(() => {
    return Number(props.apertura?.monto_apertura ?? 0).toLocaleString("es-BO", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2,
    });
});
</script>

<template>
    <div v-if="apertura" class="card border-primary mb-3">
        <div class="card-header bg-primary text-white">
            <div class="d-flex align-items-center">
                <i class="fa fa-money-bill-alt me-2"></i>
                <strong>Mi sesión de caja activa</strong>
            </div>
        </div>

        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-6">
                    <small class="text-muted d-block">Caja</small>
                    <strong>{{ apertura.caja?.nombre ?? "Sin nombre" }}</strong>
                </div>

                <div class="col-md-6">
                    <small class="text-muted d-block">Sucursal</small>
                    <strong>
                        <i class="fa fa-geo-alt-fill text-primary me-1"></i>
                        {{ apertura.caja?.sucursal?.nombre ?? "Sin sucursal" }}
                    </strong>
                </div>

                <div class="col-md-6">
                    <small class="text-muted d-block">Fecha de apertura</small>
                    <strong>
                        <i class="fa fa-calendar-event me-1"></i>
                        {{ fechaApertura }}
                    </strong>
                </div>

                <div class="col-md-6">
                    <small class="text-muted d-block">Monto inicial</small>
                    <strong class="text-success">
                        Bs {{ montoApertura }}
                    </strong>
                </div>
            </div>

            <hr />

            <div class="d-flex flex-wrap gap-2 justify-content-end">
                <button
                    type="button"
                    class="btn btn-outline-primary"
                    @click="emit('arqueo', apertura)"
                >
                    <i class="fa fa-calculator me-1"></i>
                    Consultar arqueo
                </button>

                <button
                    type="button"
                    class="btn btn-danger"
                    @click="emit('cerrar', apertura)"
                >
                    <i class="fa fa-lock me-1"></i>
                    Cerrar caja
                </button>
            </div>
        </div>
    </div>
</template>
