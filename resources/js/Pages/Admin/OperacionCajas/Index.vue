<script setup>
import { ref, computed } from "vue";
import { router } from "@inertiajs/vue3";

import TarjetaCaja from "./Components/TarjetaCaja.vue";
import ModalApertura from "./Components/ModalApertura.vue";
import ResumenSesion from "./Components/ResumenSesion.vue";
import ModalArqueo from "./Components/ModalArqueo.vue";
import ModalCierre from "./Components/ModalCierre.vue";
import { ElMessage } from "element-plus";
import { ElButton } from "element-plus";
import "element-plus/es/components/button/style/css";

const props = defineProps({
    cajas: {
        type: Array,
        default: () => [],
    },
    miApertura: {
        type: Object,
        default: null,
    },
});

const cajaSeleccionada = ref(null);
const aperturaSeleccionada = ref(null);

const visibleApertura = ref(false);
const visibleArqueo = ref(false);
const visibleCierre = ref(false);

const cajasDisponibles = computed(() => {
    return props.cajas.filter((caja) => !caja.apertura_activa).length;
});

const cajasOcupadas = computed(() => {
    return props.cajas.filter((caja) => !!caja.apertura_activa).length;
});

const seleccionarCaja = (caja) => {
    if (props.miApertura) {
        ElMessage.warning("Ya tienes una sesión de caja abierta.");
        return;
    }

    cajaSeleccionada.value = caja;
    visibleApertura.value = true;
};

const consultarArqueo = (apertura) => {
    aperturaSeleccionada.value = apertura;
    visibleArqueo.value = true;
};

const cerrarCaja = (apertura) => {
    aperturaSeleccionada.value = apertura;
    visibleCierre.value = true;
};

const actualizarDatos = () => {
    router.reload({
        only: ["cajas", "miApertura"],
        preserveScroll: true,
    });
};
</script>

<template>
    <div class="container-fluid">
        <!-- Encabezado -->
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h4 class="mb-1">
                    <i class="bi bi-cash-stack me-2 text-primary"></i>
                    Operación de cajas
                </h4>

                <small class="text-muted">
                    Administración de aperturas, arqueos y cierres
                </small>
            </div>

            <el-button :icon="'Refresh'" @click="actualizarDatos">
                Actualizar
            </el-button>
        </div>

        <!-- Indicadores -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="card shadow-sm border-0">
                    <div class="card-body d-flex justify-content-between">
                        <div>
                            <small class="text-muted"> Total de cajas </small>
                            <h3 class="mb-0">
                                {{ cajas.length }}
                            </h3>
                        </div>

                        <i class="bi bi-cash-register fs-1 text-primary"></i>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card shadow-sm border-0">
                    <div class="card-body d-flex justify-content-between">
                        <div>
                            <small class="text-muted"> Disponibles </small>
                            <h3 class="mb-0 text-success">
                                {{ cajasDisponibles }}
                            </h3>
                        </div>

                        <i class="bi bi-unlock fs-1 text-success"></i>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card shadow-sm border-0">
                    <div class="card-body d-flex justify-content-between">
                        <div>
                            <small class="text-muted"> Ocupadas </small>
                            <h3 class="mb-0 text-warning">
                                {{ cajasOcupadas }}
                            </h3>
                        </div>

                        <i class="bi bi-lock fs-1 text-warning"></i>
                    </div>
                </div>
            </div>
        </div>

        <!-- Mi sesión activa -->
        <ResumenSesion
            v-if="miApertura"
            :apertura="miApertura"
            @arqueo="consultarArqueo"
            @cerrar="cerrarCaja"
        />

        <!-- Cajas -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="mb-0">Cajas de la sucursal</h5>

            <small class="text-muted">
                {{ cajas.length }} cajas registradas
            </small>
        </div>

        <div v-if="cajas.length" class="row g-3">
            <div v-for="caja in cajas" :key="caja.id" class="col-xl-4 col-md-6">
                <TarjetaCaja
                    :caja="caja"
                    :mi-apertura="miApertura"
                    @abrir="seleccionarCaja"
                    @arqueo="consultarArqueo"
                    @cerrar="cerrarCaja"
                />
            </div>
        </div>

        <div v-else class="card">
            <div class="card-body text-center py-5">
                <i class="bi bi-cash-register fs-1 text-muted"></i>

                <h5 class="mt-3">No hay cajas registradas</h5>

                <p class="text-muted mb-0">
                    Primero debes registrar una caja para esta sucursal.
                </p>
            </div>
        </div>

        <!-- Modales -->
        <ModalApertura
            v-model:visible="visibleApertura"
            :caja="cajaSeleccionada"
            @success="actualizarDatos"
        />

        <ModalArqueo
            v-model:visible="visibleArqueo"
            :apertura="aperturaSeleccionada"
        />

        <ModalCierre
            v-model:visible="visibleCierre"
            :apertura="aperturaSeleccionada"
            @success="actualizarDatos"
        />
    </div>
</template>
