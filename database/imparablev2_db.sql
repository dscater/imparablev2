-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 17-12-2026 a las 16:03:37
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
(1, 1, 1, 1, 1, '2026-12-08', '09:07:31', 0.00, '2026-12-09', '09:12:52', 190.00, 0.00, 175.00, 175.00, 0.00, 'primera apertura', NULL, 0, '2026-12-08 13:07:31', '2026-12-09 13:12:52'),
(2, 1, 1, 1, 1, '2026-12-09', '09:25:54', 175.00, '2026-12-09', '09:26:45', 0.00, 0.00, 175.00, 175.00, 0.00, 'apertura miercoles', NULL, 0, '2026-12-09 13:25:54', '2026-12-09 13:26:45'),
(3, 1, 1, 1, 1, '2026-12-09', '09:28:12', 175.00, '2026-12-09', '09:52:03', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:28:12', '2026-12-09 13:52:03'),
(4, 1, 1, 1, 1, '2026-12-09', '09:53:28', 175.00, '2026-12-09', '09:53:33', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:53:28', '2026-12-09 13:53:33'),
(5, 1, 1, 1, 1, '2026-12-09', '09:54:00', 175.00, '2026-12-09', '09:54:05', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:54:00', '2026-12-09 13:54:05'),
(6, 1, 1, 1, 1, '2026-12-09', '09:54:47', 175.00, '2026-12-09', '09:54:52', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:54:47', '2026-12-09 13:54:52'),
(7, 1, 1, 1, 1, '2026-12-09', '09:55:14', 175.00, '2026-12-09', '09:55:19', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:55:14', '2026-12-09 13:55:19'),
(8, 1, 1, 1, 1, '2026-12-09', '09:58:26', 175.00, '2026-12-09', '09:58:33', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 13:58:26', '2026-12-09 13:58:33'),
(9, 1, 1, 1, 1, '2026-12-09', '10:00:00', 175.00, '2026-12-09', '10:00:06', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 14:00:00', '2026-12-09 14:00:06'),
(10, 1, 1, 1, 1, '2026-12-09', '10:00:29', 175.00, '2026-12-09', '10:00:34', 0.00, 0.00, 175.00, 175.00, 0.00, NULL, NULL, 0, '2026-12-09 14:00:29', '2026-12-09 14:00:34'),
(11, 1, 1, 1, 1, '2026-12-09', '10:04:36', 175.00, '2026-12-09', '10:06:10', 51.00, 0.00, 226.00, 226.00, 0.00, NULL, NULL, 0, '2026-12-09 14:04:36', '2026-12-09 14:06:10'),
(12, 1, 1, 1, 1, '2026-12-09', '10:06:46', 226.00, '2026-12-09', '10:07:41', 101.00, 0.00, 327.00, 327.00, 0.00, NULL, NULL, 0, '2026-12-09 14:06:46', '2026-12-09 14:07:41'),
(13, 1, 1, 1, 1, '2026-12-09', '10:08:08', 327.00, '2026-12-09', '10:09:33', 123.00, 0.00, 390.00, 390.00, 0.00, NULL, NULL, 0, '2026-12-09 14:08:08', '2026-12-09 14:09:33'),
(14, 1, 1, 1, 1, '2026-12-09', '10:10:12', 390.00, '2026-12-09', '10:11:36', 123.00, 0.00, 453.00, 453.00, 0.00, NULL, NULL, 0, '2026-12-09 14:10:12', '2026-12-09 14:11:36'),
(15, 1, 1, 1, NULL, '2026-12-10', '10:22:31', 453.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-12-10 14:22:31', '2026-12-10 14:22:31');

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
(1, 15, NULL, 1, 1, '2026-12-10', '10:08:31', NULL, NULL, '2026-12-10 14:08:31', '2026-12-10 14:08:31'),
(2, 38, NULL, 4, 1, '2026-12-10', '11:18:19', NULL, NULL, '2026-12-10 15:18:19', '2026-12-10 15:18:19'),
(3, 40, NULL, 13, 1, '2026-12-17', '10:44:49', 1, NULL, '2026-12-17 14:44:49', '2026-12-17 14:44:49'),
(4, NULL, 1, 12, 1, '2026-12-17', '11:02:46', 1, NULL, '2026-12-17 15:02:46', '2026-12-17 15:02:46'),
(5, 39, NULL, 12, 1, '2026-12-17', '11:26:03', 1, NULL, '2026-12-17 15:26:03', '2026-12-17 15:26:03');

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
(1, 'JUAN', 'PERES', 'MAMANI', '123456', 'CB', '2000-11-26', 'LOS PEDREGALES', '67676767', 'MARIA PERES MAMANI', NULL, '78787878', 'victorgonzalo.as@gmail.com', NULL, NULL, '2026-11-18', 1, '2026-11-18 21:12:41', '2026-11-26 15:57:09'),
(2, 'JOSE', 'GONZALES', NULL, '234234', 'LP', '2011-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-25', 1, '2026-11-25 18:30:37', '2026-11-25 18:30:37'),
(3, 'MARIO', 'GONZALES', NULL, '345345', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-10', 1, '2026-12-10 14:57:53', '2026-12-10 14:57:53'),
(4, 'ALEX', 'MARTINEZ', NULL, '876876', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, 'victorgonzalo.as@gmail.com', NULL, NULL, '2026-12-10', 1, '2026-12-10 14:59:25', '2026-12-10 14:59:25'),
(5, 'MARIA', 'MAMANI', 'MAMANI', '456456456', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:05:51', '2026-12-11 14:05:51'),
(6, 'FERNANDO', 'CONDORI', NULL, '567567567', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:06:42', '2026-12-11 14:06:42'),
(7, 'MARTIN', 'CONDORI', NULL, '543312', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:07:39', '2026-12-11 14:07:39'),
(8, 'FRANZ', 'SALINAS', NULL, '987987987', 'LP', '2002-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:09:48', '2026-12-11 14:09:48'),
(9, 'ALEXIS', 'CARVAJAL', NULL, '2323423', 'LP', '2001-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:12:04', '2026-12-11 14:12:04'),
(10, 'GONZALE', 'CONDORI', NULL, '4533433', 'LP', '1999-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:13:27', '2026-12-11 14:13:27'),
(11, 'MARCO', 'CONDORI', NULL, '56456456', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:16:27', '2026-12-11 14:16:27'),
(12, 'JUAN JOSE', 'MARTINEZ', NULL, '45645645645', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-11', 1, '2026-12-11 14:16:52', '2026-12-11 14:16:52'),
(13, 'EVA', 'GONZALES', NULL, '546456', 'LP', '2000-01-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-17', 1, '2026-12-17 14:43:56', '2026-12-17 14:43:56');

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

--
-- Volcado de datos para la tabla `cliente_servicios`
--

INSERT INTO `cliente_servicios` (`id`, `sucursal_id`, `user_cliente_id`, `cliente_id`, `producto_id`, `venta_detalle_id`, `fecha_inicio`, `fecha_fin`, `indefinido`, `sesiones_totales`, `sesiones_utilizadas`, `estado`, `observacion`, `fecha_registro`, `user_id`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 46, 12, 10, 100, '2026-12-12', '2027-01-10', 0, NULL, 0, 1, NULL, '2026-12-11 00:00:00', 1, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36');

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
(2, 37, 2, 'MONTO', NULL, 40.00, '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(21, 79, 3, 'PORCENTAJE', 5, NULL, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(22, 98, 3, 'PORCENTAJE', 5, NULL, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(23, 101, 3, 'PORCENTAJE', 5, NULL, '2026-12-11 14:18:36', '2026-12-11 14:18:36');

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
(1, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN TIPO DE INGRESO', '{\"id\": 2, \"nombre\": \"POR COMPRAS\", \"created_at\": \"2026-11-11T21:35:05.000000Z\", \"updated_at\": \"2026-11-11T21:35:05.000000Z\", \"descripcion\": \"\"}', NULL, 'TIPO DE INGRESOS', '2026-11-11', '17:35:05', '2026-11-11 21:35:05', '2026-11-11 21:35:05'),
(2, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN TIPO DE INGRESO', '{\"id\": 1, \"nombre\": \"POR COMPRAS\", \"created_at\": \"2026-11-11T21:35:30.000000Z\", \"updated_at\": \"2026-11-11T21:35:30.000000Z\", \"descripcion\": \"\"}', NULL, 'TIPO DE INGRESOS', '2026-11-11', '17:35:30', '2026-11-11 21:35:30', '2026-11-11 21:35:30'),
(3, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN TIPO DE SALIDA', '{\"id\": 1, \"nombre\": \"POR PERDIDA\", \"created_at\": \"2026-11-11T21:35:44.000000Z\", \"updated_at\": \"2026-11-11T21:35:44.000000Z\", \"descripcion\": \"\"}', NULL, 'TIPO DE SALIDAS', '2026-11-11', '17:35:44', '2026-11-11 21:35:44', '2026-11-11 21:35:44'),
(4, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN TIPO DE SALIDA', '{\"id\": 2, \"nombre\": \"VENCIMIENTO\", \"created_at\": \"2026-11-11T21:35:51.000000Z\", \"updated_at\": \"2026-11-11T21:35:51.000000Z\", \"descripcion\": \"\"}', NULL, 'TIPO DE SALIDAS', '2026-11-11', '17:35:51', '2026-11-11 21:35:51', '2026-11-11 21:35:51'),
(5, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN ROLE', '{\"id\": 2, \"nombre\": \"ADMINISTRADOR\", \"created_at\": \"2026-11-11T21:47:36.000000Z\", \"updated_at\": \"2026-11-11T21:47:36.000000Z\"}', NULL, 'ROLES', '2026-11-11', '17:47:36', '2026-11-11 21:47:36', '2026-11-11 21:47:36'),
(6, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN ROLE', '{\"id\": 3, \"nombre\": \"RECEPCIONISTA\", \"created_at\": \"2026-11-11T21:47:46.000000Z\", \"updated_at\": \"2026-11-11T21:47:46.000000Z\"}', NULL, 'ROLES', '2026-11-11', '17:47:46', '2026-11-11 21:47:46', '2026-11-11 21:47:46'),
(7, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA SUCURSAL', '{\"id\": 2, \"activo\": \"1\", \"nombre\": \"SUCURSAL 2\", \"created_at\": \"2026-11-11T21:59:37.000000Z\", \"updated_at\": \"2026-11-11T21:59:37.000000Z\", \"fecha_registro\": \"2026-11-11\"}', NULL, 'SUCURSALES', '2026-11-11', '17:59:37', '2026-11-11 21:59:37', '2026-11-11 21:59:37'),
(8, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA SUCURSAL', '{\"id\": 3, \"activo\": \"1\", \"nombre\": \"SUCURSAL 3\", \"created_at\": \"2026-11-11T21:59:44.000000Z\", \"updated_at\": \"2026-11-11T21:59:44.000000Z\", \"fecha_registro\": \"2026-11-11\"}', NULL, 'SUCURSALES', '2026-11-11', '17:59:44', '2026-11-11 21:59:44', '2026-11-11 21:59:44'),
(9, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PROVEEDOR', '{\"id\": 1, \"nombre\": \"PROVEEDOR 1\", \"contacto\": null, \"created_at\": \"2026-11-11T21:59:54.000000Z\", \"updated_at\": \"2026-11-11T21:59:54.000000Z\"}', NULL, 'PROVEEDORES', '2026-11-11', '17:59:54', '2026-11-11 21:59:54', '2026-11-11 21:59:54'),
(10, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PROVEEDOR', '{\"id\": 2, \"nombre\": \"PROVEEDOR 2\", \"contacto\": null, \"created_at\": \"2026-11-11T22:00:01.000000Z\", \"updated_at\": \"2026-11-11T22:00:01.000000Z\"}', NULL, 'PROVEEDORES', '2026-11-11', '18:00:01', '2026-11-11 22:00:01', '2026-11-11 22:00:01'),
(11, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T22:50:13.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-11-11', '18:50:13', '2026-11-11 22:50:13', '2026-11-11 22:50:13'),
(12, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": 3, \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T22:50:13.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES1\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T22:56:58.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', 'USUARIOS', '2026-11-11', '18:56:58', '2026-11-11 22:56:58', '2026-11-11 22:56:58'),
(13, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": 3, \"usuario\": \"JPERES1\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T22:56:58.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:01:16.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', 'USUARIOS', '2026-11-11', '19:01:16', '2026-11-11 23:01:16', '2026-11-11 23:01:16'),
(14, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": 3, \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:01:16.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES1\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:01:22.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', 'USUARIOS', '2026-11-11', '19:01:22', '2026-11-11 23:01:22', '2026-11-11 23:01:22'),
(15, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": 3, \"usuario\": \"JPERES1\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:01:22.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:02:17.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', 'USUARIOS', '2026-11-11', '19:02:17', '2026-11-11 23:02:17', '2026-11-11 23:02:17'),
(16, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN USUARIO', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": 3, \"usuario\": \"JPERES\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:02:17.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', '{\"ci\": \"123456\", \"id\": 2, \"fono\": \"67676767\", \"foto\": \"2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg\", \"tipo\": \"EMPLEADO\", \"acceso\": \"1\", \"ci_exp\": \"LP\", \"codigo\": null, \"correo\": \"juan@gmail.com\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": \"3\", \"usuario\": \"JPERES1\", \"created_at\": \"2026-11-11T22:50:13.000000Z\", \"updated_at\": \"2026-11-11T23:02:54.000000Z\", \"fecha_registro\": \"2026-11-11\", \"sucursal_todos\": 0}', 'USUARIOS', '2026-11-11', '19:02:54', '2026-11-11 23:02:54', '2026-11-11 23:02:54'),
(17, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA SUCURSAL', '{\"id\": 3, \"dir\": null, \"fono\": null, \"activo\": 1, \"nombre\": \"SUCURSAL 3\", \"created_at\": \"2026-11-11T21:59:44.000000Z\", \"updated_at\": \"2026-11-11T21:59:44.000000Z\", \"fecha_registro\": \"2026-11-11\"}', '{\"id\": 3, \"dir\": null, \"fono\": null, \"activo\": \"0\", \"nombre\": \"SUCURSAL 3\", \"created_at\": \"2026-11-11T21:59:44.000000Z\", \"updated_at\": \"2026-11-11T23:04:04.000000Z\", \"fecha_registro\": \"2026-11-11\"}', 'SUCURSALES', '2026-11-11', '19:04:04', '2026-11-11 23:04:04', '2026-11-11 23:04:04'),
(18, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA SUCURSAL', '{\"id\": 3, \"dir\": null, \"fono\": null, \"activo\": 0, \"nombre\": \"SUCURSAL 3\", \"created_at\": \"2026-11-11T21:59:44.000000Z\", \"updated_at\": \"2026-11-11T23:04:04.000000Z\", \"fecha_registro\": \"2026-11-11\"}', '{\"id\": 3, \"dir\": null, \"fono\": null, \"activo\": \"1\", \"nombre\": \"SUCURSAL 3\", \"created_at\": \"2026-11-11T21:59:44.000000Z\", \"updated_at\": \"2026-11-11T23:04:16.000000Z\", \"fecha_registro\": \"2026-11-11\"}', 'SUCURSALES', '2026-11-11', '19:04:16', '2026-11-11 23:04:16', '2026-11-11 23:04:16'),
(19, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA UNIDAD DE MEDIDA', '{\"id\": 1, \"nombre\": \"UNIDAD\", \"created_at\": \"2026-11-11T23:05:41.000000Z\", \"updated_at\": \"2026-11-11T23:05:41.000000Z\"}', NULL, 'UNIDADES DE MEDIDA', '2026-11-11', '19:05:41', '2026-11-11 23:05:41', '2026-11-11 23:05:41'),
(20, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA MARCA', '{\"id\": 1, \"nombre\": \"MARCA 1\", \"created_at\": \"2026-11-11T23:05:47.000000Z\", \"updated_at\": \"2026-11-11T23:05:47.000000Z\"}', NULL, 'MARCAS', '2026-11-11', '19:05:47', '2026-11-11 23:05:47', '2026-11-11 23:05:47'),
(21, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA MARCA', '{\"id\": 2, \"nombre\": \"MARCA 2\", \"created_at\": \"2026-11-11T23:05:52.000000Z\", \"updated_at\": \"2026-11-11T23:05:52.000000Z\"}', NULL, 'MARCAS', '2026-11-11', '19:05:52', '2026-11-11 23:05:52', '2026-11-11 23:05:52'),
(22, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA CATEGORIA', '{\"id\": 1, \"nombre\": \"CATEGORIA 1\", \"created_at\": \"2026-11-11T23:05:56.000000Z\", \"updated_at\": \"2026-11-11T23:05:56.000000Z\"}', NULL, 'CATEGORIAS', '2026-11-11', '19:05:56', '2026-11-11 23:05:56', '2026-11-11 23:05:56'),
(23, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA CATEGORIA', '{\"id\": 2, \"nombre\": \"CATEGORIA 2\", \"created_at\": \"2026-11-11T23:06:01.000000Z\", \"updated_at\": \"2026-11-11T23:06:01.000000Z\"}', NULL, 'CATEGORIAS', '2026-11-11', '19:06:01', '2026-11-11 23:06:01', '2026-11-11 23:06:01'),
(24, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA PRODUCTO', '{\"id\": 1, \"tipo\": \"PRODUCTO\", \"activo\": \"1\", \"codigo\": \"P001\", \"imagen\": \"1_2959fc09-e300-4030-99fc-9f452e187172.jpeg\", \"nombre\": \"AGUA 500 ML\", \"precio\": \"1\", \"marca_id\": \"1\", \"stock_min\": \"10\", \"created_at\": \"2026-11-18T20:26:37.000000Z\", \"updated_at\": \"2026-11-18T20:26:37.000000Z\", \"categoria_id\": \"1\", \"precio_compra\": \"0.3\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null, \"unidad_medida_id\": \"1\"}', NULL, 'PRODUCTOS', '2026-11-18', '16:26:37', '2026-11-18 20:26:37', '2026-11-18 20:26:37'),
(25, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 2, \"tipo\": \"PRODUCTO\", \"activo\": \"1\", \"codigo\": \"P002\", \"nombre\": \"REDBULL\", \"precio\": \"25\", \"marca_id\": \"1\", \"stock_min\": \"1\", \"created_at\": \"2026-11-18T20:35:11.000000Z\", \"updated_at\": \"2026-11-18T20:35:11.000000Z\", \"categoria_id\": \"1\", \"precio_compra\": \"15\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null, \"unidad_medida_id\": \"1\"}', NULL, 'PRODUCTOS', '2026-11-18', '16:35:11', '2026-11-18 20:35:11', '2026-11-18 20:35:11'),
(26, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 3, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P003\", \"nombre\": \"PLAN NORMAL\", \"precio\": \"120\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00\", \"hora_ini\": \"08:00\", \"created_at\": \"2026-11-18T20:37:33.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:37:33.000000Z\", \"duracion_dias\": \"30\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-11-18', '16:37:33', '2026-11-18 20:37:33', '2026-11-18 20:37:33'),
(27, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 4, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P004\", \"nombre\": \"PLAN TRIMESTRAL\", \"precio\": \"300\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00\", \"hora_ini\": \"08:00\", \"created_at\": \"2026-11-18T20:38:17.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:38:17.000000Z\", \"duracion_dias\": \"90\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": \"DURACION DE 90 DÍAS\"}', NULL, 'PRODUCTOS', '2026-11-18', '16:38:17', '2026-11-18 20:38:17', '2026-11-18 20:38:17'),
(28, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 5, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P005\", \"nombre\": \"PLAN EJECUTIVO\", \"precio\": \"80\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00\", \"hora_ini\": \"08:00\", \"created_at\": \"2026-11-18T20:39:07.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:39:07.000000Z\", \"duracion_dias\": \"30\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": \"3 VECES POR SEMANA\"}', NULL, 'PRODUCTOS', '2026-11-18', '16:39:07', '2026-11-18 20:39:07', '2026-11-18 20:39:07'),
(29, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 6, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P006\", \"nombre\": \"PLAN MAÑANERO\", \"precio\": \"80\", \"horario\": \"MAÑANA\", \"hora_fin\": \"13:00\", \"hora_ini\": \"08:00\", \"created_at\": \"2026-11-18T20:39:35.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:39:35.000000Z\", \"duracion_dias\": \"30\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-11-18', '16:39:35', '2026-11-18 20:39:35', '2026-11-18 20:39:35'),
(30, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 7, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P007\", \"nombre\": \"PLAN SEMESTRAL\", \"precio\": \"680\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00\", \"hora_ini\": \"08:00\", \"created_at\": \"2026-11-18T20:40:26.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:40:26.000000Z\", \"duracion_dias\": \"180\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-11-18', '16:40:26', '2026-11-18 20:40:26', '2026-11-18 20:40:26'),
(31, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 8, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P008\", \"nombre\": \"PLAN INDEFINIDO 1\", \"precio\": \"280\", \"horario\": \"COMPLETO\", \"hora_fin\": null, \"hora_ini\": null, \"created_at\": \"2026-11-18T20:41:22.000000Z\", \"indefinido\": \"1\", \"updated_at\": \"2026-11-18T20:41:22.000000Z\", \"duracion_dias\": \"15\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-11-18', '16:41:22', '2026-11-18 20:41:22', '2026-11-18 20:41:22'),
(32, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 9, \"tipo\": \"PLAN\", \"activo\": \"1\", \"codigo\": \"P009\", \"nombre\": \"PLAN DIARIO\", \"precio\": \"20\", \"horario\": \"COMPLETO\", \"hora_fin\": null, \"hora_ini\": null, \"created_at\": \"2026-11-18T20:41:50.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-11-18T20:41:50.000000Z\", \"duracion_dias\": \"1\", \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-11-18', '16:41:50', '2026-11-18 20:41:50', '2026-11-18 20:41:50'),
(33, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-18T21:12:41.000000Z\", \"fecha_registro\": \"2026-11-18\"}', NULL, 'CLIENTES', '2026-11-18', '17:12:41', '2026-11-18 21:12:41', '2026-11-18 21:12:41'),
(34, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN METODO DE PAGO', '{\"id\": 1, \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-18T21:27:49.000000Z\"}', NULL, 'METODOS DE PAGO', '2026-11-18', '17:27:49', '2026-11-18 21:27:49', '2026-11-18 21:27:49'),
(35, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN METODO DE PAGO', '{\"id\": 2, \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-11-18T21:27:54.000000Z\"}', NULL, 'METODOS DE PAGO', '2026-11-18', '17:27:54', '2026-11-18 21:27:54', '2026-11-18 21:27:54'),
(36, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA PROMOCION', '{\"id\": 1, \"tipo\": \"PLAN\", \"monto\": \"0\", \"nombre\": \"CUMPLEAÑERO\", \"user_id\": 1, \"cantidad\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:40:50.000000Z\", \"indefinido\": \"1\", \"updated_at\": \"2026-11-20T14:40:50.000000Z\", \"descripcion\": \"INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', NULL, 'PROMOCIONES', '2026-11-20', '10:40:50', '2026-11-20 14:40:50', '2026-11-20 14:40:50'),
(37, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA PROMOCION', '{\"id\": 1, \"tipo\": \"PLAN\", \"monto\": \"0.00\", \"estado\": 1, \"nombre\": \"CUMPLEAÑERO\", \"user_id\": 1, \"cantidad\": null, \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:40:50.000000Z\", \"indefinido\": 1, \"porcentaje\": null, \"updated_at\": \"2026-11-20T14:40:50.000000Z\", \"descripcion\": \"INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', '{\"id\": 1, \"tipo\": \"PLAN\", \"monto\": \"40\", \"estado\": 1, \"nombre\": \"CUMPLEAÑERO\", \"user_id\": 1, \"cantidad\": null, \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:40:50.000000Z\", \"indefinido\": \"1\", \"porcentaje\": null, \"updated_at\": \"2026-11-20T14:47:53.000000Z\", \"descripcion\": \"INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', 'PROMOCIONES', '2026-11-20', '10:47:53', '2026-11-20 14:47:53', '2026-11-20 14:47:53'),
(38, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA PROMOCION', '{\"id\": 2, \"tipo\": \"PLAN\", \"monto\": \"40\", \"nombre\": \"2 X 1\", \"user_id\": 1, \"cantidad\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:48:38.000000Z\", \"indefinido\": \"1\", \"updated_at\": \"2026-11-20T14:48:38.000000Z\", \"descripcion\": \"DESCUENTO DE INSCRIPCION 2 X 1\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', NULL, 'PROMOCIONES', '2026-11-20', '10:48:38', '2026-11-20 14:48:38', '2026-11-20 14:48:38'),
(39, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 2, \"icon\": null, \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-11-18T21:27:54.000000Z\", \"descripcion\": null}', '{\"id\": 2, \"icon\": \"fa fa-qrcode\", \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-11-23T23:07:39.000000Z\", \"descripcion\": \"PAGO MEDIANTE QR\"}', 'METODOS DE PAGO', '2026-11-23', '19:07:39', '2026-11-23 23:07:39', '2026-11-23 23:07:39'),
(40, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 1, \"icon\": null, \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-18T21:27:49.000000Z\", \"descripcion\": null}', '{\"id\": 1, \"icon\": \"fa fa-minus\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-23T23:08:36.000000Z\", \"descripcion\": \"\"}', 'METODOS DE PAGO', '2026-11-23', '19:08:36', '2026-11-23 23:08:36', '2026-11-23 23:08:36'),
(41, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 1, \"icon\": \"fa fa-minus\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-23T23:08:36.000000Z\", \"descripcion\": \"\"}', '{\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-23T23:09:37.000000Z\", \"descripcion\": \"\"}', 'METODOS DE PAGO', '2026-11-23', '19:09:37', '2026-11-23 23:09:37', '2026-11-23 23:09:37'),
(42, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA PROMOCION', '{\"id\": 1, \"tipo\": \"PLAN\", \"monto\": \"40.00\", \"estado\": 1, \"nombre\": \"CUMPLEAÑERO\", \"user_id\": 1, \"cantidad\": null, \"condicion\": \"NORMAL\", \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:40:50.000000Z\", \"indefinido\": 1, \"porcentaje\": null, \"updated_at\": \"2026-11-20T14:47:53.000000Z\", \"descripcion\": \"INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', '{\"id\": 1, \"tipo\": \"PLAN\", \"monto\": \"40.00\", \"estado\": 1, \"nombre\": \"CUMPLEAÑERO\", \"user_id\": 1, \"cantidad\": null, \"condicion\": \"CUMPLEANERO\", \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:40:50.000000Z\", \"indefinido\": \"1\", \"porcentaje\": null, \"updated_at\": \"2026-11-25T15:32:55.000000Z\", \"descripcion\": \"INSCRIPCIONES EL DÍA DE SU CUMPLEAÑOS\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', 'PROMOCIONES', '2026-11-25', '11:32:55', '2026-11-25 15:32:55', '2026-11-25 15:32:55'),
(43, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA PROMOCION', '{\"id\": 2, \"tipo\": \"PLAN\", \"monto\": \"40.00\", \"estado\": 1, \"nombre\": \"2 X 1\", \"user_id\": 1, \"cantidad\": null, \"condicion\": \"NORMAL\", \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:48:38.000000Z\", \"indefinido\": 1, \"porcentaje\": null, \"updated_at\": \"2026-11-20T14:48:38.000000Z\", \"descripcion\": \"DESCUENTO DE INSCRIPCION 2 X 1\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', '{\"id\": 2, \"tipo\": \"PLAN\", \"monto\": \"40.00\", \"estado\": 1, \"nombre\": \"2 X 1\", \"user_id\": 1, \"cantidad\": \"2\", \"condicion\": \"NORMAL\", \"fecha_fin\": null, \"fecha_ini\": \"2026-11-20\", \"created_at\": \"2026-11-20T14:48:38.000000Z\", \"indefinido\": \"1\", \"porcentaje\": null, \"updated_at\": \"2026-11-25T15:40:30.000000Z\", \"descripcion\": \"DESCUENTO DE INSCRIPCION 2 X 1\", \"fecha_registro\": \"2026-11-20\", \"porcentaje_monto\": \"MONTO\"}', 'PROMOCIONES', '2026-11-25', '11:40:30', '2026-11-25 15:40:30', '2026-11-25 15:40:30'),
(44, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"234234\", \"id\": 2, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"JOSE\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"GONZALES\", \"fono_ref\": null, \"fecha_nac\": \"2011-01-01\", \"created_at\": \"2026-11-25T18:30:37.000000Z\", \"updated_at\": \"2026-11-25T18:30:37.000000Z\", \"fecha_registro\": \"2026-11-25\"}', NULL, 'CLIENTES', '2026-11-25', '14:30:37', '2026-11-25 18:30:37', '2026-11-25 18:30:37'),
(45, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-18T21:12:41.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-25\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:44:57.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', 'CLIENTES', '2026-11-26', '11:44:57', '2026-11-26 15:44:57', '2026-11-26 15:44:57'),
(46, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-25\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:44:57.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-26\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:46:23.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', 'CLIENTES', '2026-11-26', '11:46:23', '2026-11-26 15:46:23', '2026-11-26 15:46:23'),
(47, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-26\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:46:23.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-25\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:56:54.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', 'CLIENTES', '2026-11-26', '11:56:54', '2026-11-26 15:56:54', '2026-11-26 15:56:54'),
(48, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN CLIENTE', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-25\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:56:54.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', '{\"ci\": \"123456\", \"id\": 1, \"dir\": \"LOS PEDREGALES\", \"fono\": \"67676767\", \"foto\": null, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"status\": 1, \"materno\": \"MAMANI\", \"nom_ref\": \"MARIA PERES MAMANI\", \"paterno\": \"PERES\", \"user_id\": null, \"fono_ref\": \"78787878\", \"fecha_nac\": \"2000-11-26\", \"created_at\": \"2026-11-18T21:12:41.000000Z\", \"updated_at\": \"2026-11-26T15:57:09.000000Z\", \"fecha_registro\": \"2026-11-18\", \"parentesco_ref\": null}', 'CLIENTES', '2026-11-26', '11:57:09', '2026-11-26 15:57:09', '2026-11-26 15:57:09'),
(70, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"123456\", \"id\": 24, \"fono\": \"67676767\", \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"CB\", \"correo\": \"juan@gmail.copm\", \"nombre\": \"JUAN\", \"materno\": \"MAMANI\", \"paterno\": \"PERES\", \"role_id\": null, \"usuario\": \"JPERES\", \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"fecha_registro\": \"2026-11-27\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-11-27', '13:32:15', '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(71, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 120 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 13, \"hora\": \"13:32:15\", \"tipo\": \"VENTA\", \"fecha\": \"2026-11-27\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 120, \"registro_id\": 35, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\"}', NULL, 'MOVIMIENTO DE CAJAS', '2026-11-27', '13:32:15', '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(72, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 35, \"hora\": \"13:32:15\", \"fecha\": \"2026-11-27\", \"saldo\": \"0.00\", \"total\": \"120.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"120.00\", \"cancelado\": 120, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V35\", \"venta_metodos\": [{\"id\": 12, \"monto\": \"120.00\", \"venta_id\": 35, \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-11-27\", \"venta_detalles\": [{\"id\": 35, \"total\": \"120.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 35, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"120.00\", \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"precio_uni\": \"120.00\", \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"producto_id\": 3, \"precio_total\": \"120.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-11-27', '13:32:15', '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(73, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 37, \"hora\": \"09:09:04\", \"fecha\": \"2026-11-28\", \"saldo\": \"160.00\", \"total\": \"160.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"160.00\", \"cancelado\": 0, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-11-28T13:09:04.000000Z\", \"tipo_venta\": \"CRÉDITO\", \"updated_at\": \"2026-11-28T13:09:04.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V37\", \"fecha_registro\": \"2026-11-28\", \"venta_detalles\": [{\"id\": 37, \"total\": \"160.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 2, \"total_sd\": \"240.00\", \"venta_id\": 37, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"160.00\", \"created_at\": \"2026-11-28T13:09:04.000000Z\", \"precio_uni\": \"80.00\", \"updated_at\": \"2026-11-28T13:09:04.000000Z\", \"producto_id\": 3, \"precio_total\": \"80.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"40.00\", \"porcen_promocion\": 33.3333333, \"tm_descuento_uni\": \"40.00\", \"tp_descuento_uni\": 33.3333333, \"descuento_promocion\": \"40.00\", \"desc_final_porcentaje\": 33.3333333}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-11-28', '09:09:04', '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(74, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 60 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 14, \"hora\": \"09:10:44\", \"tipo\": \"VENTA\", \"fecha\": \"2026-11-28\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-11-28T13:10:44.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 60, \"registro_id\": 38, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\"}', NULL, 'MOVIMIENTO DE CAJAS', '2026-11-28', '09:10:44', '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(75, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 38, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"saldo\": \"60.00\", \"total\": \"120.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"120.00\", \"cancelado\": 60, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"tipo_venta\": \"CRÉDITO\", \"updated_at\": \"2026-11-28T13:10:44.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V38\", \"venta_metodos\": [{\"id\": 13, \"monto\": \"60.00\", \"venta_id\": 38, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-11-28T13:10:44.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-11-28\", \"venta_detalles\": [{\"id\": 38, \"total\": \"120.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 38, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"120.00\", \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"precio_uni\": \"120.00\", \"updated_at\": \"2026-11-28T13:10:44.000000Z\", \"producto_id\": 3, \"precio_total\": \"120.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-11-28', '09:10:44', '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(76, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA COMPRA DE PRODUCTOS', '{\"id\": 2, \"saldo\": \"750.00\", \"total\": \"750.00\", \"codigo\": \"C001\", \"user_id\": 1, \"cancelado\": 0, \"created_at\": \"2026-11-30T14:12:04.000000Z\", \"updated_at\": \"2026-11-30T14:12:04.000000Z\", \"descripcion\": \"\", \"sucursal_id\": 1, \"tipo_compra\": \"CRÉDITO\", \"proveedor_id\": \"1\", \"fecha_registro\": \"2026-11-30\", \"tipo_ingreso_id\": \"1\", \"ingreso_detalles\": [{\"id\": 1, \"costo\": \"15.00\", \"cantidad\": 50, \"repuesto\": 0, \"subtotal\": \"750.00\", \"faltantes\": null, \"created_at\": \"2026-11-30T14:12:04.000000Z\", \"disponible\": null, \"updated_at\": \"2026-11-30T14:12:04.000000Z\", \"verificado\": null, \"observacion\": null, \"producto_id\": 2, \"cantidad_fisica\": null, \"cantidad_salida\": null, \"tipo_ingreso_id\": 1, \"fecha_vencimiento\": null, \"ingreso_producto_id\": 2}]}', NULL, 'INGRESO DE PRODUCTOS', '2026-11-30', '10:12:04', '2026-11-30 14:12:04', '2026-11-30 14:12:04'),
(77, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA COMPRA DE PRODUCTOS', '{\"id\": 3, \"saldo\": \"30.00\", \"total\": \"30.00\", \"codigo\": \"C002\", \"user_id\": 1, \"cancelado\": 0, \"created_at\": \"2026-11-30T15:06:31.000000Z\", \"updated_at\": \"2026-11-30T15:06:31.000000Z\", \"descripcion\": \"\", \"sucursal_id\": 1, \"tipo_compra\": \"CRÉDITO\", \"proveedor_id\": \"2\", \"fecha_registro\": \"2026-11-30\", \"tipo_ingreso_id\": \"1\", \"ingreso_detalles\": [{\"id\": 2, \"costo\": \"0.30\", \"cantidad\": 100, \"repuesto\": 0, \"subtotal\": \"30.00\", \"faltantes\": null, \"created_at\": \"2026-11-30T15:06:31.000000Z\", \"disponible\": null, \"updated_at\": \"2026-11-30T15:06:31.000000Z\", \"verificado\": null, \"observacion\": null, \"producto_id\": 1, \"cantidad_fisica\": null, \"cantidad_salida\": null, \"tipo_ingreso_id\": 1, \"fecha_vencimiento\": null, \"ingreso_producto_id\": 3}]}', NULL, 'INGRESO DE PRODUCTOS', '2026-11-30', '11:06:31', '2026-11-30 15:06:31', '2026-11-30 15:06:31'),
(78, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA COMPRA DE PRODUCTOS', '{\"id\": 4, \"saldo\": \"12.50\", \"total\": \"22.50\", \"codigo\": \"C003\", \"user_id\": 1, \"cancelado\": 0, \"created_at\": \"2026-12-01T15:26:31.000000Z\", \"updated_at\": \"2026-12-01T15:26:31.000000Z\", \"descripcion\": \"\", \"sucursal_id\": 1, \"tipo_compra\": \"CRÉDITO\", \"proveedor_id\": \"1\", \"fecha_registro\": \"2026-12-01\", \"tipo_ingreso_id\": \"1\", \"ingreso_detalles\": [{\"id\": 3, \"costo\": \"0.45\", \"cantidad\": 50, \"repuesto\": 0, \"subtotal\": \"22.50\", \"faltantes\": null, \"created_at\": \"2026-12-01T15:26:31.000000Z\", \"disponible\": null, \"updated_at\": \"2026-12-01T15:26:31.000000Z\", \"verificado\": null, \"observacion\": null, \"producto_id\": 1, \"cantidad_fisica\": null, \"cantidad_salida\": null, \"tipo_ingreso_id\": 1, \"fecha_vencimiento\": null, \"ingreso_producto_id\": 4}]}', NULL, 'INGRESO DE PRODUCTOS', '2026-12-01', '11:26:31', '2026-12-01 15:26:31', '2026-12-01 15:26:31'),
(79, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN TRASPASO DE PRODUCTOS DE SUCURSAL 1 A SUCURSAL 2', '{\"id\": 25, \"codigo\": \"t001\", \"user_id\": 1, \"cantidad\": \"30\", \"created_at\": \"2026-12-02T14:07:42.000000Z\", \"updated_at\": \"2026-12-02T14:07:42.000000Z\", \"descripcion\": \"TRASPASO AGUAS 500 ML\", \"fecha_registro\": \"2026-12-02 10:07:42\", \"traspaso_detalles\": [{\"id\": 25, \"cantidad\": 10, \"created_at\": \"2026-12-02T14:07:42.000000Z\", \"updated_at\": \"2026-12-02T14:07:42.000000Z\", \"observacion\": null, \"producto_id\": 1, \"traspaso_id\": 25, \"ingreso_detalle_id\": 3}, {\"id\": 26, \"cantidad\": 20, \"created_at\": \"2026-12-02T14:07:42.000000Z\", \"updated_at\": \"2026-12-02T14:07:42.000000Z\", \"observacion\": null, \"producto_id\": 1, \"traspaso_id\": 25, \"ingreso_detalle_id\": 2}], \"sucursal_origen_id\": 1, \"sucursal_destino_id\": 2}', NULL, 'TRASPASOS DE PRODUCTOS', '2026-12-02', '10:07:42', '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(80, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA SALIDA DE PRODUCTOS', '{\"id\": 1, \"user_id\": 1, \"cantidad\": \"3\", \"created_at\": \"2026-12-03T12:36:31.000000Z\", \"updated_at\": \"2026-12-03T12:36:31.000000Z\", \"descripcion\": \"\", \"sucursal_id\": 1, \"fecha_registro\": \"2026-12-03\", \"salida_detalles\": [{\"id\": 1, \"cantidad\": 1, \"created_at\": \"2026-12-03T12:36:31.000000Z\", \"updated_at\": \"2026-12-03T12:36:31.000000Z\", \"observacion\": null, \"producto_id\": 1, \"tipo_salida_id\": 1, \"ingreso_detalle_id\": 3, \"salida_producto_id\": 1}, {\"id\": 2, \"cantidad\": 2, \"created_at\": \"2026-12-03T12:36:32.000000Z\", \"updated_at\": \"2026-12-03T12:36:32.000000Z\", \"observacion\": null, \"producto_id\": 1, \"tipo_salida_id\": 1, \"ingreso_detalle_id\": 2, \"salida_producto_id\": 1}]}', NULL, 'SALIDA DE PRODUCTOS', '2026-12-03', '08:36:32', '2026-12-03 12:36:32', '2026-12-03 12:36:32'),
(81, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA PROMOCION', '{\"id\": 3, \"tipo\": \"TODOS\", \"nombre\": \"NAVIDEÑO\", \"user_id\": 1, \"cantidad\": null, \"condicion\": \"NORMAL\", \"fecha_fin\": \"2026-12-31\", \"fecha_ini\": \"2026-12-03\", \"created_at\": \"2026-12-03T13:14:47.000000Z\", \"indefinido\": \"0\", \"porcentaje\": \"5\", \"updated_at\": \"2026-12-03T13:14:47.000000Z\", \"descripcion\": \"POR NAVIDAD\", \"fecha_registro\": \"2026-12-03\", \"porcentaje_monto\": \"PORCENTAJE\"}', NULL, 'PROMOCIONES', '2026-12-03', '09:14:47', '2026-12-03 13:14:47', '2026-12-03 13:14:47'),
(82, 1, 'MODIFICACIÓN', 'EL USUARIO admin PROGRAMÓ UNA PAUSA DE INSCRIPCIÓN', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2026-12-27\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"dias_pausa\": null, \"updated_at\": \"2026-11-28T13:10:44.000000Z\", \"fecha_pausa\": null, \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"user_pausa_id\": null, \"dias_restantes\": 30, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null, \"justificacion_pausa\": null}', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2027-01-06\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"dias_pausa\": 10, \"updated_at\": \"2026-12-04T14:08:59.000000Z\", \"fecha_pausa\": \"2026-12-10\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"user_pausa_id\": 1, \"dias_restantes\": 17, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null, \"justificacion_pausa\": \"prueba pausa\"}', 'INSCRIPCIONES', '2026-12-04', '10:08:59', '2026-12-04 14:08:59', '2026-12-04 14:08:59'),
(83, 1, 'MODIFICACIÓN', 'EL USUARIO admin PAUSÓ UNA INSCRIPCIÓN', '{\"id\": 15, \"hora\": \"13:32:15\", \"fecha\": \"2026-11-27\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2026-12-26\", \"cliente_id\": 1, \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"dias_pausa\": null, \"updated_at\": \"2026-11-27T17:32:15.000000Z\", \"fecha_pausa\": null, \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-27\", \"user_pausa_id\": null, \"dias_restantes\": 30, \"user_cliente_id\": 24, \"venta_detalle_id\": 35, \"declaracion_jurada\": null, \"justificacion_pausa\": null}', '{\"id\": 15, \"hora\": \"13:32:15\", \"fecha\": \"2026-11-27\", \"estado\": 2, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2027-01-05\", \"cliente_id\": 1, \"created_at\": \"2026-11-27T17:32:15.000000Z\", \"dias_pausa\": 10, \"updated_at\": \"2026-12-04T14:10:33.000000Z\", \"fecha_pausa\": \"2026-12-04\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-27\", \"user_pausa_id\": 1, \"dias_restantes\": 22, \"user_cliente_id\": 24, \"venta_detalle_id\": 35, \"declaracion_jurada\": null, \"justificacion_pausa\": \"prueba 2 justificacion pausa\"}', 'INSCRIPCIONES', '2026-12-04', '10:10:33', '2026-12-04 14:10:33', '2026-12-04 14:10:33'),
(84, 1, 'MODIFICACIÓN', 'EL USUARIO admin PAUSÓ UNA INSCRIPCIÓN', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"producto\": {\"id\": 3, \"tipo\": \"PLAN\", \"activo\": 1, \"codigo\": \"P003\", \"imagen\": null, \"nombre\": \"PLAN NORMAL\", \"precio\": \"120.00\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00:00\", \"hora_ini\": \"08:00:00\", \"marca_id\": null, \"stock_min\": null, \"created_at\": \"2026-11-18T20:37:33.000000Z\", \"indefinido\": 0, \"updated_at\": \"2026-11-18T20:37:33.000000Z\", \"url_imagen\": \"http://imparablev2.test/imgs/productos/default.png\", \"categoria_id\": null, \"duracion_dias\": 30, \"precio_compra\": null, \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null, \"fecha_registro_t\": \"18/11/2026\", \"unidad_medida_id\": null}, \"fecha_fin\": \"2026-12-27\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:08:59.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 17, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 2, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2027-01-06\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:25:15.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 24, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', 'INSCRIPCIONES', '2026-12-04', '10:25:15', '2026-12-04 14:25:15', '2026-12-04 14:25:15'),
(85, 1, 'MODIFICACIÓN', 'EL USUARIO admin PAUSÓ UNA INSCRIPCIÓN', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"producto\": {\"id\": 3, \"tipo\": \"PLAN\", \"activo\": 1, \"codigo\": \"P003\", \"imagen\": null, \"nombre\": \"PLAN NORMAL\", \"precio\": \"120.00\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00:00\", \"hora_ini\": \"08:00:00\", \"marca_id\": null, \"stock_min\": null, \"created_at\": \"2026-11-18T20:37:33.000000Z\", \"indefinido\": 0, \"updated_at\": \"2026-11-18T20:37:33.000000Z\", \"url_imagen\": \"http://imparablev2.test/imgs/productos/default.png\", \"categoria_id\": null, \"duracion_dias\": 30, \"precio_compra\": null, \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null, \"fecha_registro_t\": \"18/11/2026\", \"unidad_medida_id\": null}, \"fecha_fin\": \"2026-12-27\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:50:16.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 24, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 2, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2027-01-06\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:52:54.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 24, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', 'INSCRIPCIONES', '2026-12-04', '10:52:54', '2026-12-04 14:52:54', '2026-12-04 14:52:54'),
(86, 1, 'MODIFICACIÓN', 'EL USUARIO admin PAUSÓ UNA INSCRIPCIÓN', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 1, \"status\": 1, \"user_id\": 1, \"producto\": {\"id\": 3, \"tipo\": \"PLAN\", \"activo\": 1, \"codigo\": \"P003\", \"imagen\": null, \"nombre\": \"PLAN NORMAL\", \"precio\": \"120.00\", \"horario\": \"COMPLETO\", \"hora_fin\": \"21:00:00\", \"hora_ini\": \"08:00:00\", \"marca_id\": null, \"stock_min\": null, \"created_at\": \"2026-11-18T20:37:33.000000Z\", \"indefinido\": 0, \"updated_at\": \"2026-11-18T20:37:33.000000Z\", \"url_imagen\": \"http://imparablev2.test/imgs/productos/default.png\", \"categoria_id\": null, \"duracion_dias\": 30, \"precio_compra\": null, \"fecha_registro\": \"2026-11-18\", \"caracteristicas\": null, \"fecha_registro_t\": \"18/11/2026\", \"unidad_medida_id\": null}, \"fecha_fin\": \"2026-12-27\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:54:57.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 23, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', '{\"id\": 18, \"hora\": \"09:10:44\", \"fecha\": \"2026-11-28\", \"estado\": 2, \"status\": 1, \"user_id\": 1, \"fecha_fin\": \"2027-01-05\", \"cliente_id\": 1, \"created_at\": \"2026-11-28T13:10:44.000000Z\", \"updated_at\": \"2026-12-04T14:58:13.000000Z\", \"producto_id\": 3, \"sucursal_id\": 1, \"fecha_inicio\": \"2026-11-28\", \"dias_restantes\": 24, \"user_cliente_id\": 24, \"venta_detalle_id\": 38, \"declaracion_jurada\": null}', 'INSCRIPCIONES', '2026-12-04', '10:58:13', '2026-12-04 14:58:13', '2026-12-04 14:58:13'),
(87, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-11-23T23:09:37.000000Z\", \"descripcion\": \"\", \"afecta_efectivo\": 0}', '{\"id\": 1, \"icon\": \"fas fa-money-bill-wave\", \"nombre\": \"EFECTIVO\", \"created_at\": \"2026-11-18T21:27:49.000000Z\", \"updated_at\": \"2026-12-06T17:58:40.000000Z\", \"descripcion\": \"\", \"afecta_efectivo\": \"1\"}', 'METODOS DE PAGO', '2026-12-06', '13:58:40', '2026-12-06 17:58:40', '2026-12-06 17:58:40');
INSERT INTO `historial_accions` (`id`, `user_id`, `accion`, `descripcion`, `datos_original`, `datos_nuevo`, `modulo`, `fecha`, `hora`, `created_at`, `updated_at`) VALUES
(88, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 2, \"icon\": \"fa fa-qrcode\", \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-11-23T23:07:39.000000Z\", \"descripcion\": \"PAGO MEDIANTE QR\", \"afecta_efectivo\": false}', '{\"id\": 2, \"icon\": \"fa fa-qrcode\", \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-12-07T13:22:20.000000Z\", \"descripcion\": \"PAGO MEDIANTE QR\", \"afecta_efectivo\": true}', 'METODOS DE PAGO', '2026-12-07', '09:22:20', '2026-12-07 13:22:20', '2026-12-07 13:22:20'),
(89, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UN METODO DE PAGO', '{\"id\": 2, \"icon\": \"fa fa-qrcode\", \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-12-07T13:22:20.000000Z\", \"descripcion\": \"PAGO MEDIANTE QR\", \"afecta_efectivo\": true}', '{\"id\": 2, \"icon\": \"fa fa-qrcode\", \"nombre\": \"QR\", \"created_at\": \"2026-11-18T21:27:54.000000Z\", \"updated_at\": \"2026-12-07T13:22:24.000000Z\", \"descripcion\": \"PAGO MEDIANTE QR\", \"afecta_efectivo\": false}', 'METODOS DE PAGO', '2026-12-07', '09:22:24', '2026-12-07 13:22:24', '2026-12-07 13:22:24'),
(90, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA CAJA', '{\"id\": 1, \"nombre\": \"CAJA PRINCIPAL\", \"status\": true, \"created_at\": \"2026-12-07T14:17:13.000000Z\", \"updated_at\": \"2026-12-07T14:17:13.000000Z\", \"descripcion\": null, \"sucursal_id\": 1}', NULL, 'CAJAS', '2026-12-07', '10:17:13', '2026-12-07 14:17:13', '2026-12-07 14:17:13'),
(91, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA CAJA', '{\"id\": 2, \"nombre\": \"CAJA PRINCIPAL\", \"status\": true, \"created_at\": \"2026-12-07T14:17:27.000000Z\", \"updated_at\": \"2026-12-07T14:17:27.000000Z\", \"descripcion\": null, \"sucursal_id\": 2}', NULL, 'CAJAS', '2026-12-07', '10:17:27', '2026-12-07 14:17:27', '2026-12-07 14:17:27'),
(92, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA CAJA', '{\"id\": 1, \"nombre\": \"CAJA PRINCIPAL\", \"status\": true, \"created_at\": \"2026-12-07T14:17:13.000000Z\", \"updated_at\": \"2026-12-07T14:17:13.000000Z\", \"descripcion\": null, \"sucursal_id\": 1}', '{\"id\": 1, \"nombre\": \"CAJA PRINCIPAL\", \"status\": false, \"created_at\": \"2026-12-07T14:17:13.000000Z\", \"updated_at\": \"2026-12-07T14:18:17.000000Z\", \"descripcion\": null, \"sucursal_id\": 1}', 'CAJAS', '2026-12-07', '10:18:17', '2026-12-07 14:18:17', '2026-12-07 14:18:17'),
(93, 1, 'MODIFICACIÓN', 'EL USUARIO admin ACTUALIZÓ UNA CAJA', '{\"id\": 1, \"nombre\": \"CAJA PRINCIPAL\", \"status\": false, \"created_at\": \"2026-12-07T14:17:13.000000Z\", \"updated_at\": \"2026-12-07T14:18:17.000000Z\", \"descripcion\": null, \"sucursal_id\": 1}', '{\"id\": 1, \"nombre\": \"CAJA PRINCIPAL\", \"status\": true, \"created_at\": \"2026-12-07T14:17:13.000000Z\", \"updated_at\": \"2026-12-07T14:18:21.000000Z\", \"descripcion\": null, \"sucursal_id\": 1}', 'CAJAS', '2026-12-07', '10:18:21', '2026-12-07 14:18:21', '2026-12-07 14:18:21'),
(112, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"234234\", \"id\": 44, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"JOSE\", \"materno\": \"\", \"paterno\": \"GONZALES\", \"role_id\": null, \"usuario\": \"JGONZALES\", \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"fecha_registro\": \"2026-12-08\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-08', '13:21:35', '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(113, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 115 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 27, \"hora\": \"13:21:35\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-08\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 115, \"registro_id\": 63, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\"}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-08', '13:21:36', '2026-12-08 17:21:36', '2026-12-08 17:21:36'),
(114, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 63, \"hora\": \"13:21:35\", \"fecha\": \"2026-12-08\", \"saldo\": \"0.00\", \"total\": \"115.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"115.00\", \"cancelado\": 115, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V63\", \"venta_metodos\": [{\"id\": 62, \"monto\": \"100.00\", \"venta_id\": 63, \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"metodo_pago_id\": 1}, {\"id\": 63, \"monto\": \"15.00\", \"venta_id\": 63, \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-08\", \"venta_detalles\": [{\"id\": 78, \"total\": \"1.00\", \"precio\": \"1.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"1.00\", \"venta_id\": 63, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"1.00\", \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"precio_uni\": \"1.00\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"costo_total\": \"0.30\", \"producto_id\": 1, \"precio_total\": \"1.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}, {\"id\": 79, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 63, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-08T17:21:35.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-08T17:21:35.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-08', '13:21:36', '2026-12-08 17:21:36', '2026-12-08 17:21:36'),
(115, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 25 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 32, \"hora\": \"13:49:38\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-08\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-08T17:49:38.000000Z\", \"updated_at\": \"2026-12-08T17:49:38.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 25, \"registro_id\": 68, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-08', '13:49:38', '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(116, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 68, \"hora\": \"13:49:38\", \"fecha\": \"2026-12-08\", \"saldo\": \"0.00\", \"total\": \"25.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"25.00\", \"cancelado\": 25, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-08T17:49:38.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-08T17:49:38.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V68\", \"venta_metodos\": [{\"id\": 72, \"monto\": \"20.00\", \"venta_id\": 68, \"created_at\": \"2026-12-08T17:49:38.000000Z\", \"updated_at\": \"2026-12-08T17:49:38.000000Z\", \"metodo_pago_id\": 1}, {\"id\": 73, \"monto\": \"5.00\", \"venta_id\": 68, \"created_at\": \"2026-12-08T17:49:38.000000Z\", \"updated_at\": \"2026-12-08T17:49:38.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-08\", \"venta_detalles\": [{\"id\": 84, \"total\": \"25.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"25.00\", \"venta_id\": 68, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"25.00\", \"created_at\": \"2026-12-08T17:49:38.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-08T17:49:38.000000Z\", \"costo_total\": \"15.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-08', '13:49:38', '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(117, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 50 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 33, \"hora\": \"13:50:41\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-08\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-08T17:50:41.000000Z\", \"updated_at\": \"2026-12-08T17:50:41.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 50, \"registro_id\": 69, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 1}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-08', '13:50:41', '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(118, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 69, \"hora\": \"13:50:41\", \"fecha\": \"2026-12-08\", \"saldo\": \"0.00\", \"total\": \"50.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"50.00\", \"cancelado\": 50, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-08T17:50:41.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-08T17:50:41.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V69\", \"venta_metodos\": [{\"id\": 74, \"monto\": \"50.00\", \"venta_id\": 69, \"created_at\": \"2026-12-08T17:50:41.000000Z\", \"updated_at\": \"2026-12-08T17:50:41.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-08\", \"venta_detalles\": [{\"id\": 85, \"total\": \"50.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 2, \"total_sd\": \"50.00\", \"venta_id\": 69, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"50.00\", \"created_at\": \"2026-12-08T17:50:41.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-08T17:50:41.000000Z\", \"costo_total\": \"30.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-08', '13:50:41', '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(119, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 51 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 34, \"hora\": \"10:05:05\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:05:05.000000Z\", \"updated_at\": \"2026-12-09T14:05:05.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 51, \"registro_id\": 71, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 11}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:05:05', '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(120, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 71, \"hora\": \"10:05:05\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"51.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"51.00\", \"cancelado\": 51, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:05:05.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:05:05.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V71\", \"venta_metodos\": [{\"id\": 76, \"monto\": \"51.00\", \"venta_id\": 71, \"created_at\": \"2026-12-09T14:05:05.000000Z\", \"updated_at\": \"2026-12-09T14:05:05.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 87, \"total\": \"50.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 2, \"total_sd\": \"50.00\", \"venta_id\": 71, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"50.00\", \"created_at\": \"2026-12-09T14:05:05.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-09T14:05:05.000000Z\", \"costo_total\": \"30.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}, {\"id\": 88, \"total\": \"1.00\", \"precio\": \"1.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"1.00\", \"venta_id\": 71, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"1.00\", \"created_at\": \"2026-12-09T14:05:05.000000Z\", \"precio_uni\": \"1.00\", \"updated_at\": \"2026-12-09T14:05:05.000000Z\", \"costo_total\": \"0.30\", \"producto_id\": 1, \"precio_total\": \"1.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:05:05', '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(121, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 26 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 35, \"hora\": \"10:07:08\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:07:08.000000Z\", \"updated_at\": \"2026-12-09T14:07:08.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 26, \"registro_id\": 72, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 12}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:07:08', '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(122, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 72, \"hora\": \"10:07:08\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"26.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"26.00\", \"cancelado\": 26, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:07:08.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:07:08.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V72\", \"venta_metodos\": [{\"id\": 77, \"monto\": \"26.00\", \"venta_id\": 72, \"created_at\": \"2026-12-09T14:07:08.000000Z\", \"updated_at\": \"2026-12-09T14:07:08.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 89, \"total\": \"1.00\", \"precio\": \"1.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"1.00\", \"venta_id\": 72, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"1.00\", \"created_at\": \"2026-12-09T14:07:08.000000Z\", \"precio_uni\": \"1.00\", \"updated_at\": \"2026-12-09T14:07:08.000000Z\", \"costo_total\": \"0.30\", \"producto_id\": 1, \"precio_total\": \"1.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}, {\"id\": 90, \"total\": \"25.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"25.00\", \"venta_id\": 72, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"25.00\", \"created_at\": \"2026-12-09T14:07:08.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-09T14:07:08.000000Z\", \"costo_total\": \"15.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:07:08', '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(123, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 75 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 36, \"hora\": \"10:07:30\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:07:30.000000Z\", \"updated_at\": \"2026-12-09T14:07:30.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 75, \"registro_id\": 73, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 12}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:07:30', '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(124, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 73, \"hora\": \"10:07:30\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"75.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"75.00\", \"cancelado\": 75, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:07:30.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:07:30.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V73\", \"venta_metodos\": [{\"id\": 78, \"monto\": \"75.00\", \"venta_id\": 73, \"created_at\": \"2026-12-09T14:07:30.000000Z\", \"updated_at\": \"2026-12-09T14:07:30.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 91, \"total\": \"75.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 3, \"total_sd\": \"75.00\", \"venta_id\": 73, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"75.00\", \"created_at\": \"2026-12-09T14:07:30.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-09T14:07:30.000000Z\", \"costo_total\": \"45.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:07:30', '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(125, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 120 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 37, \"hora\": \"10:09:06\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:09:06.000000Z\", \"updated_at\": \"2026-12-09T14:09:06.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 120, \"registro_id\": 74, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 13}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:09:06', '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(126, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 74, \"hora\": \"10:09:06\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"120.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"120.00\", \"cancelado\": 120, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:09:06.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:09:06.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V74\", \"venta_metodos\": [{\"id\": 79, \"monto\": \"60.00\", \"venta_id\": 74, \"created_at\": \"2026-12-09T14:09:06.000000Z\", \"updated_at\": \"2026-12-09T14:09:06.000000Z\", \"metodo_pago_id\": 1}, {\"id\": 80, \"monto\": \"60.00\", \"venta_id\": 74, \"created_at\": \"2026-12-09T14:09:06.000000Z\", \"updated_at\": \"2026-12-09T14:09:06.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 92, \"total\": \"120.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 5, \"total_sd\": \"125.00\", \"venta_id\": 74, \"porcen_dt\": 0, \"porcen_du\": 4, \"total_uni\": \"120.00\", \"created_at\": \"2026-12-09T14:09:06.000000Z\", \"precio_uni\": \"24.00\", \"updated_at\": \"2026-12-09T14:09:06.000000Z\", \"costo_total\": \"75.00\", \"producto_id\": 2, \"precio_total\": \"24.00\", \"descuento_uni\": \"1.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"1.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"1.00\", \"tp_descuento_uni\": 4, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 4}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:09:06', '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(127, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 3 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 38, \"hora\": \"10:09:21\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:09:21.000000Z\", \"updated_at\": \"2026-12-09T14:09:21.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 3, \"registro_id\": 75, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 13}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:09:21', '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(128, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 75, \"hora\": \"10:09:21\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"3.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"3.00\", \"cancelado\": 3, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:09:21.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:09:21.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V75\", \"venta_metodos\": [{\"id\": 81, \"monto\": \"3.00\", \"venta_id\": 75, \"created_at\": \"2026-12-09T14:09:21.000000Z\", \"updated_at\": \"2026-12-09T14:09:21.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 93, \"total\": \"3.00\", \"precio\": \"1.00\", \"status\": 1, \"cantidad\": 3, \"total_sd\": \"3.00\", \"venta_id\": 75, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"3.00\", \"created_at\": \"2026-12-09T14:09:21.000000Z\", \"precio_uni\": \"1.00\", \"updated_at\": \"2026-12-09T14:09:21.000000Z\", \"costo_total\": \"0.90\", \"producto_id\": 1, \"precio_total\": \"1.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:09:21', '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(129, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 48 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 39, \"hora\": \"10:10:31\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:10:31.000000Z\", \"updated_at\": \"2026-12-09T14:10:31.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 48, \"registro_id\": 76, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 14}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:10:31', '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(130, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 76, \"hora\": \"10:10:31\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"48.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"48.00\", \"cancelado\": 48, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:10:31.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:10:31.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V76\", \"venta_metodos\": [{\"id\": 82, \"monto\": \"48.00\", \"venta_id\": 76, \"created_at\": \"2026-12-09T14:10:31.000000Z\", \"updated_at\": \"2026-12-09T14:10:31.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 94, \"total\": \"48.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 2, \"total_sd\": \"50.00\", \"venta_id\": 76, \"porcen_dt\": 0, \"porcen_du\": 4, \"total_uni\": \"48.00\", \"created_at\": \"2026-12-09T14:10:31.000000Z\", \"precio_uni\": \"24.00\", \"updated_at\": \"2026-12-09T14:10:31.000000Z\", \"costo_total\": \"30.00\", \"producto_id\": 2, \"precio_total\": \"24.00\", \"descuento_uni\": \"1.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"1.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"1.00\", \"tp_descuento_uni\": 4, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 4}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:10:31', '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(131, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 3 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 40, \"hora\": \"10:10:44\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:10:44.000000Z\", \"updated_at\": \"2026-12-09T14:10:44.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 3, \"registro_id\": 77, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 14}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:10:44', '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(132, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 77, \"hora\": \"10:10:44\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"3.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"3.00\", \"cancelado\": 3, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:10:44.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:10:44.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V77\", \"venta_metodos\": [{\"id\": 83, \"monto\": \"3.00\", \"venta_id\": 77, \"created_at\": \"2026-12-09T14:10:44.000000Z\", \"updated_at\": \"2026-12-09T14:10:44.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 95, \"total\": \"3.00\", \"precio\": \"1.00\", \"status\": 1, \"cantidad\": 3, \"total_sd\": \"3.00\", \"venta_id\": 77, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"3.00\", \"created_at\": \"2026-12-09T14:10:44.000000Z\", \"precio_uni\": \"1.00\", \"updated_at\": \"2026-12-09T14:10:44.000000Z\", \"costo_total\": \"0.90\", \"producto_id\": 1, \"precio_total\": \"1.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:10:44', '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(133, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 72 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 41, \"hora\": \"10:11:22\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-09\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-09T14:11:22.000000Z\", \"updated_at\": \"2026-12-09T14:11:22.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 72, \"registro_id\": 78, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 14}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-09', '10:11:22', '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(134, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 78, \"hora\": \"10:11:22\", \"fecha\": \"2026-12-09\", \"saldo\": \"0.00\", \"total\": \"72.00\", \"nit_ci\": \"0\", \"user_id\": 1, \"subtotal\": \"72.00\", \"cancelado\": 72, \"descuento\": \"0\", \"cliente_id\": null, \"created_at\": \"2026-12-09T14:11:22.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-09T14:11:22.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V78\", \"venta_metodos\": [{\"id\": 84, \"monto\": \"12.00\", \"venta_id\": 78, \"created_at\": \"2026-12-09T14:11:22.000000Z\", \"updated_at\": \"2026-12-09T14:11:22.000000Z\", \"metodo_pago_id\": 1}, {\"id\": 85, \"monto\": \"60.00\", \"venta_id\": 78, \"created_at\": \"2026-12-09T14:11:22.000000Z\", \"updated_at\": \"2026-12-09T14:11:22.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-09\", \"venta_detalles\": [{\"id\": 96, \"total\": \"72.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 3, \"total_sd\": \"75.00\", \"venta_id\": 78, \"porcen_dt\": 0, \"porcen_du\": 4, \"total_uni\": \"72.00\", \"created_at\": \"2026-12-09T14:11:22.000000Z\", \"precio_uni\": \"24.00\", \"updated_at\": \"2026-12-09T14:11:22.000000Z\", \"costo_total\": \"45.00\", \"producto_id\": 2, \"precio_total\": \"24.00\", \"descuento_uni\": \"1.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"1.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"1.00\", \"tp_descuento_uni\": 4, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 4}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-09', '10:11:22', '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(135, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"345345\", \"id\": 3, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"MARIO\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"GONZALES\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-10T14:57:53.000000Z\", \"updated_at\": \"2026-12-10T14:57:53.000000Z\", \"fecha_registro\": \"2026-12-10\"}', NULL, 'CLIENTES', '2026-12-10', '10:57:53', '2026-12-10 14:57:53', '2026-12-10 14:57:53'),
(136, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"876876\", \"id\": 4, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"ALEX\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"MARTINEZ\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-10T14:59:25.000000Z\", \"updated_at\": \"2026-12-10T14:59:25.000000Z\", \"fecha_registro\": \"2026-12-10\"}', NULL, 'CLIENTES', '2026-12-10', '10:59:25', '2026-12-10 14:59:25', '2026-12-10 14:59:25'),
(137, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"876876\", \"id\": 45, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"ALEX\", \"materno\": \"\", \"paterno\": \"MARTINEZ\", \"role_id\": null, \"usuario\": \"AMARTINEZ\", \"created_at\": \"2026-12-10T15:10:20.000000Z\", \"updated_at\": \"2026-12-10T15:10:20.000000Z\", \"fecha_registro\": \"2026-12-10\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-10', '11:10:20', '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(138, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 139 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 42, \"hora\": \"11:10:19\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-10\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-10T15:10:20.000000Z\", \"updated_at\": \"2026-12-10T15:10:20.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 139, \"registro_id\": 79, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 15}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-10', '11:10:20', '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(139, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 79, \"hora\": \"11:10:19\", \"fecha\": \"2026-12-10\", \"saldo\": \"0.00\", \"total\": \"139.00\", \"nit_ci\": \"876876 LP\", \"user_id\": 1, \"subtotal\": \"139.00\", \"cancelado\": 139, \"descuento\": \"0\", \"cliente_id\": 4, \"created_at\": \"2026-12-10T15:10:19.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-10T15:10:19.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V79\", \"venta_metodos\": [{\"id\": 86, \"monto\": \"100.00\", \"venta_id\": 79, \"created_at\": \"2026-12-10T15:10:19.000000Z\", \"updated_at\": \"2026-12-10T15:10:19.000000Z\", \"metodo_pago_id\": 1}, {\"id\": 87, \"monto\": \"39.00\", \"venta_id\": 79, \"created_at\": \"2026-12-10T15:10:19.000000Z\", \"updated_at\": \"2026-12-10T15:10:19.000000Z\", \"metodo_pago_id\": 2}], \"fecha_registro\": \"2026-12-10\", \"venta_detalles\": [{\"id\": 97, \"total\": \"25.00\", \"precio\": \"25.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"25.00\", \"venta_id\": 79, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"25.00\", \"created_at\": \"2026-12-10T15:10:19.000000Z\", \"precio_uni\": \"25.00\", \"updated_at\": \"2026-12-10T15:10:19.000000Z\", \"costo_total\": \"15.00\", \"producto_id\": 2, \"precio_total\": \"25.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}, {\"id\": 98, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 79, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-10T15:10:19.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-10T15:10:19.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-10', '11:10:20', '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(140, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN PRODUCTO', '{\"id\": 10, \"tipo\": \"SERVICIO\", \"activo\": \"1\", \"codigo\": \"P0010\", \"nombre\": \"CASILLEROS MENSUAL\", \"precio\": \"90\", \"created_at\": \"2026-12-11T12:50:45.000000Z\", \"indefinido\": \"0\", \"updated_at\": \"2026-12-11T12:50:45.000000Z\", \"duracion_dias\": \"30\", \"fecha_registro\": \"2026-12-11\", \"caracteristicas\": null}', NULL, 'PRODUCTOS', '2026-12-11', '08:50:45', '2026-12-11 12:50:45', '2026-12-11 12:50:45'),
(141, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"456456456\", \"id\": 5, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"MARIA\", \"materno\": \"MAMANI\", \"nom_ref\": null, \"paterno\": \"MAMANI\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-11T14:05:51.000000Z\", \"updated_at\": \"2026-12-11T14:05:51.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:05:51', '2026-12-11 14:05:51', '2026-12-11 14:05:51'),
(142, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"567567567\", \"id\": 6, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"FERNANDO\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"CONDORI\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-11T14:06:42.000000Z\", \"updated_at\": \"2026-12-11T14:06:42.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:06:42', '2026-12-11 14:06:42', '2026-12-11 14:06:42'),
(143, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"543312\", \"id\": 7, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"MARTIN\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"CONDORI\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-11T14:07:39.000000Z\", \"updated_at\": \"2026-12-11T14:07:39.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:07:39', '2026-12-11 14:07:39', '2026-12-11 14:07:39'),
(144, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"987987987\", \"id\": 8, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"FRANZ\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"SALINAS\", \"fono_ref\": null, \"fecha_nac\": \"2002-01-01\", \"created_at\": \"2026-12-11T14:09:48.000000Z\", \"updated_at\": \"2026-12-11T14:09:48.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:09:48', '2026-12-11 14:09:48', '2026-12-11 14:09:48'),
(145, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"2323423\", \"id\": 9, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"ALEXIS\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"CARVAJAL\", \"fono_ref\": null, \"fecha_nac\": \"2001-01-01\", \"created_at\": \"2026-12-11T14:12:04.000000Z\", \"updated_at\": \"2026-12-11T14:12:04.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:12:04', '2026-12-11 14:12:04', '2026-12-11 14:12:04'),
(146, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"4533433\", \"id\": 10, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"GONZALE\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"CONDORI\", \"fono_ref\": null, \"fecha_nac\": \"1999-01-01\", \"created_at\": \"2026-12-11T14:13:27.000000Z\", \"updated_at\": \"2026-12-11T14:13:27.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:13:27', '2026-12-11 14:13:27', '2026-12-11 14:13:27'),
(147, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"56456456\", \"id\": 11, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"MARCO\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"CONDORI\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-11T14:16:27.000000Z\", \"updated_at\": \"2026-12-11T14:16:27.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:16:27', '2026-12-11 14:16:27', '2026-12-11 14:16:27'),
(148, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"45645645645\", \"id\": 12, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"JUAN JOSE\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"MARTINEZ\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-11T14:16:52.000000Z\", \"updated_at\": \"2026-12-11T14:16:52.000000Z\", \"fecha_registro\": \"2026-12-11\"}', NULL, 'CLIENTES', '2026-12-11', '10:16:52', '2026-12-11 14:16:52', '2026-12-11 14:16:52'),
(149, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"45645645645\", \"id\": 46, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": \"12-45645645645\", \"correo\": null, \"nombre\": \"JUAN JOSE\", \"materno\": \"\", \"paterno\": \"MARTINEZ\", \"role_id\": null, \"usuario\": \"JMARTINEZ\", \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"fecha_registro\": \"2026-12-11\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-11', '10:18:36', '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(150, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 204 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 43, \"hora\": \"10:18:36\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-11\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 204, \"registro_id\": 81, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 15}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-11', '10:18:36', '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(151, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 81, \"hora\": \"10:18:36\", \"fecha\": \"2026-12-11\", \"saldo\": \"0.00\", \"total\": \"204.00\", \"nit_ci\": \"4533433 LP\", \"user_id\": 1, \"subtotal\": \"204.00\", \"cancelado\": 204, \"descuento\": \"0\", \"cliente_id\": 10, \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V81\", \"venta_metodos\": [{\"id\": 90, \"monto\": \"200.00\", \"venta_id\": 81, \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"metodo_pago_id\": 2}, {\"id\": 91, \"monto\": \"4.00\", \"venta_id\": 81, \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-11\", \"venta_detalles\": [{\"id\": 100, \"total\": \"90.00\", \"precio\": \"90.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"90.00\", \"venta_id\": 81, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"90.00\", \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"precio_uni\": \"90.00\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 10, \"precio_total\": \"90.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}, {\"id\": 101, \"total\": \"114.00\", \"precio\": \"120.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"120.00\", \"venta_id\": 81, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"114.00\", \"created_at\": \"2026-12-11T14:18:36.000000Z\", \"precio_uni\": \"114.00\", \"updated_at\": \"2026-12-11T14:18:36.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 3, \"precio_total\": \"114.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"6.00\", \"porcen_promocion\": 5, \"tm_descuento_uni\": \"6.00\", \"tp_descuento_uni\": 5, \"descuento_promocion\": \"6.00\", \"desc_final_porcentaje\": 5}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-11', '10:18:36', '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(152, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN CLIENTE', '{\"ci\": \"546456\", \"id\": 13, \"dir\": null, \"fono\": null, \"ci_exp\": \"LP\", \"correo\": null, \"nombre\": \"EVA\", \"materno\": null, \"nom_ref\": null, \"paterno\": \"GONZALES\", \"fono_ref\": null, \"fecha_nac\": \"2000-01-01\", \"created_at\": \"2026-12-17T14:43:56.000000Z\", \"updated_at\": \"2026-12-17T14:43:56.000000Z\", \"fecha_registro\": \"2026-12-17\"}', NULL, 'CLIENTES', '2026-12-17', '10:43:56', '2026-12-17 14:43:56', '2026-12-17 14:43:56'),
(153, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN USUARIO', '{\"ci\": \"546456\", \"id\": 47, \"fono\": null, \"tipo\": \"CLIENTE\", \"acceso\": 1, \"ci_exp\": \"LP\", \"codigo\": \"13-546456\", \"correo\": null, \"nombre\": \"EVA\", \"materno\": \"\", \"paterno\": \"GONZALES\", \"role_id\": null, \"usuario\": \"EGONZALES\", \"created_at\": \"2026-12-17T14:44:18.000000Z\", \"updated_at\": \"2026-12-17T14:44:18.000000Z\", \"fecha_registro\": \"2026-12-17\", \"sucursal_todos\": 0}', NULL, 'USUARIOS', '2026-12-17', '10:44:18', '2026-12-17 14:44:18', '2026-12-17 14:44:18'),
(154, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UN INGRESO DE BS. 280 EN LA SUCURSAL SUCURSAL 1', '{\"id\": 44, \"hora\": \"10:44:18\", \"tipo\": \"VENTA\", \"fecha\": \"2026-12-17\", \"modulo\": \"Venta\", \"user_id\": 1, \"created_at\": \"2026-12-17T14:44:18.000000Z\", \"updated_at\": \"2026-12-17T14:44:18.000000Z\", \"descripcion\": \"INGRESO POR VENTA\", \"monto_total\": 280, \"registro_id\": 82, \"sucursal_id\": 1, \"tipo_movimiento\": \"INGRESO\", \"apertura_caja_id\": 15}', NULL, 'MOVIMIENTO DE CAJAS', '2026-12-17', '10:44:18', '2026-12-17 14:44:18', '2026-12-17 14:44:18'),
(155, 1, 'CREACIÓN', 'EL USUARIO admin REGISTRO UNA VENTA', '{\"id\": 82, \"hora\": \"10:44:18\", \"fecha\": \"2026-12-17\", \"saldo\": \"0.00\", \"total\": \"280.00\", \"nit_ci\": \"546456 LP\", \"user_id\": 1, \"subtotal\": \"280.00\", \"cancelado\": 280, \"descuento\": \"0\", \"cliente_id\": 13, \"created_at\": \"2026-12-17T14:44:18.000000Z\", \"tipo_venta\": \"AL CONTADO\", \"updated_at\": \"2026-12-17T14:44:18.000000Z\", \"sucursal_id\": 1, \"codigo_venta\": \"V82\", \"venta_metodos\": [{\"id\": 92, \"monto\": \"280.00\", \"venta_id\": 82, \"created_at\": \"2026-12-17T14:44:18.000000Z\", \"updated_at\": \"2026-12-17T14:44:18.000000Z\", \"metodo_pago_id\": 1}], \"fecha_registro\": \"2026-12-17\", \"venta_detalles\": [{\"id\": 102, \"total\": \"280.00\", \"precio\": \"280.00\", \"status\": 1, \"cantidad\": 1, \"total_sd\": \"280.00\", \"venta_id\": 82, \"porcen_dt\": 0, \"porcen_du\": 0, \"total_uni\": \"280.00\", \"created_at\": \"2026-12-17T14:44:18.000000Z\", \"precio_uni\": \"280.00\", \"updated_at\": \"2026-12-17T14:44:18.000000Z\", \"costo_total\": \"0.00\", \"producto_id\": 8, \"precio_total\": \"280.00\", \"descuento_uni\": \"0.00\", \"descuento_total\": \"0.00\", \"desc_final_monto\": \"0.00\", \"porcen_promocion\": 0, \"tm_descuento_uni\": \"0.00\", \"tp_descuento_uni\": 0, \"descuento_promocion\": \"0.00\", \"desc_final_porcentaje\": 0}], \"porcentaje_descuento\": \"0\"}', NULL, 'VENTAS', '2026-12-17', '10:44:18', '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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
  `fecha_vencimiento` date DEFAULT NULL,
  `costo` decimal(24,2) NOT NULL,
  `subtotal` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_detalles`
--

INSERT INTO `ingreso_detalles` (`id`, `sucursal_id`, `ingreso_producto_id`, `tipo_ingreso_id`, `producto_id`, `cantidad`, `verificado`, `faltantes`, `repuesto`, `observacion`, `cantidad_fisica`, `cantidad_salida`, `disponible`, `fecha_vencimiento`, `costo`, `subtotal`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 1, 2, 50, 35, 0, 15, NULL, 50, 20.00, 30.00, '2027-01-01', 15.00, 750.00, '2026-11-30 14:12:04', '2026-12-10 15:10:19'),
(2, 1, 3, 1, 1, 100, 100, 0, 0, NULL, 100, 53.00, 69.00, NULL, 0.30, 30.00, '2026-11-30 15:06:31', '2026-12-09 14:10:44'),
(3, 1, 4, 1, 1, 50, 50, 0, 0, NULL, 50, 22.00, 39.00, NULL, 0.45, 22.50, '2026-12-01 15:26:31', '2026-12-03 12:36:31'),
(24, 2, 4, 22, 1, 10, 10, NULL, 0, 'TRASPASO AGUAS 500 ML', 10, 0.00, 10.00, NULL, 0.45, 4.50, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(25, 2, 3, 22, 1, 20, 20, NULL, 0, 'TRASPASO AGUAS 500 ML', 20, 0.00, 20.00, NULL, 0.30, 6.00, '2026-12-02 14:07:42', '2026-12-02 14:07:42');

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

--
-- Volcado de datos para la tabla `ingreso_faltantes`
--

INSERT INTO `ingreso_faltantes` (`id`, `ingreso_producto_id`, `ingreso_detalle_id`, `cantidad`, `user_id`, `fecha`, `hora`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 15, 1, '2026-11-30', '11:03:59', '2026-11-30 15:03:59', '2026-11-30 15:03:59');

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
  `monto_efectivo` decimal(24,2) NOT NULL,
  `monto_qr` decimal(24,2) NOT NULL,
  `monto_total` decimal(24,2) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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

INSERT INTO `ingreso_productos` (`id`, `codigo`, `sucursal_id`, `tipo_ingreso_id`, `proveedor_id`, `descripcion`, `total`, `cancelado`, `saldo`, `tipo_compra`, `fecha_registro`, `user_id`, `estado_ingreso`, `estado_faltantes`, `status`, `created_at`, `updated_at`) VALUES
(2, 'C001', 1, 1, 1, '', 750.00, 0.00, 750.00, 'CRÉDITO', '2026-11-30', 1, 'VERIFICADO', 'COMPLETO', 1, '2026-11-30 14:12:04', '2026-11-30 15:03:59'),
(3, 'C002', 1, 1, 2, '', 30.00, 0.00, 30.00, 'CRÉDITO', '2026-11-30', 1, 'VERIFICADO', 'SIN FALTANTES', 1, '2026-11-30 15:06:31', '2026-11-30 15:06:51'),
(4, 'C003', 1, 1, 1, '', 22.50, 10.00, 12.50, 'CRÉDITO', '2026-12-01', 1, 'VERIFICADO', 'SIN FALTANTES', 1, '2026-12-01 15:26:31', '2026-12-01 15:29:21');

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
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ingreso_recepcions`
--

INSERT INTO `ingreso_recepcions` (`id`, `ingreso_producto_id`, `ingreso_detalle_id`, `sucursal_id`, `producto_id`, `cantidad`, `tipo`, `fecha`, `hora`, `user_id`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 1, 2, 25, 'RECEPCION', '2026-11-30', '10:51:45', 1, '2026-11-30 14:51:45', '2026-11-30 14:51:45'),
(2, 2, 1, 2, 2, 10, 'RECEPCION', '2026-11-30', '10:51:45', 1, '2026-11-30 14:51:45', '2026-11-30 14:51:45'),
(3, 2, 1, 2, 2, 15, 'FALTANTE', '2026-11-30', '11:03:59', 1, '2026-11-30 15:03:59', '2026-11-30 15:03:59'),
(4, 3, 2, 1, 1, 100, 'RECEPCION', '2026-11-30', '11:06:51', 1, '2026-11-30 15:06:51', '2026-11-30 15:06:51'),
(5, 4, 3, 1, 1, 50, 'RECEPCION', '2026-12-01', '11:29:21', 1, '2026-12-01 15:29:21', '2026-12-01 15:29:21');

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

INSERT INTO `inscripcions` (`id`, `sucursal_id`, `user_cliente_id`, `cliente_id`, `producto_id`, `venta_detalle_id`, `declaracion_jurada`, `fecha_inicio`, `estado`, `dias_restantes`, `fecha_fin`, `fecha`, `hora`, `qr_enviado_at`, `user_id`, `status`, `created_at`, `updated_at`) VALUES
(15, 1, 24, 1, 3, 35, NULL, '2026-11-27', 1, 22, '2026-12-27', '2026-11-27', '13:32:15', NULL, 1, 1, '2026-11-27 17:32:15', '2026-12-04 14:10:33'),
(16, 1, 24, 1, 3, 37, NULL, '2026-11-28', 1, 30, '2026-12-27', '2026-11-28', '09:09:04', NULL, 1, 1, '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(17, 1, 24, 1, 3, 37, NULL, '2026-11-28', 1, 30, '2026-12-27', '2026-11-28', '09:09:04', NULL, 1, 1, '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(18, 1, 24, 1, 3, 38, NULL, '2026-11-28', 1, 24, '2026-12-27', '2026-11-28', '09:10:44', NULL, 1, 1, '2026-11-28 13:10:44', '2026-12-04 14:58:52'),
(37, 1, 44, 2, 3, 79, NULL, '2026-12-08', 1, 30, '2027-01-06', '2026-12-08', '13:21:35', NULL, 1, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(38, 1, 45, 4, 3, 98, NULL, '2026-12-10', 1, 30, '2027-01-08', '2026-12-10', '11:10:19', NULL, 1, 1, '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(39, 1, 46, 12, 3, 101, NULL, '2026-12-12', 1, 30, '2027-01-10', '2026-12-11', '10:18:36', NULL, 1, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(40, 1, 47, 13, 8, 102, NULL, '2026-12-17', 1, 14, NULL, '2026-12-17', '10:44:18', NULL, 1, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:49');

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

--
-- Volcado de datos para la tabla `inscripcion_pausas`
--

INSERT INTO `inscripcion_pausas` (`id`, `inscripcion_id`, `fecha_solicitud`, `fecha_inicio`, `fecha_fin_pausa`, `dias_pausa`, `dias_restantes`, `fecha_fin_anterior`, `fecha_fin_nueva`, `justificacion`, `estado`, `user_id`, `user_aplicacion_id`, `fecha_aplicacion`, `fecha_reactivacion`, `created_at`, `updated_at`) VALUES
(2, 18, '2026-12-04', '2026-12-04', '2026-12-13', 10, 24, '2026-12-27', '2026-12-27', 'primera pausa', 'FINALIZADA', 1, 1, '2026-12-04 10:25:15', '2026-12-04 10:50:16', '2026-12-04 14:25:15', '2026-12-04 14:50:16'),
(3, 18, '2026-12-04', '2026-12-04', '2026-12-13', 10, 24, '2026-12-27', '2026-12-27', 'pausa 2', 'FINALIZADA', 1, 1, '2026-12-04 10:52:54', '2026-12-04 10:54:57', '2026-12-04 14:52:54', '2026-12-04 14:54:57'),
(4, 18, '2026-12-04', '2026-12-04', '2026-12-13', 10, 24, '2026-12-27', '2026-12-27', 'pausa 3', 'FINALIZADA', 1, 1, '2026-12-04 10:58:13', '2026-12-04 10:58:52', '2026-12-04 14:58:13', '2026-12-04 14:58:52');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `kardex_productos`
--

CREATE TABLE `kardex_productos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED DEFAULT NULL,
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

--
-- Volcado de datos para la tabla `kardex_productos`
--

INSERT INTO `kardex_productos` (`id`, `sucursal_id`, `ingreso_detalle_id`, `tipo_registro`, `registro_id`, `modulo`, `producto_id`, `detalle`, `precio`, `tipo_is`, `cantidad_ingreso`, `cantidad_salida`, `cantidad_saldo`, `cu`, `monto_ingreso`, `monto_salida`, `monto_saldo`, `fecha`, `user_id`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'INGRESO DE PRODUCTO', 1, 'IngresoRecepcion', 2, 'POR COMPRAS', 15.00, 'INGRESO', 25, 0, 25, 15.00, 375.00, 0.00, 375.00, '2026-11-30', NULL, 1, '2026-11-30 14:51:45', '2026-11-30 14:51:45'),
(2, 2, 1, 'INGRESO DE PRODUCTO', 2, 'IngresoRecepcion', 2, 'POR COMPRAS', 15.00, 'INGRESO', 10, 0, 10, 15.00, 150.00, 0.00, 150.00, '2026-11-30', NULL, 1, '2026-11-30 14:51:45', '2026-11-30 14:51:45'),
(3, 2, 1, 'INGRESO DE PRODUCTO', 3, 'IngresoRecepcion', 2, 'POR COMPRAS', 15.00, 'INGRESO', 15, 0, 25, 15.00, 225.00, 0.00, 375.00, '2026-11-30', NULL, 1, '2026-11-30 15:03:59', '2026-11-30 15:03:59'),
(4, 1, 2, 'INGRESO DE PRODUCTO', 4, 'IngresoRecepcion', 1, 'POR COMPRAS', 0.30, 'INGRESO', 100, 0, 100, 0.30, 30.00, 0.00, 30.00, '2026-11-30', NULL, 1, '2026-11-30 15:06:51', '2026-11-30 15:06:51'),
(5, 1, 3, 'INGRESO DE PRODUCTO', 5, 'IngresoRecepcion', 1, 'POR COMPRAS', 0.45, 'INGRESO', 50, 0, 150, 0.45, 22.50, 0.00, 52.50, '2026-12-01', NULL, 1, '2026-12-01 15:29:21', '2026-12-01 15:29:21'),
(49, 1, 3, 'TRASPASO DE PRODUCTOS', 25, 'TraspasoDetalle', 1, 'TRASPASO AGUAS 500 ML', 0.45, 'EGRESO', 0, 10, 140, 0.45, 0.00, 4.50, 48.00, '2026-12-02', NULL, 1, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(50, 2, 24, 'TRASPASO DE PRODUCTOS', 24, 'IngresoDetalle', 1, 'TRASPASO AGUAS 500 ML', 0.45, 'INGRESO', 10, 0, 10, 0.45, 4.50, 0.00, 4.50, '2026-12-02', NULL, 1, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(51, 1, 2, 'TRASPASO DE PRODUCTOS', 26, 'TraspasoDetalle', 1, 'TRASPASO AGUAS 500 ML', 0.30, 'EGRESO', 0, 20, 120, 0.30, 0.00, 6.00, 42.00, '2026-12-02', NULL, 1, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(52, 2, 25, 'TRASPASO DE PRODUCTOS', 25, 'IngresoDetalle', 1, 'TRASPASO AGUAS 500 ML', 0.30, 'INGRESO', 20, 0, 30, 0.30, 6.00, 0.00, 10.50, '2026-12-02', NULL, 1, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(53, 1, 3, 'SALIDA DE PRODUCTO', 1, 'SalidaDetalle', 1, 'POR PERDIDA', 0.45, 'EGRESO', 0, 1, 119, 0.45, 0.00, 0.45, 41.55, '2026-12-03', NULL, 1, '2026-12-03 12:36:31', '2026-12-03 12:36:31'),
(54, 1, 2, 'SALIDA DE PRODUCTO', 2, 'SalidaDetalle', 1, 'POR PERDIDA', 0.30, 'EGRESO', 0, 2, 117, 0.30, 0.00, 0.60, 40.95, '2026-12-03', NULL, 1, '2026-12-03 12:36:32', '2026-12-03 12:36:32');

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
(53, '2026_12_11_085626_create_cliente_servicios_table', 6);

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
(13, 1, NULL, 'VENTA', 'Venta', 35, 120.00, 'INGRESO', 'INGRESO POR VENTA', '2026-11-27', '13:32:15', 1, 1, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(14, 1, NULL, 'VENTA', 'Venta', 38, 60.00, 'INGRESO', 'INGRESO POR VENTA', '2026-11-28', '09:10:44', 1, 1, '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(27, 1, 1, 'VENTA', 'Venta', 63, 115.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-08', '13:21:35', 1, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(32, 1, 1, 'VENTA', 'Venta', 68, 25.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-08', '13:49:38', 1, 1, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(33, 1, 1, 'VENTA', 'Venta', 69, 50.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-08', '13:50:41', 1, 1, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(34, 1, 11, 'VENTA', 'Venta', 71, 51.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:05:05', 1, 1, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(35, 1, 12, 'VENTA', 'Venta', 72, 26.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:07:08', 1, 1, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(36, 1, 12, 'VENTA', 'Venta', 73, 75.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:07:30', 1, 1, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(37, 1, 13, 'VENTA', 'Venta', 74, 120.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:09:06', 1, 1, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(38, 1, 13, 'VENTA', 'Venta', 75, 3.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:09:21', 1, 1, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(39, 1, 14, 'VENTA', 'Venta', 76, 48.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:10:31', 1, 1, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(40, 1, 14, 'VENTA', 'Venta', 77, 3.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:10:44', 1, 1, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(41, 1, 14, 'VENTA', 'Venta', 78, 72.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-09', '10:11:22', 1, 1, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(42, 1, 15, 'VENTA', 'Venta', 79, 139.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-10', '11:10:19', 1, 1, '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(43, 1, 15, 'VENTA', 'Venta', 81, 204.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-11', '10:18:36', 1, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(44, 1, 15, 'VENTA', 'Venta', 82, 280.00, 'INGRESO', 'INGRESO POR VENTA', '2026-12-17', '10:44:18', 1, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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
(1, 13, 1, 120.00, 1, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(2, 14, 1, 60.00, 1, '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(3, 27, 1, 100.00, 1, '2026-12-08 17:21:36', '2026-12-08 17:21:36'),
(4, 27, 2, 15.00, 0, '2026-12-08 17:21:36', '2026-12-08 17:21:36'),
(7, 33, 1, 50.00, 1, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(8, 32, 1, 25.00, 1, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(9, 34, 1, 51.00, 1, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(10, 35, 1, 26.00, 1, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(11, 36, 1, 75.00, 1, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(12, 37, 1, 60.00, 1, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(13, 37, 2, 60.00, 0, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(14, 38, 1, 3.00, 1, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(15, 39, 1, 48.00, 1, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(16, 40, 1, 3.00, 1, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(17, 41, 1, 12.00, 1, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(18, 41, 2, 60.00, 0, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(19, 42, 1, 100.00, 1, '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(20, 42, 2, 39.00, 0, '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(21, 43, 2, 200.00, 0, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(22, 43, 1, 4.00, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(23, 44, 1, 280.00, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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

--
-- Volcado de datos para la tabla `notificacions`
--

INSERT INTO `notificacions` (`id`, `tipo`, `modulo`, `registro_id`, `descripcion`, `fecha`, `hora`, `created_at`, `updated_at`) VALUES
(1, 'STOCK IGUAL AL MINIMO', 'ProductoSucursal', 24, 'EL PRODUCTO AGUA 500 ML, DE LA SUCURSAL SUCURSAL 2, LLEGO AL STOCK MÍNIMO DE 10; STOCK ACTUAL DE 10', '2026-12-02', '10:07:00', '2026-12-02 14:07:42', '2026-12-02 14:07:42');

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

--
-- Volcado de datos para la tabla `notificacion_users`
--

INSERT INTO `notificacion_users` (`id`, `notificacion_id`, `user_id`, `visto`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, '2026-12-02 14:07:42', '2026-12-04 15:31:45');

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

--
-- Volcado de datos para la tabla `producto_sucursals`
--

INSERT INTO `producto_sucursals` (`id`, `sucursal_id`, `producto_id`, `stock_actual`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 25, '2026-11-30 14:51:45', '2026-11-30 14:51:45'),
(2, 2, 2, 25, '2026-11-30 14:51:45', '2026-11-30 15:03:59'),
(3, 1, 1, 117, '2026-11-30 15:06:51', '2026-12-03 12:36:32'),
(24, 2, 1, 30, '2026-12-02 14:07:42', '2026-12-02 14:07:42');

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
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `observacion` varchar(900) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `salida_detalles`
--

INSERT INTO `salida_detalles` (`id`, `salida_producto_id`, `tipo_salida_id`, `ingreso_detalle_id`, `producto_id`, `cantidad`, `observacion`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 3, 1, 1, NULL, '2026-12-03 12:36:31', '2026-12-03 12:36:31'),
(2, 1, 1, 2, 1, 2, NULL, '2026-12-03 12:36:32', '2026-12-03 12:36:32');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `salida_productos`
--

CREATE TABLE `salida_productos` (
  `id` bigint UNSIGNED NOT NULL,
  `sucursal_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `descripcion` varchar(800) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `salida_productos`
--

INSERT INTO `salida_productos` (`id`, `sucursal_id`, `cantidad`, `descripcion`, `fecha_registro`, `user_id`, `created_at`, `updated_at`) VALUES
(1, 1, 3, '', '2026-12-03', 1, '2026-12-03 12:36:31', '2026-12-03 12:36:31');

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
  `codigo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad` double NOT NULL,
  `descripcion` varchar(900) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_registro` date NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `traspasos`
--

INSERT INTO `traspasos` (`id`, `sucursal_origen_id`, `sucursal_destino_id`, `codigo`, `cantidad`, `descripcion`, `fecha_registro`, `user_id`, `created_at`, `updated_at`) VALUES
(25, 1, 2, 't001', 30, 'TRASPASO AGUAS 500 ML', '2026-12-02', 1, '2026-12-02 14:07:42', '2026-12-02 14:07:42');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `traspaso_detalles`
--

CREATE TABLE `traspaso_detalles` (
  `id` bigint UNSIGNED NOT NULL,
  `traspaso_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED DEFAULT NULL,
  `producto_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `observacion` varchar(900) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `traspaso_detalles`
--

INSERT INTO `traspaso_detalles` (`id`, `traspaso_id`, `ingreso_detalle_id`, `producto_id`, `cantidad`, `observacion`, `created_at`, `updated_at`) VALUES
(25, 25, 3, 1, 10, NULL, '2026-12-02 14:07:42', '2026-12-02 14:07:42'),
(26, 25, 2, 1, 20, NULL, '2026-12-02 14:07:42', '2026-12-02 14:07:42');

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
(2, 'JPERES1', '1-123456', 'JUAN', 'PERES', 'MAMANI', '123456', 'LP', '$2y$12$7P.LW3ydVj2KN1vPOlg7wucMe5/20TbMrLyVyAb89bYOYKdnlZLsy', '67676767', 'juan@gmail.com', '2_3a1abb60-83ed-4641-b2df-e190ed816c23.jpg', 'EMPLEADO', 3, 0, '2026-11-11', 1, 1, '2026-11-11 22:50:13', '2026-11-11 23:02:54'),
(24, 'JPERES', '2-123456', 'JUAN', 'PERES', 'MAMANI', '123456', 'CB', '$2y$12$xzoDBQGV6QvQdJGzWk8Uq.Bd.39AeW/PUadoP4IThUSorOqpzfwi2', '67676767', 'juan@gmail.copm', NULL, 'CLIENTE', NULL, 0, '2026-11-27', 1, 1, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(44, 'JGONZALES', NULL, 'JOSE', 'GONZALES', '', '234234', 'LP', '$2y$12$sOm.iPALL3meQYmFxTBYIejlec32K5kVvoUILwR.QpcOlqGS9l2A2', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-08', 1, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(45, 'AMARTINEZ', '4-876876', 'ALEX', 'MARTINEZ', '', '876876', 'LP', '$2y$12$ndsll1Q1kmXK1qFD/TlUuOLE9.dD0IhFjNhOVA54P6pLOtu5B/Bji', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-10', 1, 1, '2026-12-10 15:10:20', '2026-12-10 15:10:20'),
(46, 'JMARTINEZ', '12-45645645645', 'JUAN JOSE', 'MARTINEZ', '', '45645645645', 'LP', '$2y$12$q9ezwWgAmnYn6KU46AeHfuA2IrI6zXWAilXfg.FyhLjguCVXTgE4K', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-11', 1, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(47, 'EGONZALES', '13-546456', 'EVA', 'GONZALES', '', '546456', 'LP', '$2y$12$7d45r69yJ7.eZDcj4Fnci.2Bo3wxyEfNaWR3iUj4n1QYA5lesedxW', NULL, NULL, NULL, 'CLIENTE', NULL, 0, '2026-12-17', 1, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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

--
-- Volcado de datos para la tabla `user_sucursals`
--

INSERT INTO `user_sucursals` (`id`, `user_id`, `sucursal_id`, `created_at`, `updated_at`) VALUES
(9, 2, 1, '2026-11-11 23:02:54', '2026-11-11 23:02:54'),
(10, 2, 2, '2026-11-11 23:02:54', '2026-11-11 23:02:54'),
(11, 2, 3, '2026-11-11 23:02:54', '2026-11-11 23:02:54');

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
(35, 'V35', 1, NULL, '0', 'AL CONTADO', 120.00, 0.00, 0, 120.00, 120.00, 0.00, '2026-11-27', '13:32:15', '2026-11-27', 1, 1, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(37, 'V37', 1, NULL, '0', 'CRÉDITO', 160.00, 0.00, 0, 160.00, 0.00, 160.00, '2026-11-28', '09:09:04', '2026-11-28', 1, 1, '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(38, 'V38', 1, NULL, '0', 'CRÉDITO', 120.00, 0.00, 0, 120.00, 60.00, 60.00, '2026-11-28', '09:10:44', '2026-11-28', 1, 1, '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(63, 'V63', 1, NULL, '0', 'AL CONTADO', 115.00, 0.00, 0, 115.00, 115.00, 0.00, '2026-12-08', '13:21:35', '2026-12-08', 1, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(68, 'V68', 1, NULL, '0', 'AL CONTADO', 25.00, 0.00, 0, 25.00, 25.00, 0.00, '2026-12-08', '13:49:38', '2026-12-08', 1, 1, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(69, 'V69', 1, NULL, '0', 'AL CONTADO', 50.00, 0.00, 0, 50.00, 50.00, 0.00, '2026-12-08', '13:50:41', '2026-12-08', 1, 1, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(71, 'V71', 1, NULL, '0', 'AL CONTADO', 51.00, 0.00, 0, 51.00, 51.00, 0.00, '2026-12-09', '10:05:05', '2026-12-09', 1, 1, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(72, 'V72', 1, NULL, '0', 'AL CONTADO', 26.00, 0.00, 0, 26.00, 26.00, 0.00, '2026-12-09', '10:07:08', '2026-12-09', 1, 1, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(73, 'V73', 1, NULL, '0', 'AL CONTADO', 75.00, 0.00, 0, 75.00, 75.00, 0.00, '2026-12-09', '10:07:30', '2026-12-09', 1, 1, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(74, 'V74', 1, NULL, '0', 'AL CONTADO', 120.00, 0.00, 0, 120.00, 120.00, 0.00, '2026-12-09', '10:09:06', '2026-12-09', 1, 1, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(75, 'V75', 1, NULL, '0', 'AL CONTADO', 3.00, 0.00, 0, 3.00, 3.00, 0.00, '2026-12-09', '10:09:21', '2026-12-09', 1, 1, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(76, 'V76', 1, NULL, '0', 'AL CONTADO', 48.00, 0.00, 0, 48.00, 48.00, 0.00, '2026-12-09', '10:10:31', '2026-12-09', 1, 1, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(77, 'V77', 1, NULL, '0', 'AL CONTADO', 3.00, 0.00, 0, 3.00, 3.00, 0.00, '2026-12-09', '10:10:44', '2026-12-09', 1, 1, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(78, 'V78', 1, NULL, '0', 'AL CONTADO', 72.00, 0.00, 0, 72.00, 72.00, 0.00, '2026-12-09', '10:11:22', '2026-12-09', 1, 1, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(79, 'V79', 1, 4, '876876 LP', 'AL CONTADO', 139.00, 0.00, 0, 139.00, 139.00, 0.00, '2026-12-10', '11:10:19', '2026-12-10', 1, 1, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(81, 'V81', 1, 10, '4533433 LP', 'AL CONTADO', 204.00, 0.00, 0, 204.00, 204.00, 0.00, '2026-12-11', '10:18:36', '2026-12-11', 1, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(82, 'V82', 1, 13, '546456 LP', 'AL CONTADO', 280.00, 0.00, 0, 280.00, 280.00, 0.00, '2026-12-17', '10:44:18', '2026-12-17', 1, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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
(35, 35, 3, 1, 120.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 120.00, 120.00, 120.00, 120.00, 0.00, 0.0000000, 0.00, 120.00, 1, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(37, 37, 3, 2, 120.00, 0.00, 0.0000000, 40.00, 33.3333333, 40.00, 33.3333333, 0.00, 0.0000000, 80.00, 80.00, 240.00, 160.00, 40.00, 33.3333333, 0.00, 160.00, 1, '2026-11-28 13:09:04', '2026-11-28 13:09:04'),
(38, 38, 3, 1, 120.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 120.00, 120.00, 120.00, 120.00, 0.00, 0.0000000, 0.00, 120.00, 1, '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(78, 63, 1, 1, 1.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 1.00, 1.00, 1.00, 1.00, 0.00, 0.0000000, 0.30, 1.00, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(79, 63, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(84, 68, 2, 1, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 25.00, 25.00, 0.00, 0.0000000, 15.00, 25.00, 1, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(85, 69, 2, 2, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 50.00, 50.00, 0.00, 0.0000000, 30.00, 50.00, 1, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(87, 71, 2, 2, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 50.00, 50.00, 0.00, 0.0000000, 30.00, 50.00, 1, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(88, 71, 1, 1, 1.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 1.00, 1.00, 1.00, 1.00, 0.00, 0.0000000, 0.30, 1.00, 1, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(89, 72, 1, 1, 1.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 1.00, 1.00, 1.00, 1.00, 0.00, 0.0000000, 0.30, 1.00, 1, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(90, 72, 2, 1, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 25.00, 25.00, 0.00, 0.0000000, 15.00, 25.00, 1, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(91, 73, 2, 3, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 75.00, 75.00, 0.00, 0.0000000, 45.00, 75.00, 1, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(92, 74, 2, 5, 25.00, 1.00, 4.0000000, 0.00, 0.0000000, 1.00, 4.0000000, 0.00, 0.0000000, 24.00, 24.00, 125.00, 120.00, 1.00, 4.0000000, 75.00, 120.00, 1, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(93, 75, 1, 3, 1.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 1.00, 1.00, 3.00, 3.00, 0.00, 0.0000000, 0.90, 3.00, 1, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(94, 76, 2, 2, 25.00, 1.00, 4.0000000, 0.00, 0.0000000, 1.00, 4.0000000, 0.00, 0.0000000, 24.00, 24.00, 50.00, 48.00, 1.00, 4.0000000, 30.00, 48.00, 1, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(95, 77, 1, 3, 1.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 1.00, 1.00, 3.00, 3.00, 0.00, 0.0000000, 0.90, 3.00, 1, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(96, 78, 2, 3, 25.00, 1.00, 4.0000000, 0.00, 0.0000000, 1.00, 4.0000000, 0.00, 0.0000000, 24.00, 24.00, 75.00, 72.00, 1.00, 4.0000000, 45.00, 72.00, 1, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(97, 79, 2, 1, 25.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 25.00, 25.00, 25.00, 25.00, 0.00, 0.0000000, 15.00, 25.00, 1, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(98, 79, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(100, 81, 10, 1, 90.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 90.00, 90.00, 90.00, 90.00, 0.00, 0.0000000, 0.00, 90.00, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(101, 81, 3, 1, 120.00, 0.00, 0.0000000, 6.00, 5.0000000, 6.00, 5.0000000, 0.00, 0.0000000, 114.00, 114.00, 120.00, 114.00, 6.00, 5.0000000, 0.00, 114.00, 1, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(102, 82, 8, 1, 280.00, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 0.00, 0.0000000, 280.00, 280.00, 280.00, 280.00, 0.00, 0.0000000, 0.00, 280.00, 1, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta_lotes`
--

CREATE TABLE `venta_lotes` (
  `id` bigint UNSIGNED NOT NULL,
  `venta_id` bigint UNSIGNED NOT NULL,
  `venta_detalle_id` bigint UNSIGNED NOT NULL,
  `ingreso_detalle_id` bigint UNSIGNED NOT NULL,
  `cantidad` double NOT NULL,
  `costo_unitario` decimal(24,2) NOT NULL,
  `costo_total` decimal(24,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `venta_lotes`
--

INSERT INTO `venta_lotes` (`id`, `venta_id`, `venta_detalle_id`, `ingreso_detalle_id`, `cantidad`, `costo_unitario`, `costo_total`, `created_at`, `updated_at`) VALUES
(20, 63, 78, 2, 1, 0.30, 0.30, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(25, 68, 84, 1, 1, 15.00, 15.00, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(26, 69, 85, 1, 2, 15.00, 30.00, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(28, 71, 87, 1, 2, 15.00, 30.00, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(29, 71, 88, 2, 1, 0.30, 0.30, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(30, 72, 89, 2, 1, 0.30, 0.30, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(31, 72, 90, 1, 1, 15.00, 15.00, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(32, 73, 91, 1, 3, 15.00, 45.00, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(33, 74, 92, 1, 5, 15.00, 75.00, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(34, 75, 93, 2, 3, 0.30, 0.90, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(35, 76, 94, 1, 2, 15.00, 30.00, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(36, 77, 95, 2, 3, 0.30, 0.90, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(37, 78, 96, 1, 3, 15.00, 45.00, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(38, 79, 97, 1, 1, 15.00, 15.00, '2026-12-10 15:10:19', '2026-12-10 15:10:19');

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
(12, 35, 1, 120.00, '2026-11-27 17:32:15', '2026-11-27 17:32:15'),
(13, 38, 1, 60.00, '2026-11-28 13:10:44', '2026-11-28 13:10:44'),
(62, 63, 1, 100.00, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(63, 63, 2, 15.00, '2026-12-08 17:21:35', '2026-12-08 17:21:35'),
(72, 68, 1, 20.00, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(73, 68, 2, 5.00, '2026-12-08 17:49:38', '2026-12-08 17:49:38'),
(74, 69, 1, 50.00, '2026-12-08 17:50:41', '2026-12-08 17:50:41'),
(76, 71, 1, 51.00, '2026-12-09 14:05:05', '2026-12-09 14:05:05'),
(77, 72, 1, 26.00, '2026-12-09 14:07:08', '2026-12-09 14:07:08'),
(78, 73, 1, 75.00, '2026-12-09 14:07:30', '2026-12-09 14:07:30'),
(79, 74, 1, 60.00, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(80, 74, 2, 60.00, '2026-12-09 14:09:06', '2026-12-09 14:09:06'),
(81, 75, 1, 3.00, '2026-12-09 14:09:21', '2026-12-09 14:09:21'),
(82, 76, 1, 48.00, '2026-12-09 14:10:31', '2026-12-09 14:10:31'),
(83, 77, 1, 3.00, '2026-12-09 14:10:44', '2026-12-09 14:10:44'),
(84, 78, 1, 12.00, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(85, 78, 2, 60.00, '2026-12-09 14:11:22', '2026-12-09 14:11:22'),
(86, 79, 1, 100.00, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(87, 79, 2, 39.00, '2026-12-10 15:10:19', '2026-12-10 15:10:19'),
(90, 81, 2, 200.00, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(91, 81, 1, 4.00, '2026-12-11 14:18:36', '2026-12-11 14:18:36'),
(92, 82, 1, 280.00, '2026-12-17 14:44:18', '2026-12-17 14:44:18');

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
  ADD KEY `ingreso_recepcions_user_id_foreign` (`user_id`);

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
  ADD KEY `inscripcions_user_id_foreign` (`user_id`);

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
  ADD KEY `kardex_productos_user_id_foreign` (`user_id`);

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
  ADD KEY `salida_detalles_producto_id_foreign` (`producto_id`);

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
  ADD KEY `traspasos_user_id_foreign` (`user_id`);

--
-- Indices de la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `traspaso_detalles_traspaso_id_foreign` (`traspaso_id`),
  ADD KEY `traspaso_detalles_ingreso_detalle_id_foreign` (`ingreso_detalle_id`),
  ADD KEY `traspaso_detalles_producto_id_foreign` (`producto_id`);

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
  ADD KEY `venta_lotes_ingreso_detalle_id_foreign` (`ingreso_detalle_id`);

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de la tabla `asistencias`
--
ALTER TABLE `asistencias`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de la tabla `cliente_servicios`
--
ALTER TABLE `cliente_servicios`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `cobro_metodos`
--
ALTER TABLE `cobro_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `configuracions`
--
ALTER TABLE `configuracions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `detalle_promocions`
--
ALTER TABLE `detalle_promocions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=156;

--
-- AUTO_INCREMENT de la tabla `ingreso_detalles`
--
ALTER TABLE `ingreso_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT de la tabla `ingreso_faltantes`
--
ALTER TABLE `ingreso_faltantes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `ingreso_metodos`
--
ALTER TABLE `ingreso_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ingreso_pagos`
--
ALTER TABLE `ingreso_pagos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ingreso_productos`
--
ALTER TABLE `ingreso_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `ingreso_recepcions`
--
ALTER TABLE `ingreso_recepcions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `inscripcions`
--
ALTER TABLE `inscripcions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT de la tabla `inscripcion_pausas`
--
ALTER TABLE `inscripcion_pausas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `kardex_productos`
--
ALTER TABLE `kardex_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=55;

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
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=54;

--
-- AUTO_INCREMENT de la tabla `modulos`
--
ALTER TABLE `modulos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `movimiento_cajas`
--
ALTER TABLE `movimiento_cajas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=45;

--
-- AUTO_INCREMENT de la tabla `movimiento_metodos`
--
ALTER TABLE `movimiento_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT de la tabla `notificacions`
--
ALTER TABLE `notificacions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `notificacion_users`
--
ALTER TABLE `notificacion_users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `salida_productos`
--
ALTER TABLE `salida_productos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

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
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT de la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT de la tabla `unidad_medidas`
--
ALTER TABLE `unidad_medidas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=48;

--
-- AUTO_INCREMENT de la tabla `user_sucursals`
--
ALTER TABLE `user_sucursals`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=83;

--
-- AUTO_INCREMENT de la tabla `venta_cobros`
--
ALTER TABLE `venta_cobros`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `venta_detalles`
--
ALTER TABLE `venta_detalles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=103;

--
-- AUTO_INCREMENT de la tabla `venta_lotes`
--
ALTER TABLE `venta_lotes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT de la tabla `venta_metodos`
--
ALTER TABLE `venta_metodos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=93;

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
  ADD CONSTRAINT `ingreso_recepcions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `inscripcions`
--
ALTER TABLE `inscripcions`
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
  ADD CONSTRAINT `traspasos_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Filtros para la tabla `traspaso_detalles`
--
ALTER TABLE `traspaso_detalles`
  ADD CONSTRAINT `traspaso_detalles_ingreso_detalle_id_foreign` FOREIGN KEY (`ingreso_detalle_id`) REFERENCES `ingreso_detalles` (`id`),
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
