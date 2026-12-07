<script setup>
import { ElIcon } from "element-plus";
import "element-plus/es/components/icon/style/css";
import { ElAlert } from "element-plus";
import "element-plus/es/components/alert/style/css";
import { ElButton } from "element-plus";
import "element-plus/es/components/button/style/css";
import { ElDialog } from "element-plus";
import "element-plus/es/components/dialog/style/css";
import { ElMessage } from "element-plus";
import { Loading } from "@element-plus/icons-vue";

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

const esMiCaja = (caja) => {
    return caja.apertura_activa?.id === null
        ? false
        : caja.apertura_activa?.user_id === caja.apertura_activa?.usuario?.id;
};
</script>

<template>
    <div class="card h-100 shadow-sm">
        <div class="card-body">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div>
                    <div class="d-flex align-items-center gap-2">
                        <i class="bi bi-cash-register fs-4 text-primary"></i>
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

            <template v-if="caja.apertura_activa">
                <div class="border rounded p-3 bg-light">
                    <div class="small text-muted mb-1">Responsable</div>

                    <div class="fw-semibold">
                        {{ caja.apertura_activa.usuario?.name ?? "Usuario" }}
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
                        <i class="bi bi-calculator me-1"></i>
                        Consultar arqueo
                    </el-button>

                    <el-button
                        type="danger"
                        plain
                        class="w-100 ms-0"
                        @click="emit('cerrar', miApertura)"
                    >
                        <i class="bi bi-lock me-1"></i>
                        Cerrar caja
                    </el-button>
                </div>

                <div v-else class="mt-3">
                    <el-button disabled class="w-100"> Caja en uso </el-button>
                </div>
            </template>

            <template v-else>
                <div class="text-muted small mb-3">
                    Esta caja se encuentra disponible para iniciar una sesión.
                </div>

                <el-button
                    type="success"
                    class="w-100"
                    @click="emit('abrir', caja)"
                >
                    <i class="bi bi-unlock me-1"></i>
                    Abrir caja
                </el-button>
            </template>
        </div>
    </div>
</template>
