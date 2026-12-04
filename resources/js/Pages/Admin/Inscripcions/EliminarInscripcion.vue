<script setup>
import { ref } from "vue";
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

const form = useForm({});
watch(
    () => form.errors,
    (errors) => {
        const mensajes = Object.values(errors);

        if (mensajes.length > 0) {
            Swal.fire({
                icon: "error",
                title: "No se pudo procesar",
                text: mensajes[0],
                confirmButtonText: "Entendido",
            });
        }
    },
    { deep: true },
);

const cerrarFormulario = () => {
    muestra_form.value = false;
    emit("cerrar-formulario");
};

const enviarFormulario = () => {
    enviando.value = true;

    form.delete(route("inscripcions.destroy", props.item.id), {
        preserveScroll: true,
        onSuccess: () => {
            emit("envio-formulario");
            cerrarFormulario();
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
        :header-class="'bg-danger'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-white">
                <i class="fas fa-trash-alt me-2"></i>
                Eliminar inscripción
            </h4>

            <button
                type="button"
                class="btn-close btn-close-white"
                @click.prevent="cerrarFormulario"
            ></button>
        </template>

        <template #body>
            <div class="text-center py-3">
                <i
                    class="fas fa-exclamation-triangle text-danger fa-3x mb-3"
                ></i>

                <h5>¿Estás seguro(a) de eliminar esta inscripción?</h5>

                <p class="text-muted mb-2">
                    Cliente:
                    <strong>{{ item.cliente?.full_name }}</strong>
                </p>

                <p class="text-muted mb-0">
                    Plan:
                    <strong>{{ item.producto?.nombre }}</strong>
                </p>

                <div class="alert alert-danger mt-3 mb-0 text-white">
                    Esta operación debe realizarse con precaución. Se conservará
                    el historial de ventas relacionado.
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
                class="btn btn-danger"
                :disabled="enviando"
                @click.prevent="enviarFormulario"
            >
                <i
                    :class="
                        enviando ? 'fas fa-spinner fa-spin' : 'fas fa-trash-alt'
                    "
                    class="me-1"
                ></i>

                {{ enviando ? "Eliminando..." : "Eliminar inscripción" }}
            </button>
        </template>
    </MiModal>
</template>
