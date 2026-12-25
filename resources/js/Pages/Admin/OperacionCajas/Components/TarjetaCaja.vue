<script setup>
defineProps({
    caja: {
        type: Object,
        required: true,
    },
    miApertura: {
        type: Object,
        default: null,
    },
});

const emit = defineEmits(["abrir", "arqueo", "cerrar"]);
</script>

<template>
    <div class="card h-100 shadow-sm">
        <div class="card-body">
            <!-- Nombre y estado -->
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div>
                    <div class="d-flex align-items-center gap-2">
                        <i class="fa fa-cash-register fs-4 text-primary"></i>
                        <h5 class="mb-0">{{ caja.nombre }}</h5>
                    </div>

                    <small class="text-muted">
                        {{ caja.descripcion || "Caja de atención" }}
                    </small>
                </div>

                <span
                    v-if="!caja.apertura_activa"
                    class="badge text-bg-success"
                >
                    Disponible
                </span>

                <span v-else class="badge text-bg-warning"> Ocupada </span>
            </div>

            <!-- Sucursal -->
            <div class="rounded bg-light p-2 mb-3">
                <div class="d-flex align-items-center gap-2">
                    <i class="fa fa-geo-alt-fill text-primary"></i>

                    <div>
                        <small class="text-muted d-block"> Sucursal </small>

                        <strong>
                            {{ caja.sucursal?.nombre ?? "Sin sucursal" }}
                        </strong>
                    </div>
                </div>
            </div>

            <!-- Caja ocupada -->
            <template v-if="caja.apertura_activa">
                <div class="border rounded p-3">
                    <div class="small text-muted mb-1">Responsable</div>

                    <div class="fw-semibold">
                        {{
                            caja.apertura_activa.usuario?.full_name ?? "Usuario"
                        }}
                    </div>

                    <div class="small text-muted mt-2">
                        Apertura:
                        {{ caja.apertura_activa.fecha_apertura }}
                        {{ caja.apertura_activa.hora_apertura }}
                    </div>
                </div>

                <div
                    v-if="miApertura?.id === caja.apertura_activa.id"
                    class="mt-3"
                >
                    <el-button
                        type="primary"
                        class="w-100 mb-2"
                        @click="emit('arqueo', miApertura)"
                    >
                        <i class="fa fa-calculator me-1"></i>
                        Consultar arqueo
                    </el-button>

                    <el-button
                        type="danger"
                        plain
                        class="w-100 ms-0"
                        @click="emit('cerrar', miApertura)"
                    >
                        <i class="fa fa-lock me-1"></i>
                        Cerrar caja
                    </el-button>
                </div>

                <div v-else class="mt-3">
                    <el-button disabled class="w-100"> Caja en uso </el-button>
                </div>
            </template>

            <!-- Caja disponible -->
            <template v-else>
                <div class="text-muted small mb-3">
                    Esta caja se encuentra disponible para iniciar una sesión.
                </div>

                <el-button
                    type="success"
                    class="w-100"
                    :disabled="!!miApertura"
                    @click="emit('abrir', caja)"
                >
                    <i class="fa fa-unlock me-1"></i>
                    Abrir caja
                </el-button>
            </template>
        </div>
    </div>
</template>
