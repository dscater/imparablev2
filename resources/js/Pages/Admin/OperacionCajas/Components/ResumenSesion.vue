<script setup>
defineProps({
    apertura: {
        type: Object,
        required: true,
    },
});

const emit = defineEmits(["arqueo", "cerrar"]);
</script>

<template>
    <div class="card border-primary mb-4">
        <div class="card-header bg-primary text-white">
            <div class="d-flex justify-content-between align-items-center">
                <span class="fw-semibold">
                    <i class="bi bi-unlock me-2"></i>
                    Mi sesión de caja
                </span>

                <span class="badge text-bg-light text-primary"> ABIERTA </span>
            </div>
        </div>

        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <small class="text-muted d-block"> Caja </small>
                    <strong>{{ apertura.caja?.nombre }}</strong>
                </div>

                <div class="col-md-3">
                    <small class="text-muted d-block">
                        Fecha de apertura
                    </small>
                    <strong>
                        {{ apertura.fecha_apertura }}
                    </strong>
                </div>

                <div class="col-md-3">
                    <small class="text-muted d-block"> Hora de apertura </small>
                    <strong>
                        {{ apertura.hora_apertura }}
                    </strong>
                </div>

                <div class="col-md-3">
                    <small class="text-muted d-block"> Monto inicial </small>
                    <strong>
                        Bs. {{ Number(apertura.monto_apertura).toFixed(2) }}
                    </strong>
                </div>
            </div>

            <hr />

            <div class="d-flex justify-content-end gap-2 flex-wrap">
                <el-button type="primary" @click="emit('arqueo', apertura)">
                    <i class="bi bi-calculator me-1"></i>
                    Consultar arqueo
                </el-button>

                <el-button type="danger" @click="emit('cerrar', apertura)">
                    <i class="bi bi-lock me-1"></i>
                    Cerrar caja
                </el-button>
            </div>
        </div>
    </div>
</template>
