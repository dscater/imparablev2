```vue
<script setup>
import { onMounted, onUnmounted, ref, reactive } from "vue";
import { router, Link } from "@inertiajs/vue3";
import ItemMenu from "@/Components/ItemMenu.vue";
import { useSideBar } from "@/composables/useSidebar.js";
import { useAuthStore } from "@/stores/authStore";
import { useConfiguracionStore } from "@/stores/configuracion/configuracionStore";

const { closeSidebar } = useSideBar();
const configuracionStore = useConfiguracionStore();
const authStore = useAuthStore();

const props = defineProps({
    usuario: {
        type: Object,
        required: true,
    },
    permisos: {
        type: [Array, String],
        required: true,
    },
});

const route_current = ref("");

// =====================================================
// 1. VENTAS Y SERVICIOS
// =====================================================

const menuVentas = [
    {
        label: "Nueva Venta",
        route: "ventas.create",
        icon: "fa fa-cart-plus",
    },
    {
        label: "Ventas",
        route: "ventas.index",
        icon: "fa fa-receipt",
        active: ["ventas.index", "ventas.edit"],
    },
    {
        label: "Inscripciones",
        route: "inscripcions.index",
        icon: "fa fa-id-card",
    },
    {
        label: "Cliente Servicio",
        route: "cliente_servicios.index",
        icon: "fa fa-concierge-bell",
    },
    {
        label: "Control de Asistencia",
        route: "asistencia.index",
        icon: "fa fa-qrcode",
        blank: true,
    },
];

const menuProformas = [
    {
        label: "Lista de Proformas",
        route: "proformas.index",
    },
    {
        label: "Nueva Proforma",
        route: "proformas.create",
    },
];

const rutasProformas = [
    "proformas.index",
    "proformas.create",
    "proformas.edit",
];

// =====================================================
// 2. CAJAS Y FINANZAS
// =====================================================

const menuFinanzas = [
    {
        label: "Operación de Cajas",
        route: "operacion_cajas.index",
        icon: "fa fa-cash-register",
        active: ["operacion_cajas.index", "operacion_cajas.edit"],
    },
];

const menuMovimientoCajas = [
    {
        label: "Lista de Movimientos",
        route: "movimiento_cajas.index",
    },
    {
        label: "Registrar Movimiento",
        route: "movimiento_cajas.create",
    },
    {
        label: "Cobro de Créditos",
        route: "ventas.cobros",
    },
    {
        label: "Pago de Compras",
        route: "ingreso_productos.pagos",
    },
];

const rutasMovimientoCajas = [
    "movimiento_cajas.index",
    "movimiento_cajas.create",
    "ingreso_productos.pagos",
    "ventas.cobros",
];

// =====================================================
// 3. INVENTARIO
// =====================================================

const menuInventario = [
    {
        label: "Notificaciones",
        route: "notificacion_users.index",
        icon: "fa fa-bell",
        active: ["notificacion_users.index", "notificacion_users.show"],
    },
    {
        label: "Orden de Compra",
        route: "ingreso_productos.create",
        permission: "ingresos.create",
        icon: "fa fa-file-invoice",
    },
    {
        label: "Movimiento Diario",
        route: "kardex_productos.index",
        permission: "kardex_productos.index",
        icon: "fa fa-table",
    },
    {
        label: "Recepción de Compras",
        route: "ingreso_productos.verificacion_ingresos",
        permission: "ingresos.verificacion_ingresos",
        icon: "fa fa-clipboard-check",
        active: [
            "ingreso_productos.verificacion_ingresos",
            "ingreso_productos.verificacion_create",
            "ingreso_productos.verificacion_edit",
        ],
    },
    {
        label: "Recepción de Faltantes",
        route: "ingreso_productos.faltantes_ingresos",
        permission: "ingreso_productos.faltantes_ingresos",
        icon: "fa fa-exclamation-triangle",
        active: [
            "ingreso_productos.faltantes_ingresos",
            "ingreso_productos.faltantes_create",
            "ingreso_productos.faltantes_edit",
        ],
    },
    {
        label: "Traspasos de Productos",
        route: "traspasos.index",
        icon: "fa fa-exchange-alt",
        active: ["traspasos.index", "traspasos.create", "traspasos.edit"],
    },
    {
        label: "Stock de Inventario",
        route: "producto_sucursals.index",
        icon: "fa fa-warehouse",
    },
    {
        label: "Historial de Compras",
        route: "ingreso_productos.index",
        icon: "fa fa-history",
    },
    {
        label: "Salida de Productos",
        route: "salida_productos.create",
        icon: "fa fa-dolly",
    },
    {
        label: "Historial de Salidas",
        route: "salida_productos.index",
        icon: "fa fa-clipboard-list",
    },
];

const permisosInventario = [
    "notificacion_users.index",
    "producto_sucursals.index",
    "ingreso_productos.index",
    "ingreso_productos.create",
    "ingresos.create",
    "ingresos.verificacion_ingresos",
    "ingreso_productos.verificacion_ingresos",
    "ingreso_productos.faltantes_ingresos",
    "ingreso_productos.faltantes_create",
    "ingreso_productos.faltantes_edit",
    "salida_productos.index",
    "salida_productos.create",
    "traspasos.index",
];

const rutasInventario = [
    "notificacion_users.index",
    "notificacion_users.show",
    "producto_sucursals.index",
    "ingreso_productos.index",
    "ingreso_productos.create",
    "ingreso_productos.edit",
    "ingreso_productos.verificacion_ingresos",
    "ingreso_productos.verificacion_create",
    "ingreso_productos.verificacion_edit",
    "ingreso_productos.faltantes_ingresos",
    "ingreso_productos.faltantes_create",
    "ingreso_productos.faltantes_edit",
    "salida_productos.index",
    "salida_productos.create",
    "salida_productos.edit",
    "traspasos.index",
    "traspasos.create",
    "traspasos.edit",
];

// =====================================================
// 4. TERCEROS
// =====================================================

const menuTerceros = [
    {
        label: "Clientes",
        route: "clientes.index",
        icon: "fa fa-users",
        active: ["clientes.index", "cliente_productos.index"],
    },
    {
        label: "Proveedores",
        route: "proveedors.index",
        icon: "fa fa-truck",
    },
];

// =====================================================
// 5. CATÁLOGOS
// =====================================================

// Productos y servicios
const menuProductos = [
    {
        label: "Lista de Productos",
        route: "productos.index",
        active: ["productos.index", "productos.create", "productos.edit"],
    },
    {
        label: "Categorías",
        route: "categorias.index",
    },
    {
        label: "Marcas",
        route: "marcas.index",
    },
    {
        label: "Unidades de Medida",
        route: "unidad_medidas.index",
    },
];

const permisosProductos = [
    "productos.index",
    "productos.create",
    "productos.edit",
    "categorias.index",
    "marcas.index",
    "unidad_medidas.index",
];

const rutasProductos = [
    "productos.index",
    "productos.create",
    "productos.edit",
    "categorias.index",
    "marcas.index",
    "unidad_medidas.index",
];

// Otros catálogos
const menuCatalogos = [
    {
        label: "Cajas",
        route: "cajas.index",
        icon: "fa fa-cash-register",
    },
    {
        label: "Sucursales",
        route: "sucursals.index",
        icon: "fa fa-building",
    },
    {
        label: "Promociones y Descuentos",
        route: "promocions.index",
        icon: "fa fa-tags",
    },
    {
        label: "Métodos de Pago",
        route: "metodo_pagos.index",
        icon: "fa fa-credit-card",
    },
    {
        label: "Tipos de Ingresos",
        route: "tipo_ingresos.index",
        icon: "fa fa-sign-in-alt",
    },
    {
        label: "Tipos de Salidas",
        route: "tipo_salidas.index",
        icon: "fa fa-sign-out-alt",
    },
];

// =====================================================
// 6. REPORTES
// =====================================================

const reportGroups = [
    {
        key: "reportes_ventas",
        label: "Ventas",
        icon: "fa fa-shopping-cart",
        routes: [
            {
                label: "Listado de Ventas",
                route: "reportes.ventas",
            },
            {
                label: "Ventas Detalles",
                route: "reportes.venta_detalles",
            },
            {
                label: "Ventas a Crédito",
                route: "reportes.ventas_creditos",
            },
            {
                label: "Listado de Proformas",
                route: "reportes.proformas",
            },
        ],
    },
    {
        key: "reportes_compras",
        label: "Compras",
        icon: "fa fa-truck",
        routes: [
            {
                label: "Órdenes de Compra",
                route: "reportes.orden_compras",
            },
            {
                label: "Recepción de Compras",
                route: "reportes.recepcions",
            },
            {
                label: "Recepción de Faltantes",
                route: "reportes.faltantes",
            },
            {
                label: "Pago de Compras",
                route: "reportes.pago_compras",
            },
            {
                label: "Compras a Crédito",
                route: "reportes.compras_credito",
            },
        ],
    },
    {
        key: "reportes_inventario",
        label: "Inventario",
        icon: "fa fa-boxes",
        routes: [
            {
                label: "Stock de Productos",
                route: "reportes.stock_productos",
            },
            {
                label: "Kardex de Productos",
                route: "reportes.kardex_productos",
            },
            {
                label: "Ingreso Bruto por Productos",
                route: "reportes.ingreso_bruto_productos",
            },
            {
                label: "Salida de Productos",
                route: "reportes.salida_productos",
            },
        ],
    },
    {
        key: "reportes_cajas",
        label: "Cajas y Finanzas",
        icon: "fa fa-wallet",
        routes: [
            {
                label: "Movimiento de Cajas",
                route: "reportes.movimiento_cajas",
            },
            {
                label: "Cobro de Créditos",
                route: "reportes.cobro_creditos",
            },
        ],
    },
    {
        key: "reportes_registros",
        label: "Registros",
        icon: "fa fa-address-book",
        routes: [
            {
                label: "Lista de Productos",
                route: "reportes.productos",
            },
            {
                label: "Lista de Clientes",
                route: "reportes.clientes",
            },
            {
                label: "Lista de Proveedores",
                route: "reportes.proveedors",
            },
            {
                label: "Lista de Usuarios",
                route: "reportes.usuarios",
            },
        ],
    },
];

// =====================================================
// 7. ADMINISTRACIÓN
// =====================================================

const menuUsuarios = [
    {
        label: "Lista de Usuarios",
        route: "usuarios.index",
    },
    {
        label: "Roles y Permisos",
        route: "roles.index",
        permission: "roles.index",
        active: ["roles.index", "roles.edit"],
    },
];

const permisosUsuarios = ["usuarios.index", "roles.index", "roles.edit"];

const rutasUsuarios = ["usuarios.index", "roles.index", "roles.edit"];

const menuAdministracion = [
    {
        label: "Configuración del Sistema",
        route: "configuracions.index",
        icon: "fa fa-cogs",
    },
];

// =====================================================
// ESTADO DE LOS MENÚS
// =====================================================

const openMenus = reactive({
    proformas: false,
    movimiento_cajas: false,
    inventario: false,
    productos: false,
    usuarios: false,
    reportes: false,

    reportes_ventas: false,
    reportes_compras: false,
    reportes_inventario: false,
    reportes_cajas: false,
    reportes_registros: false,
});

// =====================================================
// FUNCIONES DE PERMISOS
// =====================================================

const tienePermiso = (permiso) => {
    if (props.permisos === "*") {
        return true;
    }

    return props.permisos?.includes(permiso) ?? false;
};

const tieneAlguno = (permisos) => {
    return permisos.some((permiso) => tienePermiso(permiso));
};

const tienePermisosGrupo = (grupo) => {
    return grupo.routes.some((item) => tienePermiso(item.route));
};

const itemVisible = (item) => {
    return tienePermiso(item.permission ?? item.route);
};

// =====================================================
// FUNCIONES DE NAVEGACIÓN
// =====================================================

const rutaActiva = (rutas) => {
    return rutas.includes(route_current.value);
};

const grupoActivo = (grupo) => {
    return grupo.routes.some((item) => item.route === route_current.value);
};

const toggleSubMenu = (menu) => {
    openMenus[menu] = !openMenus[menu];
};

// =====================================================
// SINCRONIZACIÓN AUTOMÁTICA DE MENÚS
// =====================================================

const sincronizarMenus = () => {
    Object.keys(openMenus).forEach((key) => {
        openMenus[key] = false;
    });

    const ruta = route_current.value;

    if (rutaActiva(rutasProformas)) {
        openMenus.proformas = true;
    }

    if (rutaActiva(rutasMovimientoCajas)) {
        openMenus.movimiento_cajas = true;
    }

    if (rutaActiva(rutasInventario)) {
        openMenus.inventario = true;
    }

    if (rutaActiva(rutasProductos)) {
        openMenus.productos = true;
    }

    if (rutaActiva(rutasUsuarios)) {
        openMenus.usuarios = true;
    }

    // Abrir automáticamente el grupo de reportes correspondiente.
    const grupo = reportGroups.find((item) => grupoActivo(item));

    if (grupo) {
        openMenus.reportes = true;
        openMenus[grupo.key] = true;
    }
};

// =====================================================
// NAVEGACIÓN INERTIA
// =====================================================

const removeNavigateListener = router.on("navigate", () => {
    route_current.value = route().current();

    sincronizarMenus();
    closeSidebar();
});

onMounted(() => {
    route_current.value = route().current();
    sincronizarMenus();
});

onUnmounted(() => {
    removeNavigateListener();
});

// =====================================================
// CERRAR SESIÓN
// =====================================================

const salir = () => {
    authStore.salir();
};
</script>

<template>
    <aside class="app-sidebar shadow bgWhite">
        <!-- LOGOTIPO -->
        <div class="sidebar-brand bg1">
            <a
                :href="route('inicio')"
                class="brand-link d-flex justify-content-center align-items-center py-0"
            >
                <img
                    :src="configuracionStore.oConfiguracion.url_logo"
                    alt="Logo"
                    class="rounded-circle"
                    style="max-height: 51px"
                />

                <span class="brand-text font-weight-600 ml-1 text-white">
                    {{ configuracionStore.oConfiguracion.nombre_sistema }}
                </span>
            </a>
        </div>

        <div class="sidebar-wrapper">
            <!-- USUARIO -->
            <div class="user-panel mt-3 pb-2 d-flex border-bottom">
                <div class="image">
                    <img
                        :src="usuario?.url_foto"
                        class="rounded-circle elevation-2 user-image"
                        alt="User Image"
                    />
                </div>

                <div class="info">
                    <Link
                        :href="route('profile.edit')"
                        class="d-block text-decoration-none"
                    >
                        <div class="nombre">
                            {{ usuario?.nombre }}
                            {{ usuario?.paterno }}
                            {{ usuario?.materno }}
                        </div>

                        <div class="tipo">
                            {{ usuario?.role?.nombre }}
                        </div>
                    </Link>
                </div>
            </div>

            <!-- NAVEGACIÓN -->
            <nav class="mt-2">
                <ul
                    class="nav sidebar-menu flex-column"
                    data-lte-toggle="treeview"
                    role="navigation"
                    aria-label="Main navigation"
                    data-accordion="false"
                    id="navigation"
                >
                    <!-- INICIO -->
                    <ItemMenu label="Inicio" ruta="inicio" icon="fa fa-home" />

                    <!-- ====================================== -->
                    <!-- 1. VENTAS Y SERVICIOS -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="
                            tieneAlguno([
                                ...menuVentas.map((item) => item.route),
                                ...rutasProformas,
                            ])
                        "
                    >
                        VENTAS Y SERVICIOS
                    </li>

                    <template v-for="item in menuVentas" :key="item.route">
                        <ItemMenu
                            v-if="tienePermiso(item.route)"
                            :label="item.label"
                            :ruta="item.route"
                            :icon="item.icon"
                            :array-ruta-class-active="item.active"
                            :blank="item.blank"
                        />
                    </template>

                    <!-- PROFORMAS -->
                    <li
                        class="nav-item"
                        v-if="tieneAlguno(rutasProformas)"
                        :class="{ 'menu-open': openMenus.proformas }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    rutaActiva(rutasProformas),
                            }"
                            @click.prevent="toggleSubMenu('proformas')"
                        >
                            <i class="nav-icon fa fa-file-alt"></i>

                            <p>
                                Proformas
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Proformas"
                            :style="{
                                maxHeight: openMenus.proformas
                                    ? '500px'
                                    : '0px',
                            }"
                        >
                            <template
                                v-for="item in menuProformas"
                                :key="item.route"
                            >
                                <ItemMenu
                                    v-if="tienePermiso(item.route)"
                                    :label="item.label"
                                    :ruta="item.route"
                                    :icon="'fa fa-angle-right'"
                                />
                            </template>
                        </ul>
                    </li>

                    <!-- ====================================== -->
                    <!-- 2. CAJAS Y FINANZAS -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="
                            tieneAlguno([
                                ...menuFinanzas.map((item) => item.route),
                                ...rutasMovimientoCajas,
                            ])
                        "
                    >
                        CAJAS Y FINANZAS
                    </li>

                    <template v-for="item in menuFinanzas" :key="item.route">
                        <ItemMenu
                            v-if="tienePermiso(item.route)"
                            :label="item.label"
                            :ruta="item.route"
                            :icon="item.icon"
                            :array-ruta-class-active="item.active"
                        />
                    </template>

                    <!-- MOVIMIENTO DE CAJAS -->
                    <li
                        class="nav-item"
                        v-if="tieneAlguno(rutasMovimientoCajas)"
                        :class="{
                            'menu-open': openMenus.movimiento_cajas,
                        }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    rutaActiva(rutasMovimientoCajas),
                            }"
                            @click.prevent="toggleSubMenu('movimiento_cajas')"
                        >
                            <i class="nav-icon fa fa-exchange-alt"></i>

                            <p>
                                Movimiento de Cajas
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Movimiento de Cajas"
                            :style="{
                                maxHeight: openMenus.movimiento_cajas
                                    ? '500px'
                                    : '0px',
                            }"
                        >
                            <template
                                v-for="item in menuMovimientoCajas"
                                :key="item.route"
                            >
                                <ItemMenu
                                    v-if="tienePermiso(item.route)"
                                    :label="item.label"
                                    :ruta="item.route"
                                    :icon="'fa fa-angle-right'"
                                />
                            </template>
                        </ul>
                    </li>

                    <!-- ====================================== -->
                    <!-- 3. INVENTARIO -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="tieneAlguno(permisosInventario)"
                    >
                        INVENTARIO
                    </li>

                    <li
                        class="nav-item"
                        v-if="tieneAlguno(permisosInventario)"
                        :class="{
                            'menu-open': openMenus.inventario,
                        }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    rutaActiva(rutasInventario),
                            }"
                            @click.prevent="toggleSubMenu('inventario')"
                        >
                            <i class="nav-icon fa fa-boxes"></i>

                            <p>
                                Gestión de Inventario
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Inventario"
                            :style="{
                                maxHeight: openMenus.inventario
                                    ? '1000px'
                                    : '0px',
                            }"
                        >
                            <template
                                v-for="item in menuInventario"
                                :key="item.route"
                            >
                                <ItemMenu
                                    v-if="itemVisible(item)"
                                    :label="item.label"
                                    :ruta="item.route"
                                    :array-ruta-class-active="item.active"
                                    :icon="'fa fa-angle-right'"
                                />
                            </template>
                        </ul>
                    </li>

                    <!-- ====================================== -->
                    <!-- 4. TERCEROS -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="
                            tieneAlguno(menuTerceros.map((item) => item.route))
                        "
                    >
                        TERCEROS
                    </li>

                    <template v-for="item in menuTerceros" :key="item.route">
                        <ItemMenu
                            v-if="tienePermiso(item.route)"
                            :label="item.label"
                            :ruta="item.route"
                            :icon="item.icon"
                            :array-ruta-class-active="item.active"
                        />
                    </template>

                    <!-- ====================================== -->
                    <!-- 5. CATÁLOGOS -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="
                            tieneAlguno([
                                ...permisosProductos,
                                ...menuCatalogos.map((item) => item.route),
                            ])
                        "
                    >
                        CATÁLOGOS
                    </li>

                    <!-- PRODUCTOS Y SERVICIOS -->
                    <li
                        class="nav-item"
                        v-if="tieneAlguno(permisosProductos)"
                        :class="{
                            'menu-open': openMenus.productos,
                        }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    rutaActiva(rutasProductos),
                            }"
                            @click.prevent="toggleSubMenu('productos')"
                        >
                            <i class="nav-icon fa fa-box-open"></i>

                            <p>
                                Productos y Servicios
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Productos y Servicios"
                            :style="{
                                maxHeight: openMenus.productos
                                    ? '500px'
                                    : '0px',
                            }"
                        >
                            <template
                                v-for="item in menuProductos"
                                :key="item.route"
                            >
                                <ItemMenu
                                    v-if="tienePermiso(item.route)"
                                    :label="item.label"
                                    :ruta="item.route"
                                    :array-ruta-class-active="item.active"
                                    :icon="'fa fa-angle-right'"
                                />
                            </template>
                        </ul>
                    </li>

                    <!-- OTROS CATÁLOGOS -->
                    <template v-for="item in menuCatalogos" :key="item.route">
                        <ItemMenu
                            v-if="tienePermiso(item.route)"
                            :label="item.label"
                            :ruta="item.route"
                            :icon="item.icon"
                        />
                    </template>

                    <!-- ====================================== -->
                    <!-- 6. REPORTES -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="reportGroups.some(tienePermisosGrupo)"
                    >
                        REPORTES
                    </li>

                    <li
                        class="nav-item"
                        v-if="reportGroups.some(tienePermisosGrupo)"
                        :class="{
                            'menu-open': openMenus.reportes,
                        }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    reportGroups.some(grupoActivo),
                            }"
                            @click.prevent="toggleSubMenu('reportes')"
                        >
                            <i class="nav-icon fa fa-chart-bar"></i>

                            <p>
                                Reportes
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Reportes"
                            :style="{
                                maxHeight: openMenus.reportes
                                    ? '2000px'
                                    : '0px',
                            }"
                        >
                            <template
                                v-for="grupo in reportGroups"
                                :key="grupo.key"
                            >
                                <li
                                    v-if="tienePermisosGrupo(grupo)"
                                    class="nav-item"
                                    :class="{
                                        'menu-open': openMenus[grupo.key],
                                    }"
                                >
                                    <a
                                        href="#"
                                        class="nav-link"
                                        :class="{
                                            'active menu-is-opening menu-open':
                                                grupoActivo(grupo),
                                        }"
                                        @click.prevent="
                                            toggleSubMenu(grupo.key)
                                        "
                                    >
                                        <i
                                            class="nav-icon"
                                            :class="grupo.icon"
                                        ></i>

                                        <p>
                                            {{ grupo.label }}
                                            <i
                                                class="nav-arrow fa fa-chevron-right"
                                            ></i>
                                        </p>
                                    </a>

                                    <ul
                                        class="nav nav-treeview"
                                        role="navigation"
                                        :aria-label="grupo.label"
                                        :style="{
                                            maxHeight: openMenus[grupo.key]
                                                ? grupo.routes.length * 45 +
                                                  'px'
                                                : '0px',
                                        }"
                                    >
                                        <template
                                            v-for="item in grupo.routes"
                                            :key="item.route"
                                        >
                                            <ItemMenu
                                                v-if="tienePermiso(item.route)"
                                                :label="item.label"
                                                :ruta="item.route"
                                                :icon="'fa fa-angle-right'"
                                            />
                                        </template>
                                    </ul>
                                </li>
                            </template>
                        </ul>
                    </li>

                    <!-- ====================================== -->
                    <!-- 7. ADMINISTRACIÓN -->
                    <!-- ====================================== -->

                    <li
                        class="nav-header font-weight-bold"
                        v-if="
                            tieneAlguno([
                                ...permisosUsuarios,
                                ...menuAdministracion.map((item) => item.route),
                            ])
                        "
                    >
                        ADMINISTRACIÓN
                    </li>

                    <!-- USUARIOS Y PERMISOS -->
                    <li
                        class="nav-item"
                        v-if="tieneAlguno(permisosUsuarios)"
                        :class="{
                            'menu-open': openMenus.usuarios,
                        }"
                    >
                        <a
                            href="#"
                            class="nav-link"
                            :class="{
                                'active menu-is-opening menu-open':
                                    rutaActiva(rutasUsuarios),
                            }"
                            @click.prevent="toggleSubMenu('usuarios')"
                        >
                            <i class="nav-icon fa fa-user-shield"></i>

                            <p>
                                Usuarios y Permisos
                                <i class="nav-arrow fa fa-chevron-right"></i>
                            </p>
                        </a>

                        <ul
                            class="nav nav-treeview"
                            role="navigation"
                            aria-label="Usuarios y Permisos"
                            :style="{
                                maxHeight: openMenus.usuarios ? '500px' : '0px',
                            }"
                        >
                            <template
                                v-for="item in menuUsuarios"
                                :key="item.route"
                            >
                                <ItemMenu
                                    v-if="itemVisible(item)"
                                    :label="item.label"
                                    :ruta="item.route"
                                    :array-ruta-class-active="item.active"
                                    :icon="'fa fa-angle-right'"
                                />
                            </template>
                        </ul>
                    </li>

                    <!-- CONFIGURACIÓN DEL SISTEMA -->
                    <template
                        v-for="item in menuAdministracion"
                        :key="item.route"
                    >
                        <ItemMenu
                            v-if="tienePermiso(item.route)"
                            :label="item.label"
                            :ruta="item.route"
                            :icon="item.icon"
                        />
                    </template>

                    <!-- ====================================== -->
                    <!-- CERRAR SESIÓN -->
                    <!-- ====================================== -->

                    <li class="nav-item">
                        <a href="#" class="nav-link" @click.prevent="salir()">
                            <i class="nav-icon fa fa-power-off"></i>
                            <p>Salir</p>
                        </a>
                    </li>
                </ul>
            </nav>
        </div>
    </aside>
</template>

<style scoped></style>
```
