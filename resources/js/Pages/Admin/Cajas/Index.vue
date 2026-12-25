<script setup>
import Content from "@/Components/Content.vue";
import MiTableSkeleton from "@/Components/MiTableSkeleton.vue";
import MiTable from "@/Components/MiTable.vue";
import { computed, reactive, ref, watch } from "vue";
import { Head, Link, router, usePage } from "@inertiajs/vue3";
import { useCajas } from "@/composables/cajas/useCajas";
import { ElButton } from "element-plus";
import "element-plus/es/components/button/style/css";
import { ElPagination } from "element-plus";
import "element-plus/es/components/pagination/style/css";
import { ElDialog } from "element-plus";
import "element-plus/es/components/dialog/style/css";
import { ElForm } from "element-plus";
import "element-plus/es/components/form/style/css";
import { ElFormItem } from "element-plus";
import "element-plus/es/components/form-item/style/css";
const { props: props_page } = usePage();

const props = defineProps({
    sucursales: {
        type: Array,
        default: () => [],
    },
    filtros: {
        type: Object,
        default: () => ({}),
    },
});

const { form, setCaja, limpiarCaja } = useCajas();

const miTable = ref(null);
const headers = [
    {
        label: "NRO.",
        key: "id",
        sortable: true,
        width: "4%",
    },
    {
        label: "NOMBRE",
        key: "nombre",
        sortable: true,
    },
    {
        label: "SUCURSAL",
        key: "sucursal.nombre",
        sortable: true,
    },
    {
        label: "ESTADO",
        key: "status",
        sortable: true,
    },
    {
        label: "SESIÓN ACTUAL",
        key: "apertura_activa",
        sortable: true,
    },
    {
        label: "RESPONSABLE",
        key: "apertura_caja.usuario",
        sortable: true,
    },
    {
        label: "ACCIÓN",
        key: "accion",
        fixed: "right",
        width: "4%",
    },
];

const dialogVisible = ref(false);

const filtros = reactive({
    search: props.filtros.search ?? "",
    sucursal_id: props.filtros.sucursal_id ?? "",
    status: props.filtros.status ?? "",
    length: props.filtros.length ?? 10,
});

const tituloDialogo = computed(() =>
    form.id ? "Actualizar caja" : "Registrar caja",
);

let temporizador = null;

watch(
    filtros,
    () => {
        clearTimeout(temporizador);

        temporizador = setTimeout(() => {
            router.get(route("cajas.index"), filtros, {
                preserveState: true,
                preserveScroll: true,
                replace: true,
            });
        }, 350);
    },
    { deep: true },
);

const abrirCrear = () => {
    limpiarCaja();
    dialogVisible.value = true;
};

const abrirEditar = (caja) => {
    setCaja(caja);
    dialogVisible.value = true;
};

const guardar = () => {
    if (form.id) {
        form.put(route("cajas.update", form.id), {
            preserveScroll: true,
            onSuccess: () => {
                dialogVisible.value = false;
                limpiarCaja();
                updateDatatable();
            },
        });
    } else {
        form.post(route("cajas.store"), {
            preserveScroll: true,
            onSuccess: () => {
                dialogVisible.value = false;
                limpiarCaja();
                updateDatatable();
            },
        });
    }
};

const estadoCaja = (caja) => {
    return caja.apertura_activa ? "Ocupada" : "Disponible";
};

const updateDatatable = async () => {
    if (miTable.value) {
        await miTable.value.cargarDatos();
        limpiarCaja();
        // muestra_formulario.value = false;
    }
};

const eliminarCaja = (item) => {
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
            let respuesta = await axiosDelete(route("cajas.destroy", item.id));
            if (respuesta && respuesta.sw) {
                updateDatatable();
            }
        }
    });
};

const tablaLista = ref(false);
const tablaError = ref(false);

function tablaPreparada() {
    tablaLista.value = true;
    tablaError.value = false;
}

function tablaConError() {
    tablaError.value = true;
}
</script>

