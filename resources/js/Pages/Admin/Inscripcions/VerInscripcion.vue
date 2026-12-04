<script setup>
import { computed, ref } from "vue";
import MiModal from "@/Components/MiModal.vue";

const props = defineProps({
    muestra_formulario: {
        type: Boolean,
        default: false,
    },
    item: {
        type: Object,
        required: true,
    },
});

const emit = defineEmits(["cerrar-formulario"]);

const muestra_form = ref(props.muestra_formulario);

const cerrarFormulario = () => {
    muestra_form.value = false;
    emit("cerrar-formulario");
};

const estadoTexto = computed(() => {
    const estados = {
        0: "INACTIVO",
        1: "ACTIVO",
        2: "PAUSADO",
    };

    return estados[props.item.estado] ?? "DESCONOCIDO";
});

const estadoClase = computed(() => {
    const clases = {
        0: "bg-secondary",
        1: "bg-success",
        2: "bg-warning text-dark",
    };

    return clases[props.item.estado] ?? "bg-secondary";
});
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-lg'"
        :header-class="'bg-principal'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-white">
                <i class="fas fa-id-card me-2"></i>
                Detalle de inscripción
            </h4>

            <button
                type="button"
                class="btn-close btn-close-white"
                @click.prevent="cerrarFormulario"
            ></button>
        </template>

        <template #body>
            <div class="row g-3">
                <div class="col-12">
                    <div class="d-flex align-items-center gap-3">
                        <img
                            :src="item.cliente?.url_foto"
                            class="rounded-circle"
                            width="65"
                            height="65"
                            style="object-fit: cover"
                        />

                        <div>
                            <h5 class="mb-1">
                                {{ item.cliente?.full_name }}
                            </h5>

                            <small class="text-muted">
                                CI: {{ item.cliente?.full_ci }}
                            </small>

                            <div>
                                <span class="badge" :class="estadoClase">
                                    {{ estadoTexto }}
                                </span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12">
                    <hr />
                    <h6 class="text-primary">
                        <i class="fas fa-dumbbell me-1"></i>
                        Información del plan
                    </h6>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Producto / Plan</small>
                    <div class="fw-bold">
                        {{ item.producto?.nombre }}
                    </div>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Sucursal</small>
                    <div class="fw-bold">
                        {{ item.sucursal?.nombre }}
                    </div>
                </div>

                <div class="col-md-4">
                    <small class="text-muted">Fecha de inicio</small>
                    <div class="fw-bold">
                        {{ item.fecha_inicio }}
                    </div>
                </div>

                <div class="col-md-4">
                    <small class="text-muted">Fecha de finalización</small>
                    <div class="fw-bold">
                        {{
                            item.producto?.indefinido == 1
                                ? "Indefinida"
                                : item.fecha_fin
                        }}
                    </div>
                </div>

                <div class="col-md-4">
                    <small class="text-muted">Días restantes</small>
                    <div class="fw-bold">
                        {{
                            item.producto?.indefinido == 1
                                ? "No aplica"
                                : `${item.dias_restantes_calculados ?? 0} días`
                        }}
                    </div>
                </div>

                <div class="col-12" v-if="item.estado == 2">
                    <hr />
                    <h6 class="text-warning">
                        <i class="fas fa-pause-circle me-1"></i>
                        Información de pausa
                    </h6>

                    <div class="row g-3">
                        <div class="col-md-4">
                            <small class="text-muted">Fecha de pausa</small>
                            <div class="fw-bold">
                                {{ item.pausa_activa.fecha_inicio || "-" }}
                            </div>
                        </div>

                        <div class="col-md-4">
                            <small class="text-muted">Días de pausa</small>
                            <div class="fw-bold">
                                {{ item.pausa_activa.dias_pausa ?? 0 }}
                            </div>
                        </div>

                        <div class="col-md-12">
                            <small class="text-muted">Justificación</small>
                            <div class="fw-bold">
                                {{ item.pausa_activa.justificacion || "-" }}
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12">
                    <hr />
                    <h6 class="text-primary">Información del cliente</h6>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Teléfono</small>
                    <div>{{ item.cliente?.fono || "No registrado" }}</div>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Correo</small>
                    <div>{{ item.cliente?.correo || "No registrado" }}</div>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Fecha de registro</small>
                    <div>{{ item.fecha }}</div>
                </div>

                <div class="col-md-6">
                    <small class="text-muted">Hora</small>
                    <div>{{ item.hora }}</div>
                </div>

                <div class="col-12" v-if="item.declaracion_jurada">
                    <div class="alert alert-info mb-0">
                        <i class="fas fa-file-signature me-1"></i>
                        Esta inscripción cuenta con declaración jurada.
                    </div>
                </div>
            </div>
        </template>

        <template #footer>
            <button
                type="button"
                class="btn btn-secondary"
                @click.prevent="cerrarFormulario"
            >
                Cerrar
            </button>
        </template>
    </MiModal>
</template>
