<script setup>
import { ref, computed, watch } from "vue";
import { useForm } from "@inertiajs/vue3";
import MiModal from "@/Components/MiModal.vue";

const props = defineProps({
    muestra_formulario: Boolean,
    item: {
        type: Object,
        required: true,
    },
});

const emit = defineEmits(["cerrar-formulario", "envio-formulario"]);

const muestra_form = ref(props.muestra_formulario);
const enviando = ref(false);

const indefinido = computed(
    () => Number(props.item.producto?.indefinido) === 1,
);

const form = useForm({
    fecha_pausa: "",
    dias_pausa: "",
    justificacion_pausa: "",
});

const cerrarFormulario = () => {
    muestra_form.value = false;
    emit("cerrar-formulario");
};

const fechaMinima = computed(() => props.item.fecha_inicio);

// Para planes definidos, la fecha de pausa no puede superar
// la fecha de finalización de la inscripción.
const fechaMaxima = computed(() =>
    indefinido.value ? null : props.item.fecha_fin,
);

const fechaFinNueva = computed(() => {
    if (indefinido.value || !form.dias_pausa || !props.item.fecha_fin) {
        return null;
    }

    const fecha = new Date(props.item.fecha_fin + "T00:00:00");

    fecha.setDate(fecha.getDate() + Number(form.dias_pausa - 1));

    return fecha.toLocaleDateString("en-CA");
});

watch(
    () => form.fecha_pausa,
    () => {
        form.clearErrors("fecha_pausa");
    },
);

const enviarFormulario = () => {
    enviando.value = true;

    form.post(route("inscripcions.pausar", props.item.id), {
        preserveScroll: true,

        onSuccess: () => {
            Swal.fire({
                icon: "success",
                title: "¡Operación exitosa!",
                text: "La inscripción fue pausada correctamente.",
                timer: 2000,
                showConfirmButton: false,
            });

            emit("envio-formulario");
            cerrarFormulario();
        },

        onError: (errors) => {
            const mensajes = Object.values(errors);

            Swal.fire({
                icon: "error",
                title: "No se pudo procesar",
                text: mensajes[0] || "Ocurrió un error inesperado.",
                confirmButtonText: "Entendido",
            });
        },

        onFinish: () => {
            enviando.value = false;
        },
    });
};
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-md'"
        :header-class="'bg-warning'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-dark">
                <i class="fas fa-pause-circle me-2"></i>
                Pausar inscripción
            </h4>

            <button
                type="button"
                class="btn-close"
                @click.prevent="cerrarFormulario"
            ></button>
        </template>

        <template #body>
            <div class="alert alert-light border">
                <div class="fw-bold">
                    {{ item.cliente?.full_name }}
                </div>

                <small class="text-muted">
                    {{ item.producto?.nombre }}
                </small>

                <div class="mt-2">
                    <span
                        class="badge"
                        :class="indefinido ? 'bg-primary' : 'bg-success'"
                    >
                        {{
                            indefinido
                                ? "Vigencia indefinida"
                                : "Vigencia definida"
                        }}
                    </span>
                </div>
            </div>

            <div class="mb-3">
                <label class="form-label">
                    Fecha de inicio de pausa
                    <span class="text-danger">*</span>
                </label>

                <input
                    type="date"
                    class="form-control"
                    v-model="form.fecha_pausa"
                    :min="fechaMinima"
                    :max="fechaMaxima"
                />

                <div class="text-danger small" v-if="form.errors.fecha_pausa">
                    {{ form.errors.fecha_pausa }}
                </div>
            </div>

            <div class="mb-3">
                <label class="form-label">
                    Días de pausa
                    <span class="text-danger">*</span>
                </label>

                <input
                    type="number"
                    class="form-control"
                    v-model="form.dias_pausa"
                    min="1"
                    step="1"
                    placeholder="Cantidad de días"
                />

                <div class="text-danger small" v-if="form.errors.dias_pausa">
                    {{ form.errors.dias_pausa }}
                </div>
            </div>

            <template v-if="!indefinido">
                <div class="alert alert-info">
                    <div class="d-flex justify-content-between mb-2">
                        <span>Fecha de finalización actual</span>
                        <strong>{{ item.fecha_fin }}</strong>
                    </div>

                    <div class="d-flex justify-content-between mb-2">
                        <span>Días restantes</span>
                        <strong>
                            {{ item.dias_restantes_calculados }} días
                        </strong>
                    </div>

                    <hr />

                    <div class="d-flex justify-content-between">
                        <span>Nueva fecha de finalización</span>
                        <strong>
                            {{ fechaFinNueva || "Pendiente" }}
                        </strong>
                    </div>
                </div>
            </template>

            <template v-else>
                <div class="alert alert-primary">
                    <i class="fas fa-info-circle me-1"></i>
                    Esta inscripción es indefinida. No se modificará su vigencia
                    ni se descontarán días restantes.
                </div>
            </template>

            <div class="mb-3">
                <label class="form-label">
                    Justificación
                    <span class="text-danger">*</span>
                </label>

                <textarea
                    class="form-control"
                    rows="3"
                    v-model="form.justificacion_pausa"
                    placeholder="Describe el motivo de la pausa..."
                ></textarea>

                <div
                    class="text-danger small"
                    v-if="form.errors.justificacion_pausa"
                >
                    {{ form.errors.justificacion_pausa }}
                </div>
            </div>
        </template>

        <template #footer>
            <button
                type="button"
                class="btn btn-secondary"
                @click.prevent="cerrarFormulario"
            >
                Cancelar
            </button>

            <button
                type="button"
                class="btn btn-warning"
                :disabled="enviando"
                @click.prevent="enviarFormulario"
            >
                <i
                    :class="
                        enviando ? 'fas fa-spinner fa-spin' : 'fas fa-pause'
                    "
                    class="me-1"
                ></i>

                {{ enviando ? "Procesando..." : "Confirmar pausa" }}
            </button>
        </template>
    </MiModal>
</template>