<template>
    <Head title="Cajas"></Head>
    <Content>
        <template #header>
            <div class="row">
                <div class="col-sm-6">
                    <h3 class="m-0"><i class="fa fa-list"></i> Cajas</h3>
                    <small class="text-muted">
                        Registro y configuración de cajas por sucursal
                    </small>
                </div>
                <!-- /.col -->
                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <Link :href="route('inicio')">Inicio</Link>
                        </li>
                        <li class="breadcrumb-item active">Cajas</li>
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
                                    'cajas.create',
                                )
                            "
                            type="button"
                            class="btn btn-primary text-sm"
                            @click="abrirCrear"
                        >
                            <i class="fa fa-plus"></i> Nueva Caja
                        </button>
                    </div>
                    <div class="col-md-12 my-1">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Buscar</label>
                                <el-input
                                    v-model="filtros.search"
                                    placeholder="Nombre o descripción"
                                    clearable
                                />
                            </div>

                            <div class="col-md-3">
                                <label class="form-label">Sucursal</label>
                                <el-select
                                    v-model="filtros.sucursal_id"
                                    placeholder="Todas las sucursales"
                                    filterable
                                    clearable
                                    class="w-100"
                                >
                                    <el-option
                                        v-for="sucursal in sucursales"
                                        :key="sucursal.id"
                                        :label="sucursal.nombre"
                                        :value="sucursal.id"
                                    />
                                </el-select>
                            </div>

                            <div class="col-md-3">
                                <label class="form-label">Estado</label>
                                <el-select
                                    v-model="filtros.status"
                                    placeholder="Todos"
                                    clearable
                                    class="w-100"
                                >
                                    <el-option label="Activas" :value="1" />
                                    <el-option label="Inactivas" :value="0" />
                                </el-select>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="row">
                    <div class="col-12">
                        <div
                            v-if="!tablaLista && !tablaError"
                            class="table-loading-overlay"
                        >
                            <MiTableSkeleton
                                theme="light"
                                responsive
                                responsive-breakpoint="900px"
                                :rows="8"
                                :columns="headers.length || 5"
                                :show-toolbar="true"
                                :show-pagination="true"
                            />
                        </div>

                        <div v-if="tablaError" class="table-error-message">
                            No se pudieron cargar los registros.
                        </div>
                        <MiTable
                            v-show="tablaLista"
                            :tableClass="'bg-white mitabla'"
                            ref="miTable"
                            :cols="headers"
                            :api="true"
                            :url="route('cajas.paginado')"
                            :numPages="5"
                            :multiSearch="filtros"
                            :syncOrderBy="'id'"
                            :syncOrderAsc="'DESC'"
                            table-responsive
                            :header-class="'bg__primary'"
                            fixed-header
                            @ready="tablaPreparada"
                            @load-error="tablaConError"
                        >
                            <template #nombre="{ item }">
                                <div class="text-xs fw-bold">
                                    {{ item.nombre }}
                                </div>
                                <div class="text-muted text-xxs">
                                    {{ item.descripcion ?? "Sin descripción" }}
                                </div>
                            </template>
                            <template #status="{ item }">
                                <span
                                    class="badge text-xs"
                                    :class="[
                                        item.status
                                            ? 'bgActivo'
                                            : 'bgPrecargado',
                                    ]"
                                    >{{
                                        item.status == 1 ? "ACTIVA" : "INACTIVA"
                                    }}</span
                                >
                            </template>
                            <template #apertura_activa="{ item }">
                                <span
                                    class="badge text-xs"
                                    :class="[
                                        item.apertura_activa
                                            ? 'text-bg-warning'
                                            : 'text-bg-light text-dark',
                                    ]"
                                    >{{ estadoCaja(item) }}</span
                                >
                            </template>
                            <template #[`apertura_caja.usuario`]="{ item }">
                                <span>{{
                                    item.apertura_activa?.usuario?.full_name ??
                                    "—"
                                }}</span>
                            </template>

                            <template #accion="{ item }">
                                <template
                                    v-if="
                                        props_page.auth?.user.permisos == '*' ||
                                        props_page.auth?.user.permisos.includes(
                                            'cajas.edit',
                                        )
                                    "
                                >
                                    <el-tooltip
                                        class="box-item"
                                        effect="dark"
                                        content="Editar"
                                        placement="left-start"
                                    >
                                        <button
                                            class="btn btn-warning"
                                            @click="abrirEditar(item)"
                                        >
                                            <i class="fa fa-pen"></i></button
                                    ></el-tooltip>
                                </template>

                                <template
                                    v-if="
                                        props_page.auth?.user.permisos == '*' ||
                                        props_page.auth?.user.permisos.includes(
                                            'cajas.destroy',
                                        )
                                    "
                                >
                                    <el-tooltip
                                        class="box-item"
                                        effect="dark"
                                        content="Eliminar"
                                        placement="left-start"
                                    >
                                        <button
                                            class="btn btn-danger"
                                            @click="eliminarCaja(item)"
                                        >
                                            <i
                                                class="fa fa-trash-alt"
                                            ></i></button
                                    ></el-tooltip>
                                </template>
                            </template>
                        </MiTable>
                    </div>
                </div>
            </div>
        </div>

        <!-- Formulario -->
        <el-dialog
            v-model="dialogVisible"
            :title="tituloDialogo"
            width="520px"
            destroy-on-close
            @closed="limpiarCaja"
        >
            <el-form label-position="top">
                <el-form-item label="Sucursal" :error="form.errors.sucursal_id">
                    <el-select
                        v-model="form.sucursal_id"
                        placeholder="Seleccione una sucursal"
                        class="w-100"
                    >
                        <el-option
                            v-for="sucursal in sucursales"
                            :key="sucursal.id"
                            :label="sucursal.nombre"
                            :value="sucursal.id"
                        />
                    </el-select>
                </el-form-item>

                <el-form-item
                    label="Nombre de caja"
                    :error="form.errors.nombre"
                >
                    <el-input
                        v-model="form.nombre"
                        placeholder="Ej. Caja principal"
                        maxlength="100"
                        show-word-limit
                    />
                </el-form-item>

                <el-form-item
                    label="Descripción"
                    :error="form.errors.descripcion"
                >
                    <el-input
                        v-model="form.descripcion"
                        type="textarea"
                        :rows="3"
                        placeholder="Descripción opcional"
                    />
                </el-form-item>

                <el-form-item
                    v-if="form.id"
                    label="Estado"
                    :error="form.errors.status"
                >
                    <el-switch
                        v-model="form.status"
                        :active-value="1"
                        :inactive-value="0"
                        active-text="Activa"
                        inactive-text="Inactiva"
                    />
                </el-form-item>
            </el-form>

            <template #footer>
                <el-button @click="dialogVisible = false"> Cancelar </el-button>

                <el-button
                    type="primary"
                    :loading="form.processing"
                    @click="guardar"
                >
                    Guardar
                </el-button>
            </template>
        </el-dialog>
    </Content>
</template>
