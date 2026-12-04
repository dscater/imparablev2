<script setup>
import Content from "@/Components/Content.vue";
import MiPaginacion from "@/Components/MiPaginacion.vue";
import { Head, Link, router, usePage } from "@inertiajs/vue3";
import { usePromocions } from "@/composables/promocions/usePromocions";
import { useAxios } from "@/composables/axios/useAxios";
import { ref, onMounted } from "vue";
import Formulario from "./Formulario.vue";
import FormularioProductos from "./FormularioProductos.vue";
const { props: props_page } = usePage();
const { setPromocion, limpiarPromocion, form } = usePromocions();
const { axiosDelete } = useAxios();

const multiSearch = ref({
    search: "",
    filtro: [],
});

const loadingLista = ref(true);
const listPromociones = ref([]);
const currentPage = ref(1);
const perPage = ref(24);
const total_registros = ref(0);
const cambioDePagina = async (value) => {
    loadingLista.value = true;
    currentPage.value = value;
    cargarPromociones();
};
const cargarPromociones = async (page = 1) => {
    let url = route("promocions.paginado", {
        perPage: perPage.value,
        page: currentPage.value,
        orderBy: "id",
        orderAsc: "desc",
    });
    loadingLista.value = true;
    try {
        const respuesta = await axios.get(url, {
            params: multiSearch.value,
        });
        listPromociones.value = respuesta.data.data;
        total_registros.value = respuesta.data.total;
    } catch (error) {
        console.error("Error al cargar promociones:", error);
    } finally {
        loadingLista.value = false;
    }
};
onMounted(() => {
    cargarPromociones();
});

const muestra_formulario = ref(false);

const agregarRegistro = () => {
    limpiarPromocion();
    muestra_formulario.value = true;
};

const updateDatatable = async () => {
    cargarPromociones();
    limpiarPromocion();
    muestra_formulario.value = false;
};

const updateSinLimpiar = async () => {
    cargarPromociones();
};

const eliminarPromocion = (item) => {
    Swal.fire({
        title: "¿Quierés eliminar este registro?",
        html: `<strong>${item.nombre}</strong>`,
        showCancelButton: true,
        confirmButtonText: "Si, eliminar",
        cancelButtonText: "No, cancelar",
        denyButtonText: `No, cancelar`,
        customClass: {
            confirmButton: "btn-danger",
        },
    }).then(async (result) => {
        /* Read more about isConfirmed, isDenied below */
        if (result.isConfirmed) {
            let respuesta = await axiosDelete(
                route("promocions.destroy", item.id),
            );
            if (respuesta && respuesta.sw) {
                updateDatatable();
            }
        }
    });
};

