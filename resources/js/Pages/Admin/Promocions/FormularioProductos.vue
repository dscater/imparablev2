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
    return `<i class="fa fa-boxes"></i> Productos asignados a la promoción ${form.nombre}`;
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

const productosDisponibles = ref([]);
const productosSeleccionados = ref([]);

const buscandoProductos = ref(false);
const guardandoProductos = ref(false);
const busquedaProducto = ref("");

let timeoutBusqueda = null;

// Mostrar selector solamente para promociones específicas
const permiteAsignarProductos = computed(() => {
    return true;
});
// Buscar productos remotamente
const buscarProductos = (query) => {
    clearTimeout(timeoutBusqueda);

    if (query.length < 2) {
        productosDisponibles.value = [...productosSeleccionados.value];
        return;
    }

    timeoutBusqueda = setTimeout(async () => {
        buscandoProductos.value = true;

        try {
            const response = await axios.get(route("productos.buscar"), {
                params: {
                    q: query,
                    tipo: form.tipo, // TODOS o tipo específico
                },
            });

            const mapa = new Map();

            [...productosSeleccionados.value, ...response.data].forEach(
                (producto) => {
                    mapa.set(producto.id, producto);
                },
            );

            productosDisponibles.value = [...mapa.values()];
        } catch (error) {
            console.error("Error buscando productos", error);
        } finally {
            buscandoProductos.value = false;
        }
    }, 350);
};
// Cargar productos existentes al editar
const cargarProductosAsignados = async () => {
    productosSeleccionados.value = [];
    productosDisponibles.value = [];

    if (!form.id || !permiteAsignarProductos.value) {
        return;
    }

    try {
        const response = await axios.get(
            route("producto_promocions.index", form.id),
        );

        productosSeleccionados.value = response.data;
        productosDisponibles.value = [...response.data];
    } catch (error) {
        console.error("Error cargando productos asignados", error);
    }
};

// Cuando cambia el tipo de promoción
watch(
    () => form.tipo,
    () => {
        productosDisponibles.value = [...productosSeleccionados.value];

        busquedaProducto.value = "";
    },
);

// Guardar asignaciones
const guardarProductos = async () => {
    if (!form.id) {
        Swal.fire({
            icon: "info",
            title: "Primero guarda la promoción",
            text: "Debes registrar la promoción antes de asignar productos.",
        });
        return;
    }

    guardandoProductos.value = true;

    try {
        await axios.post(route("producto_promocions.sync", form.id), {
            productos: productosSeleccionados.value.map(
                (producto) => producto.id,
            ),
        });

        Swal.fire({
            icon: "success",
            title: "Correcto",
            text: "Productos actualizados correctamente.",
        });

        emits("envio-formulario");
    } catch (error) {
        console.error(error);

        Swal.fire({
            icon: "error",
            title: "Error",
            text:
                error.response?.data?.message ??
                "No fue posible actualizar los productos.",
        });
    } finally {
        guardandoProductos.value = false;
    }
};

const emits = defineEmits(["cerrar-formulario", "envio-formulario"]);

watch(muestra_form, (newVal) => {
    if (!newVal) {
        emits("cerrar-formulario");
    }
});

watch(
    () => muestra_form.value,
    (visible) => {
        if (visible && form.id) {
            cargarProductosAsignados();
        }
    },
);

const cerrarFormulario = () => {
    muestra_form.value = false;
    document.getElementsByTagName("body")[0].classList.remove("modal-open");
};

onMounted(() => {
    if (form.id) {
        cargarProductosAsignados();
    }
});
</script>

