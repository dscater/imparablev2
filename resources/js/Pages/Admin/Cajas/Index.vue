<script setup>
import { computed, reactive, ref, watch } from "vue";
import { router } from "@inertiajs/vue3";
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

const props = defineProps({
    cajas: {
        type: Object,
        required: true,
    },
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
            },
        });
    } else {
        form.post(route("cajas.store"), {
            preserveScroll: true,
            onSuccess: () => {
                dialogVisible.value = false;
                limpiarCaja();
            },
        });
    }
};

const cambiarPagina = (pagina) => {
    router.get(
        route("cajas.index"),
        { ...filtros, page: pagina },
        {
            preserveState: true,
            preserveScroll: true,
        },
    );
};

const estadoCaja = (caja) => {
    return caja.apertura_activa ? "Ocupada" : "Disponible";
};
</script>

<template>
    <div class="container-fluid">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
                <h4 class="mb-1">Administración de cajas</h4>
                <small class="text-muted">
                    Registro y configuración de cajas por sucursal
                </small>
            </div>

            <el-button type="primary" @click="abrirCrear">
                <i class="bi bi-plus-lg me-1"></i>
                Nueva caja
            </el-button>
        </div>

        <!-- Filtros -->
        <div class="card mb-3">
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-4">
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

                    <div class="col-md-2">
                        <label class="form-label">Registros</label>
                        <el-select v-model="filtros.length" class="w-100">
                            <el-option label="10" :value="10" />
                            <el-option label="25" :value="25" />
                            <el-option label="50" :value="50" />
                        </el-select>
                    </div>
                </div>
            </div>
        </div>

        <!-- Tabla -->
        <div class="card">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-3">#</th>
                                <th>Caja</th>
                                <th>Sucursal</th>
                                <th>Estado</th>
                                <th>Sesión actual</th>
                                <th>Responsable</th>
                                <th class="text-end pe-3">Acciones</th>
                            </tr>
                        </thead>

                        <tbody>
                            <tr
                                v-for="(caja, index) in cajas.data"
                                :key="caja.id"
                            >
                                <td class="ps-3">
                                    {{ cajas.from + index }}
                                </td>

                                <td>
                                    <div class="fw-semibold">
                                        {{ caja.nombre }}
                                    </div>
                                    <small class="text-muted">
                                        {{
                                            caja.descripcion ||
                                            "Sin descripción"
                                        }}
                                    </small>
                                </td>

                                <td>
                                    {{
                                        caja.sucursal?.nombre ?? "Sin sucursal"
                                    }}
                                </td>

                                <td>
                                    <span
                                        class="badge"
                                        :class="
                                            caja.status
                                                ? 'text-bg-success'
                                                : 'text-bg-secondary'
                                        "
                                    >
                                        {{
                                            caja.status ? "Activa" : "Inactiva"
                                        }}
                                    </span>
                                </td>

                                <td>
                                    <span
                                        class="badge"
                                        :class="
                                            caja.apertura_activa
                                                ? 'text-bg-warning'
                                                : 'text-bg-light text-dark'
                                        "
                                    >
                                        {{ estadoCaja(caja) }}
                                    </span>
                                </td>

                                <td>
                                    {{
                                        caja.apertura_activa?.usuario?.name ??
                                        "—"
                                    }}
                                </td>

                                <td class="text-end pe-3">
                                    <el-button
                                        size="small"
                                        type="primary"
                                        plain
                                        @click="abrirEditar(caja)"
                                    >
                                        Editar
                                    </el-button>
                                </td>
                            </tr>

                            <tr v-if="!cajas.data.length">
                                <td
                                    colspan="7"
                                    class="text-center py-4 text-muted"
                                >
                                    No se encontraron cajas registradas.
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Paginación -->
            <div
                class="card-footer d-flex justify-content-between align-items-center"
            >
                <small class="text-muted">
                    Mostrando {{ cajas.from ?? 0 }} - {{ cajas.to ?? 0 }} de
                    {{ cajas.total }} registros
                </small>

                <el-pagination
                    background
                    layout="prev, pager, next"
                    :total="cajas.total"
                    :page-size="cajas.per_page"
                    :current-page="cajas.current_page"
                    @current-change="cambiarPagina"
                />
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
    </div>
</template>