const muestra_productos = ref(false);
const asignarProductos = (item) => {
    setPromocion(item);
    // Aquí puedes abrir tu modal de asignación
    muestra_productos.value = true;
};
</script>
<template>
    <Head title="Promociones y Descuentos"></Head>
    <Content>
        <template #header>
            <div class="row">
                <div class="col-sm-6">
                    <h3 class="m-0">
                        <i class="fa fa-tags"></i> Promociones y Descuentos
                    </h3>
                </div>
                <!-- /.col -->
                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <Link :href="route('inicio')">Inicio</Link>
                        </li>
                        <li class="breadcrumb-item active">
                            Promociones y Descuentos
                        </li>
                    </ol>
                </div>
                <!-- /.col -->
            </div>
            <!-- /.row -->
        </template>
        <div class="row">
            <div class="col-md-12">
                <div class="row">
                    <div class="col-md-4">
                        <button
                            v-if="
                                props_page.auth?.user.permisos == '*' ||
                                props_page.auth?.user.permisos.includes(
                                    'promocions.create',
                                )
                            "
                            type="button"
                            class="btn btn-primary text-sm"
                            @click="agregarRegistro"
                        >
                            <i class="fa fa-plus"></i> Nueva Promoción o
                            Descuento
                        </button>
                    </div>
                    <div class="col-md-8 my-1">
                        <div class="row justify-content-end">
                            <div class="col-md-5">
                                <div class="input-group">
                                    <input
                                        type="search"
                                        v-model="multiSearch.search"
                                        placeholder="Buscar"
                                        class="form-control border-1 border-right-0"
                                    />
                                    <div class="input-append">
                                        <button
                                            class="btn btn-default bg-white rounded-0"
                                            @click="updateDatos"
                                        >
                                            <i class="fa fa-search"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row g-3">
                    <div
                        class="col-12 col-sm-6 col-lg-4 col-xxl-3"
                        v-for="item in listPromociones"
                        :key="item.id"
                    >
                        <div class="card shadow-sm border-0">
                            <!-- ENCABEZADO -->
                            <div
                                class="card-header border-bottom-0 py-3"
                                :class="
                                    item.estado == 1
                                        ? 'bg-success-subtle'
                                        : 'bg-danger-subtle'
                                "
                            >
                                <div
                                    class="d-flex justify-content-between align-items-start gap-2"
                                >
                                    <div class="flex-grow-1">
                                        <h6
                                            class="fw-bold mb-1"
                                            :class="
                                                item.estado == 1
                                                    ? 'text-success'
                                                    : 'text-danger'
                                            "
                                        >
                                            {{ item.nombre }}
                                        </h6>

                                        <small class="text-muted">
                                            {{
                                                item.descripcion ||
                                                "Sin descripción"
                                            }}
                                        </small>
                                    </div>

                                    <span
                                        class="badge"
                                        :class="
                                            item.estado == 1
                                                ? 'text-bg-success'
                                                : 'text-bg-danger'
                                        "
                                    >
                                        {{
                                            item.estado == 1
                                                ? "ACTIVO"
                                                : "INACTIVO"
                                        }}
                                    </span>
                                </div>
                            </div>

                            <!-- CUERPO PRINCIPAL -->
                            <div class="card-body">
                                <!-- INFORMACIÓN PRINCIPAL -->
                                <div class="d-flex flex-wrap gap-2 mb-3">
                                    <span class="badge text-bg-primary">
                                        {{ item.tipo }}
                                    </span>

                                    <span
                                        class="badge text-bg-light border text-dark"
                                    >
                                        {{
                                            item.producto_promocions_count ?? 0
                                        }}
                                        asignados
                                    </span>
                                </div>

                                <!-- DESCUENTO -->
                                <div class="border rounded p-3 text-center">
                                    <small class="text-muted d-block"
                                        >Descuento</small
                                    >

                                    <h3 class="fw-bold text-success mb-0">
                                        <template
                                            v-if="
                                                item.porcentaje_monto ==
                                                'PORCENTAJE'
                                            "
                                        >
                                            {{ item.porcentaje }}%
                                        </template>

                                        <template v-else>
                                            Bs. {{ item.monto }}
                                        </template>
                                    </h3>

                                    <small class="text-muted">
                                        {{ item.porcentaje_monto }}
                                    </small>
                                </div>

                                <!-- DETALLES DESPLEGABLES -->
                                <div class="mt-3">
                                    <button
                                        class="btn btn-light border btn-sm w-100 d-flex justify-content-between align-items-center"
                                        type="button"
                                        data-bs-toggle="collapse"
                                        :data-bs-target="
                                            '#detalle-promocion-' + item.id
                                        "
                                        :aria-controls="
                                            'detalle-promocion-' + item.id
                                        "
                                        aria-expanded="false"
                                    >
                                        <span>
                                            <i
                                                class="fas fa-info-circle me-1"
                                            ></i>
                                            Ver detalles de la promoción
                                        </span>

                                        <i class="fas fa-chevron-down"></i>
                                    </button>

                                    <div
                                        class="collapse"
                                        :id="'detalle-promocion-' + item.id"
                                    >
                                        <div class="border rounded p-3 mt-2">
                                            <div
                                                class="d-flex justify-content-between mb-2"
                                            >
                                                <small class="text-muted"
                                                    >Condición</small
                                                >
                                                <small class="fw-semibold">
                                                    {{ item.condicion }}
                                                </small>
                                            </div>

                                            <div
                                                class="d-flex justify-content-between mb-2"
                                            >
                                                <small class="text-muted"
                                                    >Modalidad</small
                                                >
                                                <small class="fw-semibold">
                                                    {{
                                                        item.indefinido == 1
                                                            ? "INDEFINIDO"
                                                            : "FECHA LIMITADA"
                                                    }}
                                                </small>
                                            </div>

                                            <div
                                                class="d-flex justify-content-between mb-2"
                                            >
                                                <small class="text-muted"
                                                    >Fecha inicio</small
                                                >
                                                <small class="fw-semibold">
                                                    {{ item.fecha_ini }}
                                                </small>
                                            </div>

                                            <div
                                                v-if="item.indefinido == 0"
                                                class="d-flex justify-content-between"
                                            >
                                                <small class="text-muted"
                                                    >Fecha fin</small
                                                >
                                                <small class="fw-semibold">
                                                    {{ item.fecha_fin }}
                                                </small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- ACCIONES SIEMPRE VISIBLES -->
                            <div class="card-footer bg-white border-top-0 pt-0">
                                <button
                                    type="button"
                                    class="btn btn-outline-primary btn-sm w-100 mb-2"
                                    @click="asignarProductos(item)"
                                >
                                    <i class="fas fa-boxes me-1"></i>
                                    Asignar Productos/Servicios

                                    <span class="badge text-bg-primary ms-1">
                                        {{
                                            item.producto_promocions_count ?? 0
                                        }}
                                    </span>
                                </button>

                                <div class="d-flex justify-content-end gap-2">
                                    <button
                                        type="button"
                                        class="btn btn-warning btn-sm"
                                        title="Editar promoción"
                                        @click="
                                            setPromocion(item);
                                            muestra_formulario = true;
                                        "
                                    >
                                        <i class="fas fa-edit"></i>
                                    </button>

                                    <button
                                        type="button"
                                        class="btn btn-danger btn-sm"
                                        title="Eliminar promoción"
                                        @click="eliminarPromocion(item)"
                                    >
                                        <i class="fas fa-trash-alt"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SIN REGISTROS -->
                    <div v-if="listPromociones.length == 0" class="col-12">
                        <div class="alert alert-light border text-center mb-0">
                            No existen promociones registradas.
                        </div>
                    </div>

                    <!-- PAGINACIÓN -->
                    <div class="col-12">
                        <MiPaginacion
                            :pagination-class="'pagination pagination-sm m-0'"
                            :total-data="total_registros"
                            :current-page="currentPage"
                            :per-page="perPage"
                            @updatePage="cambioDePagina"
                        ></MiPaginacion>
                    </div>
                </div>
            </div>
        </div>
        <Formulario
            v-if="muestra_formulario"
            :muestra_formulario="muestra_formulario"
            :form="form"
            @envio-formulario="updateDatatable"
            @cerrar-formulario="muestra_formulario = false"
        ></Formulario>
        <FormularioProductos
            v-if="muestra_productos"
            :muestra_formulario="muestra_productos"
            :form="form"
            @envio-formulario="updateSinLimpiar"
            @cerrar-formulario="muestra_productos = false"
        ></FormularioProductos>
    </Content>
</template>
