-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 21-12-2026 a las 18:24:43
-- Versión del servidor: 8.0.30
-- Versión de PHP: 8.2.22

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `imparablev2_db`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `apertura_cajas`
--

CREATE TABLE `apertura_cajas` (
  `id` bigint UNSIGNED NOT NULL,
  `caja_id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `user_cierre_id` bigint UNSIGNED DEFAULT NULL,
  `fecha_apertura` date NOT NULL,
  `hora_apertura` time NOT NULL,
  `monto_apertura` decimal(24,2) NOT NULL DEFAULT '0.00',
  `fecha_cierre` date DEFAULT NULL,
  `hora_cierre` time DEFAULT NULL,
  `total_ingresos` decimal(24,2) DEFAULT NULL,
  `total_egresos` decimal(24,2) DEFAULT NULL,
  `monto_sistema` decimal(24,2) DEFAULT NULL,
  `monto_real` decimal(24,2) DEFAULT NULL,
  `diferencia` decimal(24,2) DEFAULT NULL,
  `observacion_apertura` text COLLATE utf8mb4_unicode_ci,
  `observacion_cierre` text COLLATE utf8mb4_unicode_ci,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `caja_abierta_id` bigint UNSIGNED GENERATED ALWAYS AS ((case when (`status` = 1) then `caja_id` else NULL end)) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `apertura_cajas`
--

INSERT INTO `apertura_cajas` (`id`, `caja_id`, `sucursal_id`, `user_id`, `user_cierre_id`, `fecha_apertura`, `hora_apertura`, `monto_apertura`, `fecha_cierre`, `hora_cierre`, `total_ingresos`, `total_egresos`, `monto_sistema`, `monto_real`, `diferencia`, `observacion_apertura`, `observacion_cierre`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 1, '2026-12-20', '17:55:51', 0.00, '2026-12-20', '19:05:29', 278.00, 15.00, 249.00, 249.00, 0.00, NULL, NULL, 0, '2026-12-20 21:55:51', '2026-12-20 23:05:29'),
(2, 1, 1, 1, NULL, '2026-12-20', '19:20:51', 249.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-20 23:20:51', '2026-12-20 23:20:51');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asistencias`
--

CREATE TABLE `asistencias` (
  `id` bigint UNSIGNED NOT NULL,
  `inscripcion_id` bigint UNSIGNED DEFAULT NULL,
  `cliente_servicio_id` bigint UNSIGNED DEFAULT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `observacion` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `asistencias`
--

INSERT INTO `asistencias` (`id`, `inscripcion_id`, `cliente_servicio_id`, `cliente_id`, `sucursal_id`, `fecha`, `hora`, `user_id`, `observacion`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 1, 1, '2026-12-20', '18:58:51', 1, NULL, '2026-12-20 22:58:51', '2026-12-20 22:58:51');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cajas`
--

CREATE TABLE `cajas` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `cajas`
--

INSERT INTO `cajas` (`id`, `sucursal_id`, `nombre`, `descripcion`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 'CAJA PRINCIPAL', NULL, 1, '2026-12-07 14:17:13', '2026-12-07 14:18:21'),
(2, 2, 'CAJA PRINCIPAL', NULL, 1, '2026-12-07 14:17:27', '2026-12-07 14:17:27');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categorias`
--

CREATE TABLE `categorias` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `categorias`
--

INSERT INTO `categorias` (`id`, `nombre`, `created_at`, `updated_at`) VALUES
(1, 'CATEGORIA 1', '2026-11-11 23:05:56', '2026-11-11 23:05:56'),
(2, 'CATEGORIA 2', '2026-11-11 23:06:01', '2026-11-11 23:06:01');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clientes`
--

CREATE TABLE `clientes` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `paterno` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `materno` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ci` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ci_exp` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_nac` date NOT NULL,
  `dir` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fono` varchar(155) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nom_ref` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parentesco_ref` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fono_ref` varchar(155) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `correo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `clientes`
--

INSERT INTO `clientes` (`id`, `nombre`, `paterno`, `materno`, `ci`, `ci_exp`, `fecha_nac`, `dir`, `fono`, `nom_ref`, `parentesco_ref`, `fono_ref`, `correo`, `foto`, `user_id`, `fecha_registro`, `status`, `created_at`, `updated_at`) VALUES
(1, 'JUAN', 'PERES', NULL, '123456', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-20', 1, '2026-12-20 21:56:33', '2026-12-20 21:56:33'),
(2, 'MARIA', 'MAMANI', NULL, '234234', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-20', 1, '2026-12-20 22:09:05', '2026-12-20 22:09:05'),
(3, 'JAVIER', 'GONZALES', NULL, '456456', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-20', 1, '2026-12-20 22:50:39', '2026-12-20 22:50:39');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cliente_servicios`
--

CREATE TABLE `cliente_servicios` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `user_cliente_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `venta_detalle_id` bigint UNSIGNED NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date DEFAULT NULL,
  `indefinido` tinyint(1) NOT NULL DEFAULT '0',
  `sesiones_totales` int UNSIGNED DEFAULT NULL,
  `sesiones_utilizadas` int UNSIGNED NOT NULL DEFAULT '0',
  `estado` int NOT NULL DEFAULT '1',
  `observacion` text COLLATE utf8mb4_unicode_ci,
  `fecha_registro` datetime DEFAULT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cobro_metodos`
--

CREATE TABLE `cobro_metodos` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_cobro_id` bigint UNSIGNED NOT NULL,
  `metodo_pago_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `cobro_metodos`
--

INSERT INTO `cobro_metodos` (`id`, `venta_cobro_id`, `metodo_pago_id`, `monto`, `created_at`, `updated_at`) VALUES
(2, 2, 1, 100.00, '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(4, 4, 1, 50.00, '2026-12-20 22:52:30', '2026-12-20 22:52:30');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `configuracions`
--

CREATE TABLE `configuracions` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre_sistema` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alias` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `razon_social` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nit` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ciudad` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dir` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fono` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `web` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `actividad` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `logo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `configuracions`
--

INSERT INTO `configuracions` (`id`, `nombre_sistema`, `alias`, `razon_social`, `nit`, `ciudad`, `dir`, `fono`, `web`, `actividad`, `correo`, `logo`, `created_at`, `updated_at`) VALUES
(1, 'IMPARABLE V2', 'IMPARABLE', 'IMPARABLE S.A.', '11111111111', 'LA PAZ - BOLIVIA', 'LOS PEDREGALES #223', '2323232 - 7776666', NULL, 'ACTIVIDAD EMPRESA', 'imparable@gmail.com', 'logo.png', '2026-11-10 15:14:24', '2026-11-10 15:14:24');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_promocions`
--

CREATE TABLE `detalle_promocions` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_detalle_id` bigint UNSIGNED NOT NULL,
  `promocion_id` bigint UNSIGNED NOT NULL,
  `porcentaje_monto` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcentaje` double DEFAULT NULL,
  `monto` decimal(24,2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `detalle_promocions`
--

INSERT INTO `detalle_promocions` (`id`, `venta_detalle_id`, `promocion_id`, `porcentaje_monto`, `porcentaje`, `monto`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'PORCENTAJE', 5, NULL, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 2, 3, 'PORCENTAJE', 5, NULL, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(3, 3, 3, 'PORCENTAJE', 5, NULL, '2026-12-20 22:50:52', '2026-12-20 22:50:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `disciplinas`
--

CREATE TABLE `disciplinas` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(700) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `disciplina_plans`
--

CREATE TABLE `disciplina_plans` (
  `id` bigint UNSIGNED NOT NULL,
  `disciplina_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historial_accions`
--

CREATE TABLE `historial_accions` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `accion` varchar(155) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `datos_original` json DEFAULT NULL,
  `datos_nuevo` json DEFAULT NULL,
  `modulo` varchar(155) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `historial_accions`
--

INSERT INTO `historial_accions` (`id`, `user_id`, `accion`, `descripcion`, `datos_original`, `datos_nuevo`, `modulo`, `fecha`, `hora`, `created_at`, `updated_at`) VALUES
(1, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"JUAN\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"PERES\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-20T21:56:33.000000Z\", \"updated_at\": \"2026-12-20T21:56:33.000000Z\", \"fecha_registro\": \"2026-12-20\"}', NULL, 'CLIENTES', '2026-12-20', '17:56:33', '2026-12-20 21:56:33', '2026-12-20 21:56:33'),
(2, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": \"1-123456\", \"correo\": null, \"nombre\": \"JUAN\", \"materno\": \"\", \"paterno\": \"PERES\", \"role_id\": null, \"usuario\": \"JPERES\", \"created_at\": \"2026-12-20T21:56:43.000000Z\", \"updated_at\": \"2026-12-20T21:56:43.000000Z\", \"fecha_registro\": \"2026-12-20\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-20', '17:56:43', '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(3, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 114 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 1, \"hora\": \"17:56:43\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-20\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-20T21:56:43.000000Z\", \"updated_at\": \"2026-12-20T21:56:43.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 114, \"registro_id\": 1, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '17:56:43', '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(4, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 1, \"hora\": \"17:56:43\", \"fecha\": \"2026-12-20\", \"saldo\": \"0.00\", \"total\": \"114.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"114.00\", \"cancelado\": 114, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-20T21:56:43.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-20T21:56:43.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V1\", \"venta_metodos\": [{\"id\": 1, \"monto\": \"114.00\", \"venta_id\": 1, \"created_at\": \"2026-12-20T21:56:43.000000Z\", \"updated_at\": \"2026-12-20T21:56:43.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-20\", \"venta_detalles\": [{\"id\": 1, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 1, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-20T21:56:43.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-20T21:56:43.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-20', '17:56:43', '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(5, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"234234\", \"id\": 2, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"MARIA\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"MAMANI\", \"user_id\": 1, \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-20T22:09:05.000000Z\", \"updated_at\": \"2026-12-20T22:09:05.000000Z\", \"fecha_registro\": \"2026-12-20\"}', NULL, 'CLIENTES', '2026-12-20', '18:09:05', '2026-12-20 22:09:05', '2026-12-20 22:09:05'),
(6, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"234234\", \"id\": 3, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": \"2-234234\", \"correo\": null, \"nombre\": \"MARIA\", \"materno\": \"\", \"paterno\": \"MAMANI\", \"role_id\": null, \"usuario\": \"MMAMANI\", \"created_at\": \"2026-12-20T22:09:25.000000Z\", \"updated_at\": \"2026-12-20T22:09:25.000000Z\", \"fecha_registro\": \"2026-12-20\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-20', '18:09:25', '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(7, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 14 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 2, \"hora\": \"18:09:25\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-20\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-20T22:09:25.000000Z\", \"updated_at\": \"2026-12-20T22:09:25.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 14, \"registro_id\": 2, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '18:09:25', '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(8, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 2, \"hora\": \"18:09:25\", \"fecha\": \"2026-12-20\", \"saldo\": \"100.00\", \"total\": \"114.00\", \"nit_ci\": \"234234 LP\", \"user_id\": 1, \"subtotal\": \"114.00\", \"cancelado\": 14, \"descuento\": \"0\", \"cliente_id\": 2, \"created_at\": \"2026-12-20T22:09:25.000000Z\", \"tipo_venta\": \"CRÉDITO\", \"updated_at\": \"2026-12-20T22:09:25.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V2\", \"venta_metodos\": [{\"id\": 2, \"monto\": \"14.00\", \"venta_id\": 2, \"created_at\": \"2026-12-20T22:09:25.000000Z\", \"updated_at\": \"2026-12-20T22:09:25.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-20\", \"venta_detalles\": [{\"id\": 2, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 2, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-20T22:09:25.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-20T22:09:25.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-20', '18:09:25', '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(9, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 100 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 3, \"hora\": \"18:29:18\", \"tipo\": \"COBRO POR VENTA DE PRODUCTOS\", \"fecha\": \"2026-12-20\", \"modulo\": \"VentaCobro\", \"user_id\": 1, \"created_at\": \"2026-12-20T22:29:18.000000Z\", \"updated_at\": \"2026-12-20T22:29:18.000000Z\", \"descripcion\": \"INGRESO POR COBRO DE VENTA\", \"monto_total\": 100, \"registro_id\": 2, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '18:29:18', '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(10, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRÓ UN COBRO POR VENTA DE PRODUCTOS', '{\"id\": 2, \"hora\": \"18:29:18\", \"fecha\": \"2026-12-20\", \"monto\": 100, \"user_id\": 1, \"venta_id\": 2, \"cliente_id\": 2, \"created_at\": \"2026-12-20T22:29:18.000000Z\", \"updated_at\": \"2026-12-20T22:29:18.000000Z\", \"sucursal_id\": 1, \"cobro_metodos\": [{\"id\": 2, \"monto\": \"100.00\", \"created_at\": \"2026-12-20T22:29:18.000000Z\", \"updated_at\": \"2026-12-20T22:29:18.000000Z\", \"metodo_pago\": {\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-12-06T17:58:40.000000Z\", \"descripcion\": \"\", \"afecta_efectivo\": true}, \"metodo_pago_id\": 1, \"venta_cobro_id\": 2}]}', NULL, 'COBROS DE CRÉDITOS POR VENTAS', '2026-12-20', '18:29:18', '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(11, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA COMPRA DE PRODUCTOS', '{\"id\": 1, \"hora\": \"18:31:38\", \"fecha\": \"2026-12-20\", \"saldo\": \"30.00\", \"total\": \"30.00\", \"codigo\": \"COMPRA 1\", \"user_id\": 1, \"cancelado\": 0, \"created_at\": \"2026-12-20T22:33:04.000000Z\", \"updated_at\": \"2026-12-20T22:33:04.000000Z\", \"descripcion\": \"\", \"sucursal_id\": 1, \"tipo_compra\": \"CRÉDITO\", \"proveedor_id\": \"2\", \"fecha_registro\": \"2026-12-20\", \"tipo_ingreso_id\": \"1\", \"ingreso_detalles\": [{\"id\": 1, \"costo\": \"0.30\", \"cantidad\": 100, \"repuesto\": 0, \"subtotal\": \"30.00\", \"excedente\": null, \"faltantes\": null, \"created_at\": \"2026-12-20T22:33:04.000000Z\", \"disponible\": null, \"updated_at\": \"2026-12-20T22:33:04.000000Z\", \"verificado\": null, \"observacion\": null, \"producto_id\": 1, \"sucursal_id\": 1, \"estado_ingreso\": \"PENDIENTE\", \"cantidad_fisica\": null, \"cantidad_salida\": null, \"tipo_ingreso_id\": 1, \"estado_faltantes\": null, \"fecha_vencimiento\": \"2028-01-01\", \"ingreso_producto_id\": 1}]}', NULL, 'INGRESO DE PRODUCTOS', '2026-12-20', '18:33:04', '2026-12-20 22:33:04', '2026-12-20 22:33:04'),
(12, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"456456\", \"id\": 3, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"JAVIER\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"GONZALES\", \"user_id\": 1, \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-20T22:50:39.000000Z\", \"updated_at\": \"2026-12-20T22:50:39.000000Z\", \"fecha_registro\": \"2026-12-20\"}', NULL, 'CLIENTES', '2026-12-20', '18:50:39', '2026-12-20 22:50:39', '2026-12-20 22:50:39'),
(13, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"456456\", \"id\": 4, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": \"3-456456\", \"correo\": null, \"nombre\": \"JAVIER\", \"materno\": \"\", \"paterno\": \"GONZALES\", \"role_id\": null, \"usuario\": \"JGONZALES\", \"created_at\": \"2026-12-20T22:50:52.000000Z\", \"updated_at\": \"2026-12-20T22:50:52.000000Z\", \"fecha_registro\": \"2026-12-20\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-20', '18:50:52', '2026-12-20 22:50:52', '2026-12-20 22:50:52'),
(14, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 3, \"hora\": \"18:50:52\", \"fecha\": \"2026-12-20\", \"saldo\": \"114.00\", \"total\": \"114.00\", \"nit_ci\": \"456456 LP\", \"user_id\": 1, \"subtotal\": \"114.00\", \"cancelado\": 0, \"descuento\": \"0\", \"cliente_id\": 3, \"created_at\": \"2026-12-20T22:50:52.000000Z\", \"tipo_venta\": \"CRÉDITO\", \"updated_at\": \"2026-12-20T22:50:52.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V3\", \"fecha_registro\": \"2026-12-20\", \"venta_detalles\": [{\"id\": 3, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 3, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-20T22:50:52.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-20T22:50:52.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-20', '18:50:53', '2026-12-20 22:50:53', '2026-12-20 22:50:53'),
(15, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 50 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 4, \"hora\": \"18:52:30\", \"tipo\": \"COBRO POR VENTA DE PRODUCTOS\", \"fecha\": \"2026-12-20\", \"modulo\": \"VentaCobro\", \"user_id\": 1, \"created_at\": \"2026-12-20T22:52:30.000000Z\", \"updated_at\": \"2026-12-20T22:52:30.000000Z\", \"descripcion\": \"INGRESO POR COBRO DE VENTA\", \"monto_total\": 50, \"registro_id\": 4, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '18:52:30', '2026-12-20 22:52:30', '2026-12-20 22:52:30'),
(16, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRÓ UN COBRO POR VENTA DE PRODUCTOS', '{\"id\": 4, \"hora\": \"18:52:30\", \"fecha\": \"2026-12-20\", \"monto\": 50, \"user_id\": 1, \"venta_id\": 3, \"cliente_id\": 3, \"created_at\": \"2026-12-20T22:52:30.000000Z\", \"updated_at\": \"2026-12-20T22:52:30.000000Z\", \"sucursal_id\": 1, \"cobro_metodos\": [{\"id\": 4, \"monto\": \"50.00\", \"created_at\": \"2026-12-20T22:52:30.000000Z\", \"updated_at\": \"2026-12-20T22:52:30.000000Z\", \"metodo_pago\": {\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-12-06T17:58:40.000000Z\", \"descripcion\": \"\", \"afecta_efectivo\": true}, \"metodo_pago_id\": 1, \"venta_cobro_id\": 4}]}', NULL, 'COBROS DE CRÉDITOS POR VENTAS', '2026-12-20', '18:52:30', '2026-12-20 22:52:30', '2026-12-20 22:52:30'),
(17, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN EGRESO DE BS. 15 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 5, \"hora\": \"18:53:22\", \"tipo\": \"PAGO POR COMPRA DE PRODUCTOS\", \"fecha\": \"2026-12-20\", \"modulo\": \"IngresoPago\", \"user_id\": 1, \"created_at\": \"2026-12-20T22:53:22.000000Z\", \"updated_at\": \"2026-12-20T22:53:22.000000Z\", \"descripcion\": \"PAGO POR COMPRA DE PRODUCTOS\", \"monto_total\": 15, \"registro_id\": 9, \"sucursal_id\": 1, \"tipo_movimiento\": \"EGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '18:53:22', '2026-12-20 22:53:22', '2026-12-20 22:53:22'),
(18, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRÓ UN PAGO POR COMPRA DE PRODUCTOS', '{\"id\": 9, \"hora\": \"18:53:22\", \"fecha\": \"2026-12-20\", \"monto\": 15, \"user_id\": 1, \"created_at\": \"2026-12-20T22:53:22.000000Z\", \"updated_at\": \"2026-12-20T22:53:22.000000Z\", \"sucursal_id\": 1, \"proveedor_id\": 2, \"ingreso_producto_id\": 1, \"ingreso_pago_metodos\": [{\"id\": 8, \"monto\": \"15.00\", \"created_at\": \"2026-12-20T22:53:22.000000Z\", \"updated_at\": \"2026-12-20T22:53:22.000000Z\", \"metodo_pago\": {\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-12-06T17:58:40.000000Z\", \"descripcion\": \"\", \"afecta_efectivo\": true}, \"metodo_pago_id\": 1, \"ingreso_pago_id\": 9, \"ingreso_producto_id\": 1}]}', NULL, 'PAGOS DE INGRESO DE PRODUCTOS', '2026-12-20', '18:53:22', '2026-12-20 22:53:22', '2026-12-20 22:53:22'),
(19, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 1000.00 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 6, \"hora\": \"19:20:54\", \"tipo\": \"MOVIMIENTO DE CAJA\", \"fecha\": \"2026-12-20\", \"modulo\": \"MovimientoCaja\", \"user_id\": 1, \"created_at\": \"2026-12-20T23:21:06.000000Z\", \"updated_at\": \"2026-12-20T23:21:06.000000Z\", \"descripcion\": \"deposito en caja\", \"monto_total\": \"1000.00\", \"registro_id\": 6, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 2}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-20', '19:21:06', '2026-12-20 23:21:06', '2026-12-20 23:21:06');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_detalles`
--

CREATE TABLE `ingreso_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `tipo_ingreso_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `verificado` double DEFAULT '0',
  `faltantes` int DEFAULT NULL,
  `repuesto` double NOT NULL DEFAULT '0',
  `observacion` varchar(900) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cantidad_fisica` double DEFAULT NULL,
  `cantidad_salida` double(8,2) DEFAULT NULL,
  `disponible` double(8,2) DEFAULT NULL,
  `excedente` double(8,2) DEFAULT NULL,
  `fecha_vencimiento` date DEFAULT NULL,
  `costo` decimal(24,2) NOT NULL,
  `subtotal` decimal(24,2) NOT NULL,
  `estado_ingreso` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `estado_faltantes` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_detalles`
--

INSERT INTO `ingreso_detalles` (`id`, `sucursal_id`, `ingreso_producto_id`, `tipo_ingreso_id`, `producto_id`, `cantidad`, `verificado`, `faltantes`, `repuesto`, `observacion`, `cantidad_fisica`, `cantidad_salida`, `disponible`, `excedente`, `fecha_vencimiento`, `costo`, `subtotal`, `estado_ingreso`, `estado_faltantes`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 1, 100, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, '2028-01-01', 0.30, 30.00, 'PENDIENTE', NULL, '2026-12-20 22:33:04', '2026-12-20 22:33:04');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_faltantes`
--

CREATE TABLE `ingreso_faltantes` (
  `id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_metodos`
--

CREATE TABLE `ingreso_metodos` (
  `id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `metodo_pago_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_pagos`
--

CREATE TABLE `ingreso_pagos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `proveedor_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_pagos`
--

INSERT INTO `ingreso_pagos` (`id`, `sucursal_id`, `ingreso_producto_id`, `proveedor_id`, `monto`, `fecha`, `hora`, `user_id`, `created_at`, `updated_at`) VALUES
(9, 1, 1, 2, 15.00, '2026-12-20', '18:53:22', 1, '2026-12-20 22:53:22', '2026-12-20 22:53:22');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_pago_metodos`
--

CREATE TABLE `ingreso_pago_metodos` (
  `id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `ingreso_pago_id` bigint UNSIGNED NOT NULL,
  `metodo_pago_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_pago_metodos`
--

INSERT INTO `ingreso_pago_metodos` (`id`, `ingreso_producto_id`, `ingreso_pago_id`, `metodo_pago_id`, `monto`, `created_at`, `updated_at`) VALUES
(8, 1, 9, 1, 15.00, '2026-12-20 22:53:22', '2026-12-20 22:53:22');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_productos`
--

CREATE TABLE `ingreso_productos` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `tipo_ingreso_id` bigint UNSIGNED NOT NULL,
  `proveedor_id` bigint UNSIGNED NOT NULL,
  `descripcion` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total` decimal(24,2) NOT NULL,
  `cancelado` decimal(24,2) NOT NULL DEFAULT '0.00',
  `saldo` decimal(24,2) NOT NULL DEFAULT '0.00',
  `tipo_compra` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` date DEFAULT NULL,
  `hora` time DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `estado_ingreso` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `estado_faltantes` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_productos`
--

INSERT INTO `ingreso_productos` (`id`, `codigo`, `sucursal_id`, `tipo_ingreso_id`, `proveedor_id`, `descripcion`, `total`, `cancelado`, `saldo`, `tipo_compra`, `fecha`, `hora`, `fecha_registro`, `user_id`, `estado_ingreso`, `estado_faltantes`, `status`, `created_at`, `updated_at`) VALUES
(1, 'COMPRA 1', 1, 1, 2, '', 30.00, 0.00, 15.00, 'CRÉDITO', '2026-12-20', '18:31:38', '2026-12-20', 1, 'PENDIENTE', NULL, 1, '2026-12-20 22:33:04', '2026-12-20 22:53:22');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ingreso_recepcions`
--

CREATE TABLE `ingreso_recepcions` (
  `id` bigint UNSIGNED NOT NULL,
  `ingreso_producto_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `tipo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` date DEFAULT NULL,
  `hora` time DEFAULT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `cantidad_fisica` double(8,2) DEFAULT NULL,
  `cantidad_salida` double(8,2) DEFAULT '0.00',
  `disponible` double(8,2) DEFAULT NULL,
  `fecha_vencimiento` date DEFAULT NULL,
  `costo` decimal(24,2) NOT NULL,
  `subtotal` decimal(24,2) NOT NULL,
  `tipo_origen` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INGRESO',
  `traspaso_detalle_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inscripcions`
--

CREATE TABLE `inscripcions` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `user_cliente_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `venta_detalle_id` bigint UNSIGNED NOT NULL,
  `inscripcion_origen_id` bigint UNSIGNED DEFAULT NULL,
  `declaracion_jurada` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_inicio` date NOT NULL,
  `estado` int NOT NULL DEFAULT '1',
  `dias_restantes` int NOT NULL,
  `fecha_fin` date DEFAULT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `qr_enviado_at` timestamp NULL DEFAULT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `inscripcions`
--

INSERT INTO `inscripcions` (`id`, `sucursal_id`, `user_cliente_id`, `cliente_id`, `producto_id`, `venta_detalle_id`, `inscripcion_origen_id`, `declaracion_jurada`, `fecha_inicio`, `estado`, `dias_restantes`, `fecha_fin`, `fecha`, `hora`, `qr_enviado_at`, `user_id`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 1, 3, 1, NULL, NULL, '2026-12-20', 1, 30, '2027-01-18', '2026-12-20', '17:56:43', NULL, 1, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 1, 3, 2, 3, 2, NULL, NULL, '2026-12-20', 1, 30, '2027-01-18', '2026-12-20', '18:09:25', NULL, 1, 1, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(3, 1, 4, 3, 3, 3, NULL, NULL, '2026-12-20', 1, 30, '2027-01-18', '2026-12-20', '18:50:52', NULL, 1, 1, '2026-12-20 22:50:52', '2026-12-20 22:50:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inscripcion_pausas`
--

CREATE TABLE `inscripcion_pausas` (
  `id` bigint UNSIGNED NOT NULL,
  `inscripcion_id` bigint UNSIGNED NOT NULL,
  `fecha_solicitud` date NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin_pausa` date NOT NULL,
  `dias_pausa` int UNSIGNED NOT NULL,
  `dias_restantes` int UNSIGNED DEFAULT NULL,
  `fecha_fin_anterior` date DEFAULT NULL,
  `fecha_fin_nueva` date DEFAULT NULL,
  `justificacion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PROGRAMADA',
  `user_id` bigint UNSIGNED NOT NULL,
  `user_aplicacion_id` bigint UNSIGNED DEFAULT NULL,
  `fecha_aplicacion` datetime DEFAULT NULL,
  `fecha_reactivacion` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `kardex_productos`
--

CREATE TABLE `kardex_productos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED DEFAULT NULL,
  `ingreso_recepcion_id` bigint UNSIGNED DEFAULT NULL,
  `tipo_registro` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `registro_id` bigint UNSIGNED DEFAULT NULL,
  `modulo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `detalle` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `precio` decimal(24,2) DEFAULT NULL,
  `tipo_is` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad_ingreso` double DEFAULT NULL,
  `cantidad_salida` double DEFAULT NULL,
  `cantidad_saldo` double NOT NULL,
  `cu` decimal(24,2) NOT NULL,
  `monto_ingreso` decimal(24,2) DEFAULT NULL,
  `monto_salida` decimal(24,2) DEFAULT NULL,
  `monto_saldo` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `marcas`
--

CREATE TABLE `marcas` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `marcas`
--

INSERT INTO `marcas` (`id`, `nombre`, `created_at`, `updated_at`) VALUES
(1, 'MARCA 1', '2026-11-11 23:05:47', '2026-11-11 23:05:47'),
(2, 'MARCA 2', '2026-11-11 23:05:52', '2026-11-11 23:05:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `metodo_pagos`
--

CREATE TABLE `metodo_pagos` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `afecta_efectivo` tinyint(1) NOT NULL DEFAULT '0',
  `descripcion` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `icon` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `metodo_pagos`
--

INSERT INTO `metodo_pagos` (`id`, `nombre`, `afecta_efectivo`, `descripcion`, `icon`, `created_at`, `updated_at`) VALUES
(1, 'EFECTIVO', 1, '', 'fas fa-money-bill-wave', '2026-11-18 21:27:49', '2026-12-06 17:58:40'),
(2, 'QR', 0, 'PAGO MEDIANTE QR', 'fa fa-qrcode', '2026-11-18 21:27:54', '2026-12-07 13:22:24');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000001_create_sucursals_table', 1),
(2, '2024_11_02_153309_create_roles_table', 1),
(3, '2024_11_02_153315_create_modulos_table', 1),
(4, '2024_11_02_153316_create_permisos_table', 1),
(5, '2024_11_13_000002_create_users_table', 1),
(6, '2024_11_13_000003_create_historial_accions_table', 1),
(7, '2026_04_02_203435_create_clientes_table', 1),
(8, '2026_07_11_124903_create_categorias_table', 1),
(9, '2026_07_11_124904_create_marcas_table', 1),
(10, '2026_07_11_124904_create_unidad_medidas_table', 1),
(11, '2026_07_11_124905_create_productos_table', 1),
(12, '2026_07_11_124928_create_tipo_ingresos_table', 1),
(13, '2026_07_11_124932_create_tipo_salidas_table', 1),
(14, '2026_07_11_124938_create_metodo_pagos_table', 1),
(15, '2026_07_11_124938_create_proveedors_table', 1),
(16, '2026_07_11_124939_create_ingreso_productos_table', 1),
(17, '2026_07_11_124940_create_ingreso_metodos_table', 1),
(18, '2026_07_11_140254_create_ingreso_detalles_table', 1),
(19, '2026_07_11_140255_create_salida_productos_table', 1),
(20, '2026_07_11_140303_create_ventas_table', 1),
(21, '2026_07_11_140304_create_venta_metodos_table', 1),
(22, '2026_07_11_140306_create_venta_detalles_table', 1),
(23, '2026_07_11_140855_create_kardex_productos_table', 1),
(24, '2026_07_11_141426_create_producto_sucursals_table', 1),
(25, '2026_08_30_111049_create_salida_detalles_table', 1),
(26, '2026_09_04_095816_create_traspasos_table', 1),
(27, '2026_09_04_095819_create_traspaso_detalles_table', 1),
(28, '2026_09_07_112006_create_ingreso_pagos_table', 1),
(29, '2026_09_09_093956_create_venta_cobros_table', 1),
(30, '2026_09_09_152725_create_proformas_table', 1),
(31, '2026_09_09_152745_create_proforma_detalles_table', 1),
(32, '2026_09_13_132625_create_configuracions_table', 1),
(33, '2026_09_20_145902_create_ingreso_faltantes_table', 1),
(34, '2026_10_17_103418_create_ingreso_recepcions_table', 1),
(35, '2026_10_17_103904_create_notificacions_table', 1),
(36, '2026_10_17_103913_create_notificacion_users_table', 1),
(37, '2026_11_08_162753_create_venta_lotes_table', 1),
(38, '2026_11_08_163156_create_disciplinas_table', 1),
(39, '2026_11_08_163202_create_promocions_table', 1),
(40, '2026_11_08_163235_create_inscripcions_table', 1),
(41, '2026_11_08_163240_create_movimiento_cajas_table', 1),
(42, '2026_11_08_163241_create_movimiento_metodos_table', 1),
(43, '2026_11_08_171238_create_telescope_entries_table', 1),
(44, '2026_11_10_105537_create_disciplina_plans_table', 1),
(45, '2026_11_10_105605_create_producto_promocions_table', 1),
(46, '2026_11_10_110747_create_cobro_metodos_table', 1),
(47, '2026_11_10_110855_create_user_sucursals_table', 1),
(48, '2026_11_25_095712_create_detalle_promocions_table', 2),
(49, '2026_12_04_101153_create_inscripcion_pausas_table', 3),
(50, '2026_11_08_163232_create_cajas_table', 4),
(51, '2026_11_08_163233_create_apertura_cajas_table', 4),
(52, '2026_12_10_093845_create_asistencias_table', 5),
(53, '2026_12_11_085626_create_cliente_servicios_table', 6),
(54, '2026_12_19_084835_create_ingreso_pago_metodos_table', 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `modulos`
--

CREATE TABLE `modulos` (
  `id` bigint UNSIGNED NOT NULL,
  `modulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `accion` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(300) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimiento_cajas`
--

CREATE TABLE `movimiento_cajas` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED DEFAULT NULL,
  `apertura_caja_id` bigint UNSIGNED DEFAULT NULL,
  `tipo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `modulo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `registro_id` bigint UNSIGNED DEFAULT NULL,
  `monto_total` decimal(24,2) NOT NULL,
  `tipo_movimiento` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(900) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `movimiento_cajas`
--

INSERT INTO `movimiento_cajas` (`id`, `sucursal_id`, `apertura_caja_id`, `tipo`, `modulo`, `registro_id`, `monto_total`, `tipo_movimiento`, `descripcion`, `fecha`, `hora`, `user_id`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'VENTA', 'Venta', 1, 114.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-20', '17:56:43', 1, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 1, 1, 'VENTA', 'Venta', 2, 14.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-20', '18:09:25', 1, 1, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(3, 1, 1, 'COBRO POR VENTA DE PRODUCTOS', 'VentaCobro', 2, 100.00, 'INGRESO', 'INGRESO POR COBRO DE VENTA', '2026-12-20', '18:29:18', 1, 1, '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(4, 1, 1, 'COBRO POR VENTA DE PRODUCTOS', 'VentaCobro', 4, 50.00, 'INGRESO', 'INGRESO POR COBRO DE VENTA', '2026-12-20', '18:52:30', 1, 1, '2026-12-20 22:52:30', '2026-12-20 22:52:30'),
(5, 1, 1, 'PAGO POR COMPRA DE PRODUCTOS', 'IngresoPago', 9, 15.00, 'EGRESO', 'PAGO POR COMPRA DE PRODUCTOS', '2026-12-20', '18:53:22', 1, 1, '2026-12-20 22:53:22', '2026-12-20 22:53:22'),
(6, 1, 2, 'MOVIMIENTO DE CAJA', 'MovimientoCaja', 6, 1200.00, 'INGRESO', 'deposito en caja', '2026-12-20', '19:20:54', 1, 1, '2026-12-20 23:21:06', '2026-12-20 23:23:38');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimiento_metodos`
--

CREATE TABLE `movimiento_metodos` (
  `id` bigint UNSIGNED NOT NULL,
  `movimiento_caja_id` bigint UNSIGNED NOT NULL,
  `metodo_pago_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `afecta_efectivo` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `movimiento_metodos`
--

INSERT INTO `movimiento_metodos` (`id`, `movimiento_caja_id`, `metodo_pago_id`, `monto`, `afecta_efectivo`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 114.00, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 2, 2, 14.00, 0, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(3, 3, 1, 100.00, 1, '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(4, 4, 1, 50.00, 1, '2026-12-20 22:52:30', '2026-12-20 22:52:30'),
(5, 5, 1, 15.00, 1, '2026-12-20 22:53:22', '2026-12-20 22:53:22'),
(7, 6, 1, 1000.00, 1, '2026-12-20 23:23:38', '2026-12-20 23:23:38'),
(8, 6, 2, 200.00, 0, '2026-12-20 23:23:38', '2026-12-20 23:23:38');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificacions`
--

CREATE TABLE `notificacions` (
  `id` bigint UNSIGNED NOT NULL,
  `tipo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `modulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `registro_id` bigint UNSIGNED DEFAULT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificacion_users`
--

CREATE TABLE `notificacion_users` (
  `id` bigint UNSIGNED NOT NULL,
  `notificacion_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `visto` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `permisos`
--

CREATE TABLE `permisos` (
  `id` bigint UNSIGNED NOT NULL,
  `role_id` bigint UNSIGNED NOT NULL,
  `modulo_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `productos`
--

CREATE TABLE `productos` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `categoria_id` bigint UNSIGNED DEFAULT NULL,
  `marca_id` bigint UNSIGNED DEFAULT NULL,
  `unidad_medida_id` bigint UNSIGNED DEFAULT NULL,
  `caracteristicas` text COLLATE utf8mb4_unicode_ci,
  `precio` decimal(24,2) NOT NULL,
  `precio_compra` decimal(24,2) DEFAULT NULL,
  `duracion_dias` int DEFAULT NULL,
  `horario` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hora_ini` time DEFAULT NULL,
  `hora_fin` time DEFAULT NULL,
  `indefinido` tinyint(1) DEFAULT NULL,
  `stock_min` double DEFAULT NULL,
  `imagen` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_registro` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `productos`
--

INSERT INTO `productos` (`id`, `codigo`, `nombre`, `tipo`, `categoria_id`, `marca_id`, `unidad_medida_id`, `caracteristicas`, `precio`, `precio_compra`, `duracion_dias`, `horario`, `hora_ini`, `hora_fin`, `indefinido`, `stock_min`, `imagen`, `activo`, `fecha_registro`, `created_at`, `updated_at`) VALUES
(1, 'P001', 'AGUA 500 ML', 'PRODUCTO', 1, 1, 1, NULL, 1.00, 0.30, NULL, NULL, NULL, NULL, NULL, 10, '1_2959fc09-e300-4030-99fc-9f452e187172.jpeg', 1, '2026-11-18', '2026-11-18 20:26:37', '2026-11-18 20:26:37'),
(2, 'P002', 'REDBULL', 'PRODUCTO', 1, 1, 1, NULL, 25.00, 15.00, NULL, NULL, NULL, NULL, NULL, 1, NULL, 1, '2026-11-18', '2026-11-18 20:35:11', '2026-11-18 20:35:11'),
(3, 'P003', 'PLAN NORMAL', 'PLAN', NULL, NULL, NULL, NULL, 120.00, NULL, 30, 'COMPLETO', '08:00:00', '21:00:00', 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:37:33', '2026-11-18 20:37:33'),
(4, 'P004', 'PLAN TRIMESTRAL', 'PLAN', NULL, NULL, NULL, 'DURACION DE 90 DÍAS', 300.00, NULL, 90, 'COMPLETO', '08:00:00', '21:00:00', 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:38:17', '2026-11-18 20:38:17'),
(5, 'P005', 'PLAN EJECUTIVO', 'PLAN', NULL, NULL, NULL, '3 VECES POR SEMANA', 80.00, NULL, 30, 'COMPLETO', '08:00:00', '21:00:00', 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:39:07', '2026-11-18 20:39:07'),
(6, 'P006', 'PLAN MAÑANERO', 'PLAN', NULL, NULL, NULL, NULL, 80.00, NULL, 30, 'MAÑANA', '08:00:00', '13:00:00', 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:39:35', '2026-11-18 20:39:35'),
(7, 'P007', 'PLAN SEMESTRAL', 'PLAN', NULL, NULL, NULL, NULL, 680.00, NULL, 180, 'COMPLETO', '08:00:00', '21:00:00', 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:40:26', '2026-11-18 20:40:26'),
(8, 'P008', 'PLAN INDEFINIDO 1', 'PLAN', NULL, NULL, NULL, NULL, 280.00, NULL, 15, 'COMPLETO', NULL, NULL, 1, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:41:22', '2026-11-18 20:41:22'),
(9, 'P009', 'PLAN DIARIO', 'PLAN', NULL, NULL, NULL, NULL, 20.00, NULL, 1, 'COMPLETO', NULL, NULL, 0, NULL, NULL, 1, '2026-11-18', '2026-11-18 20:41:50', '2026-11-18 20:41:50'),
(10, 'P0010', 'CASILLEROS MENSUAL', 'SERVICIO', NULL, NULL, NULL, NULL, 90.00, NULL, 30, NULL, NULL, NULL, 0, NULL, NULL, 1, '2026-12-11', '2026-12-11 12:50:45', '2026-12-11 12:50:45');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `producto_promocions`
--

CREATE TABLE `producto_promocions` (
  `id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `promocion_id` bigint UNSIGNED NOT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `producto_promocions`
--

INSERT INTO `producto_promocions` (`id`, `producto_id`, `promocion_id`, `fecha_registro`, `user_id`, `created_at`, `updated_at`) VALUES
(1, 3, 3, '2026-12-03', 1, '2026-12-03 14:33:21', '2026-12-03 14:33:21'),
(2, 3, 1, '2026-12-03', 1, '2026-12-03 14:41:41', '2026-12-03 14:41:41'),
(3, 4, 1, '2026-12-03', 1, '2026-12-03 14:41:41', '2026-12-03 14:41:41');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `producto_sucursals`
--

CREATE TABLE `producto_sucursals` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `stock_actual` double NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proformas`
--

CREATE TABLE `proformas` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo_proforma` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `nit_ci` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subtotal` decimal(24,2) NOT NULL,
  `descuento` decimal(24,2) NOT NULL,
  `porcentaje_descuento` double NOT NULL,
  `total` decimal(24,2) NOT NULL,
  `cancelado` decimal(24,2) NOT NULL,
  `saldo` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `fecha_registro` date DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proforma_detalles`
--

CREATE TABLE `proforma_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `proforma_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `precio` decimal(24,2) NOT NULL,
  `descuento_uni` decimal(24,2) NOT NULL,
  `porcen_du` double NOT NULL,
  `descuento_total` decimal(24,2) NOT NULL,
  `porcen_dt` double NOT NULL,
  `precio_final` decimal(24,2) NOT NULL,
  `total` decimal(24,2) NOT NULL,
  `total_uni` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `promocions`
--

CREATE TABLE `promocions` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `condicion` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'NORMAL',
  `indefinido` tinyint(1) NOT NULL,
  `fecha_ini` date DEFAULT NULL,
  `fecha_fin` date DEFAULT NULL,
  `cantidad` int DEFAULT NULL,
  `porcentaje_monto` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcentaje` double(8,2) DEFAULT NULL,
  `monto` decimal(24,2) DEFAULT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `estado` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `promocions`
--

INSERT INTO `promocions` (`id`, `nombre`, `descripcion`, `tipo`, `condicion`, `indefinido`, `fecha_ini`, `fecha_fin`, `cantidad`, `porcentaje_monto`, `porcentaje`, `monto`, `fecha_registro`, `user_id`, `estado`, `created_at`, `updated_at`) VALUES
(1, 'CUMPLEAÑERO', 'INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS', 'PLAN', 'CUMPLEANERO', 1, '2026-11-20', NULL, NULL, 'MONTO', NULL, 40.00, '2026-11-20', 1, 1, '2026-11-20 14:40:50', '2026-11-25 15:32:55'),
(2, '2 X 1', 'DESCUENTO DE INSCRIPCION 2 X 1', 'PLAN', 'NORMAL', 1, '2026-11-20', NULL, 2, 'MONTO', NULL, 40.00, '2026-11-20', 1, 1, '2026-11-20 14:48:38', '2026-11-25 15:40:30'),
(3, 'NAVIDEÑO', 'POR NAVIDAD', 'TODOS', 'NORMAL', 0, '2026-12-03', '2026-12-31', NULL, 'PORCENTAJE', 5.00, NULL, '2026-12-03', 1, 1, '2026-12-03 13:14:47', '2026-12-03 13:14:47');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proveedors`
--

CREATE TABLE `proveedors` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contacto` varchar(600) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `proveedors`
--

INSERT INTO `proveedors` (`id`, `nombre`, `contacto`, `created_at`, `updated_at`) VALUES
(1, 'PROVEEDOR 1', NULL, '2026-11-11 21:59:54', '2026-11-11 21:59:54'),
(2, 'PROVEEDOR 2', NULL, '2026-11-11 22:00:01', '2026-11-11 22:00:01');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `roles`
--

CREATE TABLE `roles` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `permisos` int NOT NULL DEFAULT '0',
  `usuarios` int NOT NULL DEFAULT '1',
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `roles`
--

INSERT INTO `roles` (`id`, `nombre`, `permisos`, `usuarios`, `status`, `created_at`, `updated_at`) VALUES
(1, 'SUPER USUARIO', 1, 0, 1, '2026-11-10 15:14:24', '2026-11-10 15:14:24'),
(2, 'ADMINISTRADOR', 0, 1, 1, '2026-11-11 21:47:36', '2026-11-11 21:47:36'),
(3, 'RECEPCIONISTA', 0, 1, 1, '2026-11-11 21:47:46', '2026-11-11 21:47:46');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `salida_detalles`
--

CREATE TABLE `salida_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `salida_producto_id` bigint UNSIGNED NOT NULL,
  `tipo_salida_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED DEFAULT NULL,
  `ingreso_recepcion_id` bigint UNSIGNED DEFAULT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `observacion` varchar(900) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `salida_productos`
--

CREATE TABLE `salida_productos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `descripcion` varchar(800) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sucursals`
--

CREATE TABLE `sucursals` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fono` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dir` varchar(800) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` int NOT NULL DEFAULT '1',
  `fecha_registro` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `sucursals`
--

INSERT INTO `sucursals` (`id`, `nombre`, `fono`, `dir`, `activo`, `fecha_registro`, `created_at`, `updated_at`) VALUES
(1, 'SUCURSAL 1', 'SUCURSAL 1', 'ZONA LOS PEDREGALES', 1, '2026-11-10', '2026-11-10 15:14:24', '2026-11-10 15:14:24'),
(2, 'SUCURSAL 2', NULL, NULL, 1, '2026-11-11', '2026-11-11 21:59:37', '2026-11-11 21:59:37'),
(3, 'SUCURSAL 3', NULL, NULL, 1, '2026-11-11', '2026-11-11 21:59:44', '2026-11-11 23:04:16');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `telescope_entries`
--

CREATE TABLE `telescope_entries` (
  `sequence` bigint UNSIGNED NOT NULL,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `family_hash` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `should_display_on_index` tinyint(1) NOT NULL DEFAULT '1',
  `type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `telescope_entries_tags`
--

CREATE TABLE `telescope_entries_tags` (
  `entry_uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tag` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `telescope_monitoring`
--

CREATE TABLE `telescope_monitoring` (
  `tag` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipo_ingresos`
--

CREATE TABLE `tipo_ingresos` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `tipo_ingresos`
--

INSERT INTO `tipo_ingresos` (`id`, `nombre`, `descripcion`, `created_at`, `updated_at`) VALUES
(1, 'POR COMPRAS', '', '2026-11-11 21:35:30', '2026-11-11 21:35:30'),
(22, 'TRASPASO', NULL, '2026-12-02 14:07:42', '2026-12-02 14:07:42');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipo_salidas`
--

CREATE TABLE `tipo_salidas` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `tipo_salidas`
--

INSERT INTO `tipo_salidas` (`id`, `nombre`, `descripcion`, `created_at`, `updated_at`) VALUES
(1, 'POR PERDIDA', '', '2026-11-11 21:35:44', '2026-11-11 21:35:44'),
(2, 'VENCIMIENTO', '', '2026-11-11 21:35:51', '2026-11-11 21:35:51');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `traspasos`
--

CREATE TABLE `traspasos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_origen_id` bigint UNSIGNED NOT NULL,
  `sucursal_destino_id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cantidad` double NOT NULL,
  `descripcion` varchar(900) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `fecha` date DEFAULT NULL,
  `hora` time DEFAULT NULL,
  `fecha_recepcion` date DEFAULT NULL,
  `hora_recepcion` time DEFAULT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `user_verifico_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `traspaso_detalles`
--

CREATE TABLE `traspaso_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `traspaso_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED DEFAULT NULL,
  `ingreso_recepcion_id` bigint UNSIGNED DEFAULT NULL,
  `ingreso_recepcion_destino_id` bigint UNSIGNED DEFAULT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double(8,2) NOT NULL,
  `cantidad_recibida` double(8,2) NOT NULL,
  `diferencia` double(8,2) NOT NULL,
  `observacion` varchar(900) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `unidad_medidas`
--

CREATE TABLE `unidad_medidas` (
  `id` bigint UNSIGNED NOT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `unidad_medidas`
--

INSERT INTO `unidad_medidas` (`id`, `nombre`, `created_at`, `updated_at`) VALUES
(1, 'UNIDAD', '2026-11-11 23:05:41', '2026-11-11 23:05:41');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `usuario` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nombre` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `paterno` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `materno` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ci` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ci_exp` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fono` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `correo` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `foto` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_id` bigint UNSIGNED DEFAULT NULL,
  `sucursal_todos` int NOT NULL DEFAULT '0',
  `fecha_registro` date NOT NULL,
  `acceso` int NOT NULL DEFAULT '1',
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `users`
--

INSERT INTO `users` (`id`, `usuario`, `codigo`, `nombre`, `paterno`, `materno`, `ci`, `ci_exp`, `password`, `fono`, `correo`, `foto`, `tipo`, `role_id`, `sucursal_todos`, `fecha_registro`, `acceso`, `status`, `created_at`, `updated_at`) VALUES
(1, 'admin', 'admin', 'admin', 'admin', '', '0', '', '$2y$12$P9DGwH7ILCCr0uEGMfcfruOEg4XNs0TGuNcbyB4V6wtcxz04LdiQe', NULL, '', NULL, 'ADMINISTRACIÓN', 1, 1, '2026-11-10', 1, 1, '2026-11-10 15:14:24', '2026-11-10 15:14:24'),
(2, 'JPERES', '1-123456', 'JUAN', 'PERES', '', '123456', 'LP', '$2y$12$vi5rjWv9qeCSpigJvzoQIul9Lw6foxvyiLXyvihcElGCtaDi.1i9S', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-20', 1, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(3, 'MMAMANI', '2-234234', 'MARIA', 'MAMANI', '', '234234', 'LP', '$2y$12$Bgy2fknPyzif2k5EoMphIeS489rZqPK3VELqW8TqdOjBEfJEWyeyW', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-20', 1, 1, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(4, 'JGONZALES', '3-456456', 'JAVIER', 'GONZALES', '', '456456', 'LP', '$2y$12$lTGwA/r/iKQlRHRYH67ViepAjIFTNElAib80GdJOn5/.Qia5Rcz9u', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-20', 1, 1, '2026-12-20 22:50:52', '2026-12-20 22:50:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `user_sucursals`
--

CREATE TABLE `user_sucursals` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ventas`
--

CREATE TABLE `ventas` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo_venta` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED DEFAULT NULL,
  `nit_ci` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo_venta` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `subtotal` decimal(24,2) NOT NULL,
  `descuento` decimal(24,2) NOT NULL,
  `porcentaje_descuento` double NOT NULL,
  `total` decimal(24,2) NOT NULL,
  `cancelado` decimal(24,2) NOT NULL DEFAULT '0.00',
  `saldo` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `fecha_registro` date DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ventas`
--

INSERT INTO `ventas` (`id`, `codigo_venta`, `sucursal_id`, `cliente_id`, `nit_ci`, `tipo_venta`, `subtotal`, `descuento`, `porcentaje_descuento`, `total`, `cancelado`, `saldo`, `fecha`, `hora`, `fecha_registro`, `status`, `user_id`, `created_at`, `updated_at`) VALUES
(1, 'V1', 1, NULL, '0', 'AL CONTADO', 114.00, 0.00, 0, 114.00, 114.00, 0.00, '2026-12-20', '17:56:43', '2026-12-20', 1, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 'V2', 1, 2, '234234 LP', 'CRÉDITO', 114.00, 0.00, 0, 114.00, 14.00, 0.00, '2026-12-20', '18:09:25', '2026-12-20', 1, 1, '2026-12-20 22:09:25', '2026-12-20 22:29:18'),
(3, 'V3', 1, 3, '456456 LP', 'CRÉDITO', 114.00, 0.00, 0, 114.00, 0.00, 64.00, '2026-12-20', '18:50:52', '2026-12-20', 1, 1, '2026-12-20 22:50:52', '2026-12-20 22:52:30');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta_cobros`
--

CREATE TABLE `venta_cobros` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `venta_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `venta_cobros`
--

INSERT INTO `venta_cobros` (`id`, `sucursal_id`, `venta_id`, `cliente_id`, `monto`, `fecha`, `hora`, `user_id`, `created_at`, `updated_at`) VALUES
(2, 1, 2, 2, 100.00, '2026-12-20', '18:29:18', 1, '2026-12-20 22:29:18', '2026-12-20 22:29:18'),
(4, 1, 3, 3, 50.00, '2026-12-20', '18:52:30', 1, '2026-12-20 22:52:30', '2026-12-20 22:52:30');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta_detalles`
--

CREATE TABLE `venta_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_id` bigint UNSIGNED NOT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `precio` decimal(24,2) NOT NULL,
  `descuento_uni` decimal(24,2) NOT NULL,
  `porcen_du` double(11,7) NOT NULL,
  `descuento_promocion` decimal(24,2) NOT NULL DEFAULT '0.00',
  `porcen_promocion` double(11,7) NOT NULL DEFAULT '0.0000000',
  `tm_descuento_uni` decimal(24,2) NOT NULL DEFAULT '0.00',
  `tp_descuento_uni` double(11,7) NOT NULL DEFAULT '0.0000000',
  `descuento_total` decimal(24,2) NOT NULL,
  `porcen_dt` double(11,7) NOT NULL,
  `precio_uni` decimal(24,2) NOT NULL,
  `precio_total` decimal(24,2) NOT NULL,
  `total_sd` decimal(24,2) NOT NULL,
  `total_uni` decimal(24,2) NOT NULL,
  `desc_final_monto` decimal(24,2) NOT NULL DEFAULT '0.00',
  `desc_final_porcentaje` double(11,7) NOT NULL DEFAULT '0.0000000',
  `costo_total` decimal(24,2) NOT NULL,
  `total` decimal(24,2) NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `venta_detalles`
--

INSERT INTO `venta_detalles` (`id`, `venta_id`, `producto_id`, `cantidad`, `precio`, `descuento_uni`, `porcen_du`, `descuento_promocion`, `porcen_promocion`, `tm_descuento_uni`, `tp_descuento_uni`, `descuento_total`, `porcen_dt`, `precio_uni`, `precio_total`, `total_sd`, `total_uni`, `desc_final_monto`, `desc_final_porcentaje`, `costo_total`, `total`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 2, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-20 22:09:25', '2026-12-20 22:09:25'),
(3, 3, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-20 22:50:52', '2026-12-20 22:50:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta_lotes`
--

CREATE TABLE `venta_lotes` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_id` bigint UNSIGNED NOT NULL,
  `venta_detalle_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED NOT NULL,
  `ingreso_recepcion_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `costo_unitario` decimal(24,2) NOT NULL,
  `costo_total` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta_metodos`
--

CREATE TABLE `venta_metodos` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_id` bigint UNSIGNED NOT NULL,
  `metodo_pago_id` bigint UNSIGNED NOT NULL,
  `monto` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `venta_metodos`
--

INSERT INTO `venta_metodos` (`id`, `venta_id`, `metodo_pago_id`, `monto`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 114.00, '2026-12-20 21:56:43', '2026-12-20 21:56:43'),
(2, 2, 2, 14.00, '2026-12-20 22:09:25', '2026-12-20 22:09:25');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `apertura_cajas`
--
ALTER TABLE `apertura_cajas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `aperturas_caja_unica_activa` (`caja_abierta_id`),
  ADD KEY `apertura_cajas_caja_id_foreign` (`caja_id`),
  ADD KEY `apertura_cajas_user_cierre_id_foreign` (`user_cierre_id`),
  ADD KEY `apertura_cajas_sucursal_id_status_index` (`sucursal_id`,`status`),
  ADD KEY `apertura_cajas_user_id_status_index` (`user_id`,`status`);

--
-- Indices de la tabla `asistencias`
--
ALTER TABLE `asistencias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `asistencias_inscripcion_fecha_unique` (`inscripcion_id`,`fecha`),
  ADD KEY `asistencias_user_id_foreign` (`user_id`),
  ADD KEY `asistencias_cliente_id_fecha_index` (`cliente_id`,`fecha`),
  ADD KEY `asistencias_sucursal_id_fecha_index` (`sucursal_id`,`fecha`),
  ADD KEY `asistencias_cliente_servicio_id_foreign` (`cliente_servicio_id`);

--
-- Indices de la tabla `cajas`
--
ALTER TABLE `cajas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cajas_sucursal_id_status_index` (`sucursal_id`,`status`);

--
-- Indices de la tabla `categorias`
--
ALTER TABLE `categorias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `categorias_nombre_unique` (`nombre`);

--
-- Indices de la tabla `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `clientes_ci_ci_exp_unique` (`ci`,`ci_exp`),
  ADD KEY `clientes_user_id_foreign` (`user_id`),
  ADD KEY `clientes_status_ci_index` (`status`,`ci`),
  ADD KEY `clientes_status_paterno_index` (`status`,`paterno`),
  ADD KEY `clientes_status_fecha_registro_index` (`status`,`fecha_registro`);

--
-- Indices de la tabla `cliente_servicios`
--
ALTER TABLE `cliente_servicios`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cliente_servicios_venta_detalle_id_foreign` (`venta_detalle_id`),
  ADD KEY `cliente_servicios_cliente_id_estado_index` (`cliente_id`,`estado`),
  ADD KEY `cliente_servicios_producto_id_estado_index` (`producto_id`,`estado`),
  ADD KEY `cliente_servicios_fecha_fin_index` (`fecha_fin`),
  ADD KEY `cliente_servicios_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `cliente_servicios_user_cliente_id_foreign` (`user_cliente_id`),
  ADD KEY `cliente_servicios_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `cobro_metodos`
--
ALTER TABLE `cobro_metodos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cobro_metodos_venta_cobro_id_foreign` (`venta_cobro_id`),
  ADD KEY `cobro_metodos_metodo_pago_id_foreign` (`metodo_pago_id`);

--
-- Indices de la tabla `configuracions`
--
ALTER TABLE `configuracions`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `detalle_promocions`
--
ALTER TABLE `detalle_promocions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `detalle_promocions_venta_detalle_id_foreign` (`venta_detalle_id`),
  ADD KEY `detalle_promocions_promocion_id_foreign` (`promocion_id`);

--
-- Indices de la tabla `disciplinas`
--
ALTER TABLE `disciplinas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `disciplina_plans`
--
ALTER TABLE `disciplina_plans`
  ADD PRIMARY KEY (`id`),
  ADD KEY `disciplina_plans_disciplina_id_foreign` (`disciplina_id`),
  ADD KEY `disciplina_plans_producto_id_foreign` (`producto_id`);

--
-- Indices de la tabla `historial_accions`
--
ALTER TABLE `historial_accions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `historial_accions_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `ingreso_detalles`
--
ALTER TABLE `ingreso_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_detalles_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_detalles_tipo_ingreso_id_foreign` (`tipo_ingreso_id`),
  ADD KEY `ingreso_detalles_producto_id_foreign` (`producto_id`),
  ADD KEY `ingreso_detalles_sucursal_id_foreign` (`sucursal_id`);

--
-- Indices de la tabla `ingreso_faltantes`
--
ALTER TABLE `ingreso_faltantes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_faltantes_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_faltantes_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `ingreso_faltantes_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `ingreso_metodos`
--
ALTER TABLE `ingreso_metodos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_metodos_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_metodos_metodo_pago_id_foreign` (`metodo_pago_id`);

--
-- Indices de la tabla `ingreso_pagos`
--
ALTER TABLE `ingreso_pagos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_pagos_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `ingreso_pagos_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_pagos_proveedor_id_foreign` (`proveedor_id`),
  ADD KEY `ingreso_pagos_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `ingreso_pago_metodos`
--
ALTER TABLE `ingreso_pago_metodos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_pago_metodos_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_pago_metodos_ingreso_pago_id_foreign` (`ingreso_pago_id`),
  ADD KEY `ingreso_pago_metodos_metodo_pago_id_foreign` (`metodo_pago_id`);

--
-- Indices de la tabla `ingreso_productos`
--
ALTER TABLE `ingreso_productos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `codigo` (`codigo`),
  ADD KEY `ingreso_productos_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `ingreso_productos_tipo_ingreso_id_foreign` (`tipo_ingreso_id`),
  ADD KEY `ingreso_productos_proveedor_id_foreign` (`proveedor_id`);

--
-- Indices de la tabla `ingreso_recepcions`
--
ALTER TABLE `ingreso_recepcions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ingreso_recepcions_ingreso_producto_id_foreign` (`ingreso_producto_id`),
  ADD KEY `ingreso_recepcions_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `ingreso_recepcions_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `ingreso_recepcions_producto_id_foreign` (`producto_id`),
  ADD KEY `ingreso_recepcions_user_id_foreign` (`user_id`),
  ADD KEY `ingreso_recepcions_traspaso_detalle_id` (`traspaso_detalle_id`);

--
-- Indices de la tabla `inscripcions`
--
ALTER TABLE `inscripcions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `inscripcions_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `inscripcions_user_cliente_id_foreign` (`user_cliente_id`),
  ADD KEY `inscripcions_cliente_id_foreign` (`cliente_id`),
  ADD KEY `inscripcions_producto_id_foreign` (`producto_id`),
  ADD KEY `inscripcions_venta_detalle_id_foreign` (`venta_detalle_id`),
  ADD KEY `inscripcions_user_id_foreign` (`user_id`),
  ADD KEY `fk_inscripcions_origen` (`inscripcion_origen_id`);

--
-- Indices de la tabla `inscripcion_pausas`
--
ALTER TABLE `inscripcion_pausas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `inscripcion_pausas_user_id_foreign` (`user_id`),
  ADD KEY `inscripcion_pausas_user_aplicacion_id_foreign` (`user_aplicacion_id`),
  ADD KEY `inscripcion_pausas_inscripcion_id_estado_index` (`inscripcion_id`,`estado`),
  ADD KEY `inscripcion_pausas_estado_fecha_inicio_index` (`estado`,`fecha_inicio`);

--
-- Indices de la tabla `kardex_productos`
--
ALTER TABLE `kardex_productos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `kardex_productos_producto_id_foreign` (`producto_id`),
  ADD KEY `kardex_productos_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `kardex_productos_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `kardex_productos_user_id_foreign` (`user_id`),
  ADD KEY `kardex_productos_ingreso_recepcion_id_foreign` (`ingreso_recepcion_id`);

--
-- Indices de la tabla `marcas`
--
ALTER TABLE `marcas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `marcas_nombre_unique` (`nombre`);

--
-- Indices de la tabla `metodo_pagos`
--
ALTER TABLE `metodo_pagos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `modulos`
--
ALTER TABLE `modulos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `movimiento_cajas`
--
ALTER TABLE `movimiento_cajas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `movimiento_cajas_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `movimiento_cajas_user_id_foreign` (`user_id`),
  ADD KEY `idx_movimiento_cajas_apertura_caja_id` (`apertura_caja_id`);

--
-- Indices de la tabla `movimiento_metodos`
--
ALTER TABLE `movimiento_metodos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `movimiento_metodos_movimiento_caja_id_foreign` (`movimiento_caja_id`),
  ADD KEY `movimiento_metodos_metodo_pago_id_foreign` (`metodo_pago_id`);

--
-- Indices de la tabla `notificacions`
--
ALTER TABLE `notificacions`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `notificacion_users`
--
ALTER TABLE `notificacion_users`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notificacion_users_notificacion_id_foreign` (`notificacion_id`),
  ADD KEY `notificacion_users_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `permisos`
--
ALTER TABLE `permisos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `permisos_role_id_foreign` (`role_id`),
  ADD KEY `permisos_modulo_id_foreign` (`modulo_id`);

--
-- Indices de la tabla `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `productos_codigo_unique` (`codigo`),
  ADD UNIQUE KEY `productos_nombre_unique` (`nombre`),
  ADD KEY `productos_categoria_id_foreign` (`categoria_id`),
  ADD KEY `productos_marca_id_foreign` (`marca_id`),
  ADD KEY `productos_unidad_medida_id_foreign` (`unidad_medida_id`);

--
-- Indices de la tabla `producto_promocions`
--
ALTER TABLE `producto_promocions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_promocion_producto` (`promocion_id`,`producto_id`),
  ADD KEY `producto_promocions_producto_id_foreign` (`producto_id`),
  ADD KEY `producto_promocions_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `producto_sucursals`
--
ALTER TABLE `producto_sucursals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `producto_sucursals_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `producto_sucursals_producto_id_foreign` (`producto_id`);

--
-- Indices de la tabla `proformas`
--
ALTER TABLE `proformas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `proformas_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `proformas_cliente_id_foreign` (`cliente_id`),
  ADD KEY `proformas_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `proforma_detalles`
--
ALTER TABLE `proforma_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `proforma_detalles_proforma_id_foreign` (`proforma_id`),
  ADD KEY `proforma_detalles_producto_id_foreign` (`producto_id`);

--
-- Indices de la tabla `promocions`
--
ALTER TABLE `promocions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `promocions_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `proveedors`
--
ALTER TABLE `proveedors`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `salida_detalles`
--
ALTER TABLE `salida_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `salida_detalles_salida_producto_id_foreign` (`salida_producto_id`),
  ADD KEY `salida_detalles_tipo_salida_id_foreign` (`tipo_salida_id`),
  ADD KEY `salida_detalles_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `salida_detalles_producto_id_foreign` (`producto_id`),
  ADD KEY `salida_detalles_ingreso_recepcion_id_foreign` (`ingreso_recepcion_id`);

--
-- Indices de la tabla `salida_productos`
--
ALTER TABLE `salida_productos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `salida_productos_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `salida_productos_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `sucursals`
--
ALTER TABLE `sucursals`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `telescope_entries`
--
ALTER TABLE `telescope_entries`
  ADD PRIMARY KEY (`sequence`),
  ADD UNIQUE KEY `telescope_entries_uuid_unique` (`uuid`),
  ADD KEY `telescope_entries_batch_id_index` (`batch_id`),
  ADD KEY `telescope_entries_family_hash_index` (`family_hash`),
  ADD KEY `telescope_entries_created_at_index` (`created_at`),
  ADD KEY `telescope_entries_type_should_display_on_index_index` (`type`,`should_display_on_index`);

--
-- Indices de la tabla `telescope_entries_tags`
--
ALTER TABLE `telescope_entries_tags`
  ADD PRIMARY KEY (`entry_uuid`,`tag`),
  ADD KEY `telescope_entries_tags_tag_index` (`tag`);

--
-- Indices de la tabla `telescope_monitoring`
--
ALTER TABLE `telescope_monitoring`
  ADD PRIMARY KEY (`tag`);

--
-- Indices de la tabla `tipo_ingresos`
--
ALTER TABLE `tipo_ingresos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `tipo_salidas`
--
ALTER TABLE `tipo_salidas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `traspasos`
--
ALTER TABLE `traspasos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `traspasos_codigo_unique` (`codigo`),
  ADD KEY `traspasos_sucursal_origen_id_foreign` (`sucursal_origen_id`),
  ADD KEY `traspasos_sucursal_destino_id_foreign` (`sucursal_destino_id`),
  ADD KEY `traspasos_user_id_foreign` (`user_id`),
  ADD KEY `traspasos_user_verifico_id_foreign` (`user_verifico_id`);

--
-- Indices de la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `traspaso_detalles_traspaso_id_foreign` (`traspaso_id`),
  ADD KEY `traspaso_detalles_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `traspaso_detalles_producto_id_foreign` (`producto_id`),
  ADD KEY `traspaso_detalles_ingreso_recepcion_id_foreign` (`ingreso_recepcion_id`),
  ADD KEY `traspaso_detalles_ingreso_recepcion_destino_id_foreign` (`ingreso_recepcion_destino_id`);

--
-- Indices de la tabla `unidad_medidas`
--
ALTER TABLE `unidad_medidas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unidad_medidas_nombre_unique` (`nombre`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ci_ci_exp_unique` (`ci`,`ci_exp`),
  ADD UNIQUE KEY `users_usuario_unique` (`usuario`),
  ADD UNIQUE KEY `users_codigo_unique` (`codigo`),
  ADD KEY `users_role_id_foreign` (`role_id`);

--
-- Indices de la tabla `user_sucursals`
--
ALTER TABLE `user_sucursals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_sucursals_user_id_foreign` (`user_id`),
  ADD KEY `user_sucursals_sucursal_id_foreign` (`sucursal_id`);

--
-- Indices de la tabla `ventas`
--
ALTER TABLE `ventas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ventas_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `ventas_cliente_id_foreign` (`cliente_id`),
  ADD KEY `ventas_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `venta_cobros`
--
ALTER TABLE `venta_cobros`
  ADD PRIMARY KEY (`id`),
  ADD KEY `venta_cobros_sucursal_id_foreign` (`sucursal_id`),
  ADD KEY `venta_cobros_venta_id_foreign` (`venta_id`),
  ADD KEY `venta_cobros_cliente_id_foreign` (`cliente_id`),
  ADD KEY `venta_cobros_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `venta_detalles`
--
ALTER TABLE `venta_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `venta_detalles_venta_id_foreign` (`venta_id`),
  ADD KEY `venta_detalles_producto_id_foreign` (`producto_id`);

--
-- Indices de la tabla `venta_lotes`
--
ALTER TABLE `venta_lotes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `venta_lotes_venta_id_foreign` (`venta_id`),
  ADD KEY `venta_lotes_venta_detalle_id_foreign` (`venta_detalle_id`),
  ADD KEY `venta_lotes_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `venta_lotes_ingreso_recepcion_id_foreign` (`ingreso_recepcion_id`);

--
-- Indices de la tabla `venta_metodos`
--
ALTER TABLE `venta_metodos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `venta_metodos_venta_id_foreign` (`venta_id`),
  ADD KEY `venta_metodos_metodo_pago_id_foreign` (`metodo_pago_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `apertura_cajas`
--
ALTER TABLE `apertura_cajas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `asistencias`
--
ALTER TABLE `asistencias`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `cajas`
--
ALTER TABLE `cajas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `categorias`
--
ALTER TABLE `categorias`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `cliente_servicios`
--
ALTER TABLE `cliente_servicios`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `cobro_metodos`
--
ALTER TABLE `cobro_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `configuracions`
--
ALTER TABLE `configuracions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `detalle_promocions`
--
ALTER TABLE `detalle_promocions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `disciplinas`
--
ALTER TABLE `disciplinas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `disciplina_plans`
--
ALTER TABLE `disciplina_plans`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `historial_accions`
--
ALTER TABLE `historial_accions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT de la tabla `ingreso_detalles`
--
ALTER TABLE `ingreso_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `ingreso_faltantes`
--
ALTER TABLE `ingreso_faltantes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ingreso_metodos`
--
ALTER TABLE `ingreso_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ingreso_pagos`
--
ALTER TABLE `ingreso_pagos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `ingreso_pago_metodos`
--
ALTER TABLE `ingreso_pago_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `ingreso_productos`
--
ALTER TABLE `ingreso_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `ingreso_recepcions`
--
ALTER TABLE `ingreso_recepcions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `inscripcions`
--
ALTER TABLE `inscripcions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `inscripcion_pausas`
--
ALTER TABLE `inscripcion_pausas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `kardex_productos`
--
ALTER TABLE `kardex_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `marcas`
--
ALTER TABLE `marcas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `metodo_pagos`
--
ALTER TABLE `metodo_pagos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=55;

--
-- AUTO_INCREMENT de la tabla `modulos`
--
ALTER TABLE `modulos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `movimiento_cajas`
--
ALTER TABLE `movimiento_cajas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `movimiento_metodos`
--
ALTER TABLE `movimiento_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `notificacions`
--
ALTER TABLE `notificacions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `notificacion_users`
--
ALTER TABLE `notificacion_users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `permisos`
--
ALTER TABLE `permisos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `productos`
--
ALTER TABLE `productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `producto_promocions`
--
ALTER TABLE `producto_promocions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `producto_sucursals`
--
ALTER TABLE `producto_sucursals`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `proformas`
--
ALTER TABLE `proformas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `proforma_detalles`
--
ALTER TABLE `proforma_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `promocions`
--
ALTER TABLE `promocions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `proveedors`
--
ALTER TABLE `proveedors`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `roles`
--
ALTER TABLE `roles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `salida_detalles`
--
ALTER TABLE `salida_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `salida_productos`
--
ALTER TABLE `salida_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `sucursals`
--
ALTER TABLE `sucursals`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `telescope_entries`
--
ALTER TABLE `telescope_entries`
  MODIFY `sequence` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `tipo_ingresos`
--
ALTER TABLE `tipo_ingresos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT de la tabla `tipo_salidas`
--
ALTER TABLE `tipo_salidas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `traspasos`
--
ALTER TABLE `traspasos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `unidad_medidas`
--
ALTER TABLE `unidad_medidas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `user_sucursals`
--
ALTER TABLE `user_sucursals`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `venta_cobros`
--
ALTER TABLE `venta_cobros`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `venta_detalles`
--
ALTER TABLE `venta_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `venta_lotes`
--
ALTER TABLE `venta_lotes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `venta_metodos`
--
ALTER TABLE `venta_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `apertura_cajas`
--
ALTER TABLE `apertura_cajas`
  ADD CONSTRAINT `apertura_cajas_caja_id_foreign` FOREIGN KEY (`caja_id`) REFERENCES `cajas` (`id`),
  ADD CONSTRAINT `apertura_cajas_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `apertura_cajas_user_cierre_id_foreign` FOREIGN KEY (`user_cierre_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `apertura_cajas_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `asistencias`
--
ALTER TABLE `asistencias`
  ADD CONSTRAINT `asistencias_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  ADD CONSTRAINT `asistencias_cliente_servicio_id_foreign` FOREIGN KEY (`cliente_servicio_id`) REFERENCES `cliente_servicios` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `asistencias_inscripcion_id_foreign` FOREIGN KEY (`inscripcion_id`) REFERENCES `inscripcions` (`id`),
  ADD CONSTRAINT `asistencias_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `asistencias_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `cajas`
--
ALTER TABLE `cajas`
  ADD CONSTRAINT `cajas_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`);

--
-- Filtros para la tabla `clientes`
--
ALTER TABLE `clientes`
  ADD CONSTRAINT `clientes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `cliente_servicios`
--
ALTER TABLE `cliente_servicios`
  ADD CONSTRAINT `cliente_servicios_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `cliente_servicios_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `cliente_servicios_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `cliente_servicios_user_cliente_id_foreign` FOREIGN KEY (`user_cliente_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `cliente_servicios_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `cliente_servicios_venta_detalle_id_foreign` FOREIGN KEY (`venta_detalle_id`) REFERENCES `venta_detalles` (`id`) ON DELETE RESTRICT;

--
-- Filtros para la tabla `cobro_metodos`
--
ALTER TABLE `cobro_metodos`
  ADD CONSTRAINT `cobro_metodos_metodo_pago_id_foreign` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodo_pagos` (`id`),
  ADD CONSTRAINT `cobro_metodos_venta_cobro_id_foreign` FOREIGN KEY (`venta_cobro_id`) REFERENCES `venta_cobros` (`id`);

--
-- Filtros para la tabla `detalle_promocions`
--
ALTER TABLE `detalle_promocions`
  ADD CONSTRAINT `detalle_promocions_promocion_id_foreign` FOREIGN KEY (`promocion_id`) REFERENCES `promocions` (`id`),
  ADD CONSTRAINT `detalle_promocions_venta_detalle_id_foreign` FOREIGN KEY (`venta_detalle_id`) REFERENCES `venta_detalles` (`id`);

--
-- Filtros para la tabla `disciplina_plans`
--
ALTER TABLE `disciplina_plans`
  ADD CONSTRAINT `disciplina_plans_disciplina_id_foreign` FOREIGN KEY (`disciplina_id`) REFERENCES `disciplinas` (`id`),
  ADD CONSTRAINT `disciplina_plans_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`);

--
-- Filtros para la tabla `historial_accions`
--
ALTER TABLE `historial_accions`
  ADD CONSTRAINT `historial_accions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `ingreso_detalles`
--
ALTER TABLE `ingreso_detalles`
  ADD CONSTRAINT `ingreso_detalles_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_detalles_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `ingreso_detalles_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `ingreso_detalles_tipo_ingreso_id_foreign` FOREIGN KEY (`tipo_ingreso_id`) REFERENCES `tipo_ingresos` (`id`);

--
-- Filtros para la tabla `ingreso_faltantes`
--
ALTER TABLE `ingreso_faltantes`
  ADD CONSTRAINT `ingreso_faltantes_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `ingreso_faltantes_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_faltantes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `ingreso_metodos`
--
ALTER TABLE `ingreso_metodos`
  ADD CONSTRAINT `ingreso_metodos_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_metodos_metodo_pago_id_foreign` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodo_pagos` (`id`);

--
-- Filtros para la tabla `ingreso_pagos`
--
ALTER TABLE `ingreso_pagos`
  ADD CONSTRAINT `ingreso_pagos_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_pagos_proveedor_id_foreign` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedors` (`id`),
  ADD CONSTRAINT `ingreso_pagos_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `ingreso_pagos_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `ingreso_pago_metodos`
--
ALTER TABLE `ingreso_pago_metodos`
  ADD CONSTRAINT `ingreso_pago_metodos_ingreso_pago_id_foreign` FOREIGN KEY (`ingreso_pago_id`) REFERENCES `ingreso_pagos` (`id`),
  ADD CONSTRAINT `ingreso_pago_metodos_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_pago_metodos_metodo_pago_id_foreign` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodo_pagos` (`id`);

--
-- Filtros para la tabla `ingreso_productos`
--
ALTER TABLE `ingreso_productos`
  ADD CONSTRAINT `ingreso_productos_proveedor_id_foreign` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedors` (`id`),
  ADD CONSTRAINT `ingreso_productos_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `ingreso_productos_tipo_ingreso_id_foreign` FOREIGN KEY (`tipo_ingreso_id`) REFERENCES `tipo_ingresos` (`id`);

--
-- Filtros para la tabla `ingreso_recepcions`
--
ALTER TABLE `ingreso_recepcions`
  ADD CONSTRAINT `ingreso_recepcions_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `ingreso_recepcions_ingreso_producto_id_foreign` FOREIGN KEY (`ingreso_producto_id`) REFERENCES `ingreso_productos` (`id`),
  ADD CONSTRAINT `ingreso_recepcions_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `ingreso_recepcions_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `ingreso_recepcions_traspaso_detalle_id` FOREIGN KEY (`traspaso_detalle_id`) REFERENCES `traspaso_detalles` (`id`),
  ADD CONSTRAINT `ingreso_recepcions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `inscripcions`
--
ALTER TABLE `inscripcions`
  ADD CONSTRAINT `fk_inscripcions_origen` FOREIGN KEY (`inscripcion_origen_id`) REFERENCES `inscripcions` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `inscripcions_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  ADD CONSTRAINT `inscripcions_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `inscripcions_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `inscripcions_user_cliente_id_foreign` FOREIGN KEY (`user_cliente_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `inscripcions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `inscripcions_venta_detalle_id_foreign` FOREIGN KEY (`venta_detalle_id`) REFERENCES `venta_detalles` (`id`);

--
-- Filtros para la tabla `inscripcion_pausas`
--
ALTER TABLE `inscripcion_pausas`
  ADD CONSTRAINT `inscripcion_pausas_inscripcion_id_foreign` FOREIGN KEY (`inscripcion_id`) REFERENCES `inscripcions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `inscripcion_pausas_user_aplicacion_id_foreign` FOREIGN KEY (`user_aplicacion_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `inscripcion_pausas_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `kardex_productos`
--
ALTER TABLE `kardex_productos`
  ADD CONSTRAINT `kardex_productos_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `kardex_productos_ingreso_recepcion_id_foreign` FOREIGN KEY (`ingreso_recepcion_id`) REFERENCES `ingreso_recepcions` (`id`),
  ADD CONSTRAINT `kardex_productos_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `kardex_productos_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `kardex_productos_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `movimiento_cajas`
--
ALTER TABLE `movimiento_cajas`
  ADD CONSTRAINT `movimiento_cajas_apertura_caja_id_foreign` FOREIGN KEY (`apertura_caja_id`) REFERENCES `apertura_cajas` (`id`),
  ADD CONSTRAINT `movimiento_cajas_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `movimiento_cajas_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `movimiento_metodos`
--
ALTER TABLE `movimiento_metodos`
  ADD CONSTRAINT `movimiento_metodos_metodo_pago_id_foreign` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodo_pagos` (`id`),
  ADD CONSTRAINT `movimiento_metodos_movimiento_caja_id_foreign` FOREIGN KEY (`movimiento_caja_id`) REFERENCES `movimiento_cajas` (`id`);

--
-- Filtros para la tabla `notificacion_users`
--
ALTER TABLE `notificacion_users`
  ADD CONSTRAINT `notificacion_users_notificacion_id_foreign` FOREIGN KEY (`notificacion_id`) REFERENCES `notificacions` (`id`),
  ADD CONSTRAINT `notificacion_users_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `permisos`
--
ALTER TABLE `permisos`
  ADD CONSTRAINT `permisos_modulo_id_foreign` FOREIGN KEY (`modulo_id`) REFERENCES `modulos` (`id`),
  ADD CONSTRAINT `permisos_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);

--
-- Filtros para la tabla `productos`
--
ALTER TABLE `productos`
  ADD CONSTRAINT `productos_categoria_id_foreign` FOREIGN KEY (`categoria_id`) REFERENCES `categorias` (`id`),
  ADD CONSTRAINT `productos_marca_id_foreign` FOREIGN KEY (`marca_id`) REFERENCES `marcas` (`id`),
  ADD CONSTRAINT `productos_unidad_medida_id_foreign` FOREIGN KEY (`unidad_medida_id`) REFERENCES `unidad_medidas` (`id`);

--
-- Filtros para la tabla `producto_promocions`
--
ALTER TABLE `producto_promocions`
  ADD CONSTRAINT `producto_promocions_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `producto_promocions_promocion_id_foreign` FOREIGN KEY (`promocion_id`) REFERENCES `promocions` (`id`),
  ADD CONSTRAINT `producto_promocions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `producto_sucursals`
--
ALTER TABLE `producto_sucursals`
  ADD CONSTRAINT `producto_sucursals_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `producto_sucursals_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`);

--
-- Filtros para la tabla `proformas`
--
ALTER TABLE `proformas`
  ADD CONSTRAINT `proformas_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  ADD CONSTRAINT `proformas_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `proformas_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `proforma_detalles`
--
ALTER TABLE `proforma_detalles`
  ADD CONSTRAINT `proforma_detalles_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `proforma_detalles_proforma_id_foreign` FOREIGN KEY (`proforma_id`) REFERENCES `proformas` (`id`);

--
-- Filtros para la tabla `promocions`
--
ALTER TABLE `promocions`
  ADD CONSTRAINT `promocions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `salida_detalles`
--
ALTER TABLE `salida_detalles`
  ADD CONSTRAINT `salida_detalles_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `salida_detalles_ingreso_recepcion_id_foreign` FOREIGN KEY (`ingreso_recepcion_id`) REFERENCES `ingreso_recepcions` (`id`),
  ADD CONSTRAINT `salida_detalles_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `salida_detalles_salida_producto_id_foreign` FOREIGN KEY (`salida_producto_id`) REFERENCES `salida_productos` (`id`),
  ADD CONSTRAINT `salida_detalles_tipo_salida_id_foreign` FOREIGN KEY (`tipo_salida_id`) REFERENCES `tipo_salidas` (`id`);

--
-- Filtros para la tabla `salida_productos`
--
ALTER TABLE `salida_productos`
  ADD CONSTRAINT `salida_productos_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `salida_productos_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `telescope_entries_tags`
--
ALTER TABLE `telescope_entries_tags`
  ADD CONSTRAINT `telescope_entries_tags_entry_uuid_foreign` FOREIGN KEY (`entry_uuid`) REFERENCES `telescope_entries` (`uuid`) ON DELETE CASCADE;

--
-- Filtros para la tabla `traspasos`
--
ALTER TABLE `traspasos`
  ADD CONSTRAINT `traspasos_sucursal_destino_id_foreign` FOREIGN KEY (`sucursal_destino_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `traspasos_sucursal_origen_id_foreign` FOREIGN KEY (`sucursal_origen_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `traspasos_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `traspasos_user_verifico_id_foreign` FOREIGN KEY (`user_verifico_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  ADD CONSTRAINT `traspaso_detalles_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `traspaso_detalles_ingreso_recepcion_destino_id_foreign` FOREIGN KEY (`ingreso_recepcion_destino_id`) REFERENCES `ingreso_recepcions` (`id`),
  ADD CONSTRAINT `traspaso_detalles_ingreso_recepcion_id_foreign` FOREIGN KEY (`ingreso_recepcion_id`) REFERENCES `ingreso_recepcions` (`id`),
  ADD CONSTRAINT `traspaso_detalles_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `traspaso_detalles_traspaso_id_foreign` FOREIGN KEY (`traspaso_id`) REFERENCES `traspasos` (`id`);

--
-- Filtros para la tabla `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);

--
-- Filtros para la tabla `user_sucursals`
--
ALTER TABLE `user_sucursals`
  ADD CONSTRAINT `user_sucursals_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `user_sucursals_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `ventas`
--
ALTER TABLE `ventas`
  ADD CONSTRAINT `ventas_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  ADD CONSTRAINT `ventas_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `ventas_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `venta_cobros`
--
ALTER TABLE `venta_cobros`
  ADD CONSTRAINT `venta_cobros_cliente_id_foreign` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  ADD CONSTRAINT `venta_cobros_sucursal_id_foreign` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursals` (`id`),
  ADD CONSTRAINT `venta_cobros_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `venta_cobros_venta_id_foreign` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`);

--
-- Filtros para la tabla `venta_detalles`
--
ALTER TABLE `venta_detalles`
  ADD CONSTRAINT `venta_detalles_producto_id_foreign` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  ADD CONSTRAINT `venta_detalles_venta_id_foreign` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`);

--
-- Filtros para la tabla `venta_lotes`
--
ALTER TABLE `venta_lotes`
  ADD CONSTRAINT `venta_lotes_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
  ADD CONSTRAINT `venta_lotes_ingreso_recepcion_id_foreign` FOREIGN KEY (`ingreso_recepcion_id`) REFERENCES `ingreso_recepcions` (`id`),
  ADD CONSTRAINT `venta_lotes_venta_detalle_id_foreign` FOREIGN KEY (`venta_detalle_id`) REFERENCES `venta_detalles` (`id`),
  ADD CONSTRAINT `venta_lotes_venta_id_foreign` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`);

--
-- Filtros para la tabla `venta_metodos`
--
ALTER TABLE `venta_metodos`
  ADD CONSTRAINT `venta_metodos_metodo_pago_id_foreign` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodo_pagos` (`id`),
  ADD CONSTRAINT `venta_metodos_venta_id_foreign` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
