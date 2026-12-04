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

// Relación de la pausa activa
const pausa = computed(() => props.item.pausa_activa);

// Fecha actual
const hoy = new Date();
const fechaHoy = [
    hoy.getFullYear(),
    String(hoy.getMonth() + 1).padStart(2, "0"),
    String(hoy.getDate()).padStart(2, "0"),
].join("-");

// Diferencia entre dos fechas en días calendario
const diferenciaDias = (fechaInicio, fechaFin) => {
    if (!fechaInicio || !fechaFin) return 0;

    const inicio = new Date(`${fechaInicio}T00:00:00Z`);
    const fin = new Date(`${fechaFin}T00:00:00Z`);

    return Math.max(0, Math.floor((fin - inicio) / 86400000));
};

// Días transcurridos desde que comenzó la pausa
const diasPausaTranscurridos = computed(() => {
    if (!pausa.value?.fecha_inicio) return 0;

    return diferenciaDias(pausa.value.fecha_inicio, fechaHoy);
});

// Días que tenía disponibles al momento de pausar
const diasDisponibles = computed(() => Number(props.item.dias_restantes) || 0);

// Nueva fecha de finalización
// Se recuperan los días restantes desde la fecha de reanudación.
const nuevaFechaFin = computed(() => {
    if (indefinido.value || !diasDisponibles.value) {
        return null;
    }

    const fecha = new Date(`${fechaHoy}T00:00:00`);

    fecha.setDate(fecha.getDate() + (diasDisponibles.value - 1));

    return [
        fecha.getFullYear(),
        String(fecha.getMonth() + 1).padStart(2, "0"),
        String(fecha.getDate()).padStart(2, "0"),
    ].join("-");
});

// Evitar reanudar una pausa que todavía no comenzó
const pausaNoIniciada = computed(() => {
    return pausa.value?.fecha_inicio > fechaHoy;
});

const form = useForm({
    observacion_reanudacion: "",
});

watch(
    () => props.muestra_formulario,
    (valor) => {
        muestra_form.value = valor;
    },
);

const cerrarFormulario = () => {
    muestra_form.value = false;
    emit("cerrar-formulario");
};

const enviarFormulario = () => {
    if (!pausa.value) return;

    if (pausaNoIniciada.value) {
        Swal.fire({
            icon: "warning",
            title: "Pausa programada",
            text: "La pausa todavía no ha comenzado.",
            confirmButtonText: "Entendido",
        });
        return;
    }

    Swal.fire({
        icon: "question",
        title: "¿Reanudar inscripción?",
        text: "Se finalizará la pausa y se recuperarán los días disponibles.",
        showCancelButton: true,
        confirmButtonText: "Sí, reanudar",
        cancelButtonText: "Cancelar",
        confirmButtonColor: "#198754",
    }).then((result) => {
        if (!result.isConfirmed) return;

        enviando.value = true;

        form.post(route("inscripcions.reanudar", props.item.id), {
            preserveScroll: true,

            onSuccess: () => {
                Swal.fire({
                    icon: "success",
                    title: "¡Operación exitosa!",
                    text: "La inscripción fue reanudada correctamente.",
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
    });
};
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-md'"
        :header-class="'bg-success'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-white">
                <i class="fas fa-play-circle me-2"></i>
                Reanudar inscripción
            </h4>

            <button
                type="button"
                class="btn-close"
                @click.prevent="cerrarFormulario"
            ></button>
        </template>

        <template #body>
            <!-- DATOS DEL CLIENTE -->
            <div class="alert alert-light border">
                <div class="fw-bold">
                    {{ item.cliente?.full_name }}
                </div>

                <small class="text-muted">
                    {{ item.producto?.nombre }}
                </small>

                <div class="mt-2">
                    <span class="badge bg-warning text-dark">
                        INSCRIPCIÓN PAUSADA
                    </span>

                    <span
                        class="badge ms-1"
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

            <!-- INFORMACIÓN DE PAUSA -->
            <template v-if="pausa">
                <h6 class="fw-bold text-primary mb-3">
                    <i class="fas fa-pause-circle me-1"></i>
                    Información de la pausa
                </h6>

                <div class="border rounded p-3 mb-3">
                    <div class="d-flex justify-content-between mb-2">
                        <small class="text-muted">Fecha de inicio</small>
                        <strong>
                            {{ pausa.fecha_inicio || "-" }}
                        </strong>
                    </div>

                    <div class="d-flex justify-content-between mb-2">
                        <small class="text-muted">Días transcurridos</small>
                        <strong class="text-warning">
                            {{ diasPausaTranscurridos }} días
                        </strong>
                    </div>

                    <div class="mb-2">
                        <small class="text-muted d-block">
                            Justificación
                        </small>

                        <span>
                            {{ pausa.justificacion || "-" }}
                        </span>
                    </div>

                    <hr />

                    <div class="d-flex justify-content-between">
                        <small class="text-muted">Fecha de reanudación</small>
                        <strong>{{ fechaHoy }}</strong>
                    </div>
                </div>
            </template>

            <div v-else class="alert alert-danger">
                No se encontró una pausa activa para esta inscripción.
            </div>

            <!-- RECUPERACIÓN DE VIGENCIA -->
            <template v-if="!indefinido">
                <div class="alert alert-info">
                    <h6 class="fw-bold mb-3">
                        <i class="fas fa-calendar-check me-1"></i>
                        Recuperación de vigencia
                    </h6>

                    <div class="d-flex justify-content-between mb-2">
                        <span>Días disponibles al pausar</span>
                        <strong> {{ diasDisponibles }} días </strong>
                    </div>

                    <div class="d-flex justify-content-between mb-2">
                        <span>Días transcurridos de pausa</span>
                        <strong> {{ diasPausaTranscurridos }} días </strong>
                    </div>

                    <hr />

                    <div class="d-flex justify-content-between">
                        <span>Nueva fecha de finalización</span>
                        <strong class="text-success">
                            {{ nuevaFechaFin || "Sin vigencia" }}
                        </strong>
                    </div>
                </div>
            </template>

            <template v-else>
                <div class="alert alert-primary">
                    <i class="fas fa-info-circle me-1"></i>
                    Esta inscripción tiene vigencia indefinida. Se finalizará la
                    pausa sin modificar fechas de vencimiento.
                </div>
            </template>

            <!-- OBSERVACIÓN -->
            <div class="mb-3">
                <label class="form-label">
                    Observación de reanudación
                    <small class="text-muted">(Opcional)</small>
                </label>

                <textarea
                    class="form-control"
                    rows="3"
                    v-model="form.observacion_reanudacion"
                    placeholder="Escribe alguna observación..."
                ></textarea>

                <div
                    class="text-danger small"
                    v-if="form.errors.observacion_reanudacion"
                >
                    {{ form.errors.observacion_reanudacion }}
                </div>
            </div>

            <div v-if="pausaNoIniciada" class="alert alert-warning mb-0">
                <i class="fas fa-exclamation-triangle me-1"></i>
                Esta pausa está programada para una fecha futura. No se puede
                reanudar antes de su inicio.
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
                class="btn btn-success"
                :disabled="enviando || !pausa || pausaNoIniciada"
                @click.prevent="enviarFormulario"
            >
                <i
                    :class="enviando ? 'fas fa-spinner fa-spin' : 'fas fa-play'"
                    class="me-1"
                ></i>

                {{ enviando ? "Procesando..." : "Confirmar reanudación" }}
            </button>
        </template>
    </MiModal>
</template>
