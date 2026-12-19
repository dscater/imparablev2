<script setup>
import Content from "@/Components/Content.vue";
import { Head, Link, router, usePage } from "@inertiajs/vue3";
import { useTraspasos } from "@/composables/traspasos/useTraspasos";
import { ref, onMounted, onUnmounted } from "vue";
import Formulario from "./Formulario.vue";
const { props: props_page } = usePage();

const props = defineProps({
    sucursals: {
        type: Array,
        default: () => [],
    },
});

const { setTraspaso, limpiarTraspaso, form } = useTraspasos();
onMounted(() => {
    document
        .getElementsByTagName("body")[0]
        .classList.add("sidebar-mini", "sidebar-collapse");
});

onUnmounted(() => {
    document
        .getElementsByTagName("body")[0]
        .classList.remove("sidebar-mini", "sidebar-collapse");
});
</script>
<template>
    <Head title="Traspaso de Productos"></Head>
    <Content>
        <template #header>
            <div class="row">
                <div class="col-sm-6">
                    <h3 class="m-0">
                        <i class="fa fa-boxes"></i> Traspaso de Productos
                    </h3>
                </div>
                <!-- /.col -->
                <div class="col-sm-6">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <Link :href="route('inicio')">Inicio</Link>
                        </li>
                        <li class="breadcrumb-item">
                            <Link :href="route('traspasos.index')"
                                >Traspaso de Productos</Link
                            >
                        </li>
                        <li class="breadcrumb-item active">Nuevo</li>
                    </ol>
                </div>
                <!-- /.col -->
            </div>
            <!-- /.row -->
        </template>
        <div class="row">
            <div class="col-md-12">
                <Formulario
                    :form="form"
                    :sucursals="sucursals"
                    @envio-formulario="limpiarTraspaso"
                ></Formulario>
            </div>
        </div>
    </Content>
</template>
