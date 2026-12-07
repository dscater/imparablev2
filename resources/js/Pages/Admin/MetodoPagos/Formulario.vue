<script setup>
import MiModal from "@/Components/MiModal.vue";
import { useForm, usePage } from "@inertiajs/vue3";
import { watch, ref, computed, onMounted, nextTick } from "vue";
import { ElPopover } from "element-plus";
import "element-plus/es/components/popover/style/css";
const props = defineProps({
    muestra_formulario: {
        type: Boolean,
        default: false,
    },
    form: {
        type: Object,
    },
});

const muestra_form = ref(props.muestra_formulario);
const enviando = ref(false);
const form = props.form;

const tituloDialog = computed(() => {
    return form.id == 0
        ? `<i class="fa fa-plus"></i> Nuevo Método de Pago`
        : `<i class="fa fa-edit"></i> Editar Método de Pago`;
});

const textBtn = computed(() => {
    if (enviando.value) {
        return `<i class="fa fa-spin fa-spinner"></i> Enviando...`;
    }
    if (form.id == 0) {
        return `<i class="fa fa-save"></i> Guardar`;
    }
    return `<i class="fa fa-edit"></i> Actualizar`;
});

const enviarFormulario = () => {
    enviando.value = true;
    let url =
        form.id == 0
            ? route("metodo_pagos.store")
            : route("metodo_pagos.update", form.id);

    form.post(url, {
        preserveScroll: true,
        forceFormData: true,
        onSuccess: (response) => {
            console.log("correcto");
            const success =
                response.props.flash.success ?? "Proceso realizado con éxito";
            Swal.fire({
                icon: "success",
                title: "Correcto",
                html: `<strong>${success}</strong>`,
                confirmButtonText: `Aceptar`,
                customClass: {
                    confirmButton: "btn-alert-success",
                },
            });

            document
                .getElementsByTagName("body")[0]
                .classList.remove("modal-open");
            emits("envio-formulario");
        },
        onError: (err, code) => {
            console.log(code ?? "");
            console.log(form.errors);
            if (form.errors) {
                const error =
                    "Existen errores en el formulario, por favor verifique";
                Swal.fire({
                    icon: "info",
                    title: "Error",
                    html: `<strong>${error}</strong>`,
                    confirmButtonText: `Aceptar`,
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            } else {
                const error =
                    "Ocurrió un error inesperado contactese con el Administrador";
                Swal.fire({
                    icon: "info",
                    title: "Error",
                    html: `<strong>${error}</strong>`,
                    confirmButtonText: `Aceptar`,
                    customClass: {
                        confirmButton: "btn-error",
                    },
                });
            }
            console.log("error: " + err.error);
        },
        onFinish: () => {
            enviando.value = false;
        },
    });
};

const emits = defineEmits(["cerrar-formulario", "envio-formulario"]);

watch(muestra_form, (newVal) => {
    if (!newVal) {
        emits("cerrar-formulario");
    }
});

const cerrarFormulario = () => {
    muestra_form.value = false;
    document.getElementsByTagName("body")[0].classList.remove("modal-open");
};

onMounted(() => {});
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-xl'"
        :header-class="'bg-principal'"
        :footer-class="'justify-content-end'"
    >
        <template #header>
            <h4 class="modal-title text-white" v-html="tituloDialog"></h4>
            <button
                type="button"
                class="btn-close btn-close-white"
                @click.prevent="cerrarFormulario()"
            ></button>
        </template>

        <template #body>
            <form @submit.prevent="enviarFormulario()">
                <p class="text-muted text-xs mb-0">
                    Todos los campos con
                    <span class="text-danger">(*)</span> son obligatorios.
                </p>
                <div class="row">
                    <div class="col-md-6 mt-2">
                        <label class="required"
                            >Nombre del Método de Pago</label
                        >
                        <el-input
                            type="text"
                            :class="{
                                'parsley-error': form.errors?.nombre,
                            }"
                            v-model="form.nombre"
                            autosize
                        ></el-input>
                        <ul
                            v-if="form.errors?.nombre"
                            class="d-block text-danger list-unstyled"
                        >
                            <li class="parsley-required">
                                {{ form.errors?.nombre }}
                            </li>
                        </ul>
                    </div>
                    <div class="col-md-6 mt-2">
                        <label class=""
                            >Afecta efectivo
                            <el-popover :width="300" trigger="click">
                                <template #reference>
                                    <i
                                        class="fa fa-info-circle cursor-pointer text-primary fs-6"
                                    ></i>
                                </template>
                                <template #default>
                                    <div
                                        class="demo-rich-conent"
                                        style="
                                            display: flex;
                                            gap: 16px;
                                            flex-direction: column;
                                        "
                                    >
                                        AFECTA EFECTIVO
                                        <div>
                                            <p
                                                class="demo-rich-content__name"
                                                style="
                                                    margin: 0;
                                                    font-weight: 500;
                                                    color: var(--bgActivo);
                                                "
                                            >
                                                <i class="fa fa-circle"></i>
                                                SI
                                            </p>
                                            <p
                                                class="demo-rich-content__mention"
                                                style="
                                                    margin: 0;
                                                    font-size: 14px;
                                                    color: var(--el-color-info);
                                                "
                                            >
                                                El monto manejado existe
                                                fisicamente en la CAJA
                                            </p>
                                        </div>
                                        <div>
                                            <p
                                                class="demo-rich-content__name"
                                                style="
                                                    margin: 0;
                                                    font-weight: 500;
                                                    color: var(
                                                        --bgDarkPrincipal
                                                    );
                                                "
                                            >
                                                <i class="fa fa-circle"></i>
                                                NO
                                            </p>
                                            <p
                                                class="demo-rich-content__mention"
                                                style="
                                                    margin: 0;
                                                    font-size: 14px;
                                                    color: var(--el-color-info);
                                                "
                                            >
                                                El monto manejado no se
                                                encuentra fisicamente en la CAJA
                                            </p>
                                        </div>
                                    </div>
                                </template>
                            </el-popover></label
                        >
                        <br />
                        <el-switch
                            size="large"
                            active-text="SI"
                            inactive-text="NO"
                            v-model="form.afecta_efectivo"
                            :active-value="true"
                            :inactive-value="false"
                            style="
                                --el-switch-on-color: #13ce66;
                                --el-switch-off-color: #1d1f21;
                            "
                        />
                        <ul
                            v-if="form.errors?.afecta_efectivo"
                            class="d-block text-danger list-unstyled"
                        >
                            <li class="parsley-required">
                                {{ form.errors?.afecta_efectivo }}
                            </li>
                        </ul>
                    </div>

                    <div class="col-md-6 mt-2">
                        <label class="">Descripción del Método de Pago</label>
                        <el-input
                            type="text"
                            :class="{
                                'parsley-error': form.errors?.descripcion,
                            }"
                            v-model="form.descripcion"
                            autosize
                        ></el-input>
                        <ul
                            v-if="form.errors?.descripcion"
                            class="d-block text-danger list-unstyled"
                        >
                            <li class="parsley-required">
                                {{ form.errors?.descripcion }}
                            </li>
                        </ul>
                    </div>
                    <div class="col-md-6 mt-2">
                        <label class=""
                            >Icono del Método de Pago
                            <a
                                href="https://fontawesome.com/v5/search?ic=free-collection"
                                target="_blank"
                                >Fontawesome</a
                            ></label
                        >
                        <div class="input-group">
                            <input
                                type="text"
                                class="form-control"
                                v-model="form.icon"
                                autosize
                            />
                            <span class="input-group-text"
                                ><i
                                    :class="[
                                        form.icon ? form.icon : 'fa fa-minus',
                                    ]"
                                ></i
                            ></span>
                        </div>
                        <span class="text-xs">Ej.: fa fa-qrcode</span>
                        <ul
                            v-if="form.errors?.icon"
                            class="d-block text-danger list-unstyled"
                        >
                            <li class="parsley-required">
                                {{ form.errors?.icon }}
                            </li>
                        </ul>
                    </div>
                </div>
            </form>
        </template>
        <template #footer>
            <button
                type="button"
                class="btn btn-default"
                @click.prevent="cerrarFormulario()"
            >
                Cerrar
            </button>
            <button
                type="button"
                class="btn btn-primary"
                :disabled="enviando"
                @click.prevent="enviarFormulario"
                v-html="textBtn"
            ></button>
        </template>
    </MiModal>
</template>