<template>
    <MiModal
        :open_modal="muestra_form"
        @close="cerrarFormulario"
        :size="'modal-xl'"
        :header-class="'bg-principal'"
        :footer="false"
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
            <div class="row">
                <!-- ASIGNACIÓN DE PRODUCTOS -->
                <div class="col-12" v-if="permiteAsignarProductos">
                    <div class="card border shadow-none">
                        <div class="card-header bg-light">
                            <div
                                class="d-flex justify-content-between align-items-center"
                            >
                                <div>
                                    <h6 class="fw-bold mb-1">
                                        <i
                                            class="fas fa-boxes text-primary me-1"
                                        ></i>
                                        Productos asignados "{{ form.nombre }}"
                                    </h6>

                                    <small class="text-muted text-xs">
                                        Selecciona los productos que
                                        pertenecerán a esta promoción.
                                    </small>
                                </div>

                                <span class="badge text-bg-primary text-md">
                                    {{ productosSeleccionados.length }}
                                    asignados
                                </span>
                            </div>
                        </div>

                        <div class="card-body">
                            <!-- BUSCADOR REMOTO -->
                            <div class="mb-3">
                                <label class="form-label fw-semibold">
                                    <i class="fa fa-search"></i> Buscar
                                    productos
                                </label>

                                <el-select
                                    v-model="productosSeleccionados"
                                    multiple
                                    filterable
                                    remote
                                    reserve-keyword
                                    :remote-method="buscarProductos"
                                    :loading="buscandoProductos"
                                    value-key="id"
                                    placeholder="Escribe código o nombre del producto..."
                                    class="w-100"
                                    size="large"
                                    :disabled="!form.id"
                                    clearable
                                    collapse-tags
                                    :max-collapse-tags="3"
                                    loading-text="Cargando"
                                    no-data-text="Sin datos"
                                    no-match-text="Sin resultados"
                                >
                                    <el-option
                                        v-for="producto in productosDisponibles"
                                        :key="producto.id"
                                        :value="producto"
                                        :label="
                                            producto.codigo +
                                            ' - ' +
                                            producto.nombre
                                        "
                                    >
                                        <div
                                            class="d-flex justify-content-between align-items-center"
                                        >
                                            <div>
                                                <span class="fw-semibold">
                                                    {{ producto.codigo }}
                                                </span>

                                                <span class="text-muted ms-2">
                                                    {{ producto.nombre }}
                                                </span>
                                            </div>

                                            <span
                                                class="badge text-bg-light border"
                                            >
                                                {{ producto.tipo }}
                                            </span>
                                        </div>
                                    </el-option>
                                </el-select>

                                <small class="text-muted text-xs">
                                    Escribe al menos 2 caracteres para realizar
                                    la búsqueda.
                                </small>

                                <div
                                    v-if="!form.id"
                                    class="alert alert-warning py-2 mt-2 mb-0"
                                >
                                    <i class="fas fa-info-circle me-1"></i>
                                    Guarda primero la promoción para habilitar
                                    la asignación.
                                </div>
                            </div>

                            <!-- TABLA DE PRODUCTOS -->
                            <div class="table-responsive">
                                <table
                                    class="table table-sm table-hover table-bordered align-middle mb-0"
                                >
                                    <thead class="table-light">
                                        <tr class="text-sm fw-bold">
                                            <th style="width: 50px">#</th>
                                            <th style="width: 130px">Código</th>
                                            <th>Nombre del producto</th>
                                            <th
                                                style="width: 120px"
                                                class="text-center"
                                            >
                                                Tipo
                                            </th>
                                            <th
                                                style="width: 70px"
                                                class="text-center"
                                            >
                                                Acción
                                            </th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        <tr
                                            v-for="(
                                                producto, index
                                            ) in productosSeleccionados"
                                            :key="producto.id"
                                            class="text-sm"
                                        >
                                            <td class="text-center">
                                                {{ index + 1 }}
                                            </td>

                                            <td class="fw-semibold">
                                                {{ producto.codigo }}
                                            </td>

                                            <td>
                                                {{ producto.nombre }}
                                            </td>

                                            <td class="text-center">
                                                <span
                                                    class="badge text-bg-secondary"
                                                >
                                                    {{ producto.tipo }}
                                                </span>
                                            </td>

                                            <td class="text-center">
                                                <button
                                                    type="button"
                                                    class="btn btn-outline-danger btn-sm"
                                                    title="Quitar producto"
                                                    @click="
                                                        productosSeleccionados =
                                                            productosSeleccionados.filter(
                                                                (p) =>
                                                                    p.id !==
                                                                    producto.id,
                                                            )
                                                    "
                                                >
                                                    <i
                                                        class="fas fa-trash-alt"
                                                    ></i>
                                                </button>
                                            </td>
                                        </tr>

                                        <tr
                                            v-if="
                                                productosSeleccionados.length ===
                                                0
                                            "
                                        >
                                            <td
                                                colspan="5"
                                                class="text-center py-4"
                                            >
                                                <i
                                                    class="fas fa-box-open text-muted fs-3"
                                                ></i>

                                                <p
                                                    class="text-muted mb-0 mt-2 w-100 text-center"
                                                >
                                                    No hay productos asignados.
                                                </p>
                                            </td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>

                            <!-- GUARDAR PRODUCTOS -->
                            <div class="d-flex justify-content-end mt-3">
                                <button
                                    type="button"
                                    class="btn btn-secondary btn-sm me-2"
                                    @click.prevent="cerrarFormulario()"
                                >
                                    <i class="fa fa-times"></i> Cancelar
                                </button>
                                <button
                                    type="button"
                                    class="btn btn-primary btn-sm"
                                    :disabled="!form.id || guardandoProductos"
                                    @click="guardarProductos"
                                >
                                    <i
                                        class="fas"
                                        :class="
                                            guardandoProductos
                                                ? 'fa-spinner fa-spin'
                                                : 'fa-save'
                                        "
                                    ></i>

                                    {{
                                        guardandoProductos
                                            ? "Guardando..."
                                            : "Guardar productos asignados"
                                    }}
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </template>
    </MiModal>
</template>
