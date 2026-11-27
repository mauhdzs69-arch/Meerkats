-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Versión del servidor:         8.4.3 - MySQL Community Server - GPL
-- SO del servidor:              Win64
-- HeidiSQL Versión:             12.10.0.7000
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Volcando estructura de base de datos para meerkats
CREATE DATABASE IF NOT EXISTS `meerkats` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `meerkats`;

-- Volcando estructura para tabla meerkats.clientes
CREATE TABLE IF NOT EXISTS `clientes` (
  `id_cli` int unsigned NOT NULL AUTO_INCREMENT,
  `nom_cli` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `genero` varchar(25) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_nac` date NOT NULL,
  `dir_cli` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tel_cli` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_cli`),
  UNIQUE KEY `uq_clientes_correo` (`correo`),
  UNIQUE KEY `uq_clientes_tel_cli` (`tel_cli`),
  CONSTRAINT `ck_clientes_1` CHECK (((`nom_cli` is not null) and (char_length(`nom_cli`) >= 2))),
  CONSTRAINT `ck_clientes_2` CHECK (((`correo` is not null) and (char_length(`correo`) >= 1))),
  CONSTRAINT `ck_clientes_3` CHECK (regexp_like(`correo`,_utf8mb4'^[^[:space:]@]+@[^[:space:]@.]+([.][^[:space:]@.]+)+$')),
  CONSTRAINT `ck_clientes_4` CHECK (((`genero` is not null) and (cast(`genero` as char charset binary) in (_utf8mb4'Mujer',_utf8mb4'Hombre',_utf8mb4'Prefiero no decirlo')))),
  CONSTRAINT `ck_clientes_5` CHECK (((`dir_cli` is not null) and (char_length(`dir_cli`) >= 1))),
  CONSTRAINT `ck_clientes_6` CHECK (((`tel_cli` is not null) and (char_length(`tel_cli`) >= 1))),
  CONSTRAINT `ck_clientes_7` CHECK (regexp_like(`tel_cli`,_utf8mb4'^[0-9]{10}$'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.comentarios
CREATE TABLE IF NOT EXISTS `comentarios` (
  `id_com` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `comentarios` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_public` date NOT NULL,
  PRIMARY KEY (`id_com`),
  CONSTRAINT `ck_comentarios_1` CHECK (((`nombre` is not null) and (char_length(`nombre`) >= 2))),
  CONSTRAINT `ck_comentarios_2` CHECK (((`comentarios` is not null) and (char_length(`comentarios`) >= 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.motos
CREATE TABLE IF NOT EXISTS `motos` (
  `id_moto` int unsigned NOT NULL AUTO_INCREMENT,
  `tipo_moto` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `color` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `matricula` varchar(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `licencia` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tarjeta_circulacion` varchar(17) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_moto`),
  UNIQUE KEY `uq_motos_matricula` (`matricula`),
  UNIQUE KEY `uq_motos_licencia` (`licencia`),
  UNIQUE KEY `uq_motos_tarjeta_circulacion` (`tarjeta_circulacion`),
  CONSTRAINT `ck_motos_1` CHECK (((`tipo_moto` is not null) and (cast(`tipo_moto` as char charset binary) in (_utf8mb4'Motoneta',_utf8mb4'Motocicleta',_utf8mb4'Cuatrimoto')))),
  CONSTRAINT `ck_motos_2` CHECK (((`color` is not null) and (char_length(`color`) >= 1))),
  CONSTRAINT `ck_motos_3` CHECK (((`matricula` is not null) and (char_length(`matricula`) >= 1))),
  CONSTRAINT `ck_motos_4` CHECK ((regexp_like(`matricula`,_utf8mb4'^[A-Z0-9]{6}$') and regexp_like(`matricula`,_utf8mb4'[A-Z]') and regexp_like(`matricula`,_utf8mb4'[0-9]'))),
  CONSTRAINT `ck_motos_5` CHECK (((`licencia` is not null) and (char_length(`licencia`) >= 1))),
  CONSTRAINT `ck_motos_6` CHECK ((regexp_like(`licencia`,_utf8mb4'^[A-Z0-9]{10}$') and regexp_like(`licencia`,_utf8mb4'[A-Z]') and regexp_like(`licencia`,_utf8mb4'[0-9]'))),
  CONSTRAINT `ck_motos_7` CHECK (((`tarjeta_circulacion` is not null) and (char_length(`tarjeta_circulacion`) >= 1))),
  CONSTRAINT `ck_motos_8` CHECK (regexp_like(`tarjeta_circulacion`,_utf8mb4'^[A-HJ-NPR-Z0-9]{17}$'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.repartidores
CREATE TABLE IF NOT EXISTS `repartidores` (
  `id_rep` int unsigned NOT NULL AUTO_INCREMENT,
  `nom_rep` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tel_rep` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `genero` varchar(25) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `precio_serv` decimal(10,2) NOT NULL,
  `disponibilidad` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Disponible',
  PRIMARY KEY (`id_rep`),
  UNIQUE KEY `uq_repartidores_tel_rep` (`tel_rep`),
  UNIQUE KEY `uq_repartidores_correo` (`correo`),
  CONSTRAINT `ck_repartidores_1` CHECK (((`nom_rep` is not null) and (char_length(`nom_rep`) >= 2))),
  CONSTRAINT `ck_repartidores_2` CHECK (((`tel_rep` is not null) and (char_length(`tel_rep`) >= 1))),
  CONSTRAINT `ck_repartidores_3` CHECK (regexp_like(`tel_rep`,_utf8mb4'^[0-9]{10}$')),
  CONSTRAINT `ck_repartidores_4` CHECK (((`correo` is not null) and (char_length(`correo`) >= 1))),
  CONSTRAINT `ck_repartidores_5` CHECK (regexp_like(`correo`,_utf8mb4'^[^[:space:]@]+@[^[:space:]@.]+([.][^[:space:]@.]+)+$')),
  CONSTRAINT `ck_repartidores_6` CHECK (((`genero` is not null) and (cast(`genero` as char charset binary) in (_utf8mb4'Mujer',_utf8mb4'Hombre')))),
  CONSTRAINT `ck_repartidores_7` CHECK (((`precio_serv` is not null) and (`precio_serv` >= 0))),
  CONSTRAINT `ck_repartidores_8` CHECK (((`disponibilidad` is not null) and (cast(`disponibilidad` as char charset binary) in (_utf8mb4'Disponible',_utf8mb4'Ocupado'))))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.solicitudes
CREATE TABLE IF NOT EXISTS `solicitudes` (
  `id_envio` int unsigned NOT NULL AUTO_INCREMENT,
  `id_rep` int unsigned DEFAULT NULL,
  `id_tipo` int unsigned NOT NULL,
  `id_zona` int unsigned NOT NULL,
  `nombre_contacto` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono_contacto` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `origen` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `destino` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `latitud_origen` decimal(10,7) DEFAULT NULL,
  `longitud_origen` decimal(10,7) DEFAULT NULL,
  `metodo_pago` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Efectivo',
  `estado` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendiente',
  `fecha_solicitud` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_envio`),
  KEY `ix_fecha_estado` (`fecha_solicitud`,`estado`),
  KEY `fk_solicitud_rep` (`id_rep`),
  KEY `fk_solicitud_tipo` (`id_tipo`),
  KEY `fk_solicitud_zona` (`id_zona`),
  CONSTRAINT `fk_solicitud_rep` FOREIGN KEY (`id_rep`) REFERENCES `repartidores` (`id_rep`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_solicitud_tipo` FOREIGN KEY (`id_tipo`) REFERENCES `tipos_mandado` (`id_tipo`) ON UPDATE CASCADE,
  CONSTRAINT `fk_solicitud_zona` FOREIGN KEY (`id_zona`) REFERENCES `zonas` (`id_zona`) ON UPDATE CASCADE,
  CONSTRAINT `ck_solicitudes_1` CHECK (((`nombre_contacto` is not null) and (char_length(`nombre_contacto`) >= 2))),
  CONSTRAINT `ck_solicitudes_2` CHECK (((`telefono_contacto` is not null) and (char_length(`telefono_contacto`) >= 1))),
  CONSTRAINT `ck_solicitudes_3` CHECK (regexp_like(`telefono_contacto`,_utf8mb4'^[0-9]{10}$')),
  CONSTRAINT `ck_solicitudes_4` CHECK (((`origen` is not null) and (char_length(`origen`) >= 1))),
  CONSTRAINT `ck_solicitudes_5` CHECK (((`metodo_pago` is not null) and (cast(`metodo_pago` as char charset binary) in (_utf8mb4'Efectivo',_utf8mb4'Transferencia')))),
  CONSTRAINT `ck_solicitudes_6` CHECK (((`estado` is not null) and (cast(`estado` as char charset binary) in (_utf8mb4'Pendiente',_utf8mb4'En proceso',_utf8mb4'Entregado',_utf8mb4'Cancelado'))))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.tipos_mandado
CREATE TABLE IF NOT EXISTS `tipos_mandado` (
  `id_tipo` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_tipo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_tipo`),
  UNIQUE KEY `uq_nombre_tipo` (`nombre_tipo`),
  CONSTRAINT `ck_tipos_mandado_1` CHECK (((`nombre_tipo` is not null) and (char_length(`nombre_tipo`) >= 2)))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.usuarios
CREATE TABLE IF NOT EXISTS `usuarios` (
  `user` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `pass` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `bandera` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`user`),
  CONSTRAINT `ck_usuarios_1` CHECK (((`user` is not null) and (char_length(`user`) >= 1))),
  CONSTRAINT `ck_usuarios_2` CHECK (((`nombre` is not null) and (char_length(`nombre`) >= 1))),
  CONSTRAINT `ck_usuarios_3` CHECK (((`pass` is not null) and (char_length(`pass`) >= 60) and (left(`pass`,4) in (_utf8mb4'$2y$',_utf8mb4'$2a$',_utf8mb4'$2b$',_utf8mb4'$arg')))),
  CONSTRAINT `ck_usuarios_4` CHECK (((`bandera` is not null) and (cast(`bandera` as char charset binary) in (_utf8mb4'0',_utf8mb4'1'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

-- Volcando estructura para tabla meerkats.zonas
CREATE TABLE IF NOT EXISTS `zonas` (
  `id_zona` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_zona` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `precio_base` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_zona`),
  UNIQUE KEY `uq_nombre_zona` (`nombre_zona`),
  CONSTRAINT `ck_zonas_1` CHECK (((`nombre_zona` is not null) and (char_length(`nombre_zona`) >= 2))),
  CONSTRAINT `ck_zonas_2` CHECK (((`precio_base` is not null) and (`precio_base` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La exportación de datos fue deseleccionada.

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;

-- Datos de demostración para una instalación nueva.
USE `meerkats`;
SET NAMES utf8mb4;

INSERT INTO `tipos_mandado` (`id_tipo`, `nombre_tipo`)
VALUES
    (1, 'Compras de alimentos'),
    (2, 'Farmacia'),
    (3, 'Paquetería'),
    (4, 'Otros mandados');

INSERT INTO `zonas` (`id_zona`, `nombre_zona`, `precio_base`)
VALUES
    (1, 'Centro', 25.00),
    (2, 'Zona norte', 35.00),
    (3, 'Zona sur', 35.00);

INSERT INTO `usuarios` (`user`, `pass`, `nombre`, `bandera`)
VALUES (
    'prueba_movil',
    '$2y$10$diIne.LI8zsnKchuytyDIeX7S5DK0uwMBRf.sZbfQQzq4h3yu51W6',
    'Prueba móvil',
    0
);