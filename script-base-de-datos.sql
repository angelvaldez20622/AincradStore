CREATE DATABASE  IF NOT EXISTS `aincrad` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `aincrad`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: aincrad
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `categorias`
--

DROP TABLE IF EXISTS `categorias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categorias` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categorias`
--

LOCK TABLES `categorias` WRITE;
/*!40000 ALTER TABLE `categorias` DISABLE KEYS */;
INSERT INTO `categorias` VALUES (1,'Controles',1),(2,'PC Gaming',1),(3,'Accesorios',1);
/*!40000 ALTER TABLE `categorias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cupones`
--

DROP TABLE IF EXISTS `cupones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cupones` (
  `codigo` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcentaje` decimal(5,2) NOT NULL,
  `solo_primera_compra` tinyint NOT NULL DEFAULT '0',
  `activo` tinyint NOT NULL DEFAULT '1',
  `vence_en` datetime DEFAULT NULL,
  PRIMARY KEY (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cupones`
--

LOCK TABLES `cupones` WRITE;
/*!40000 ALTER TABLE `cupones` DISABLE KEYS */;
INSERT INTO `cupones` VALUES ('PRIMERA10',10.00,1,1,NULL);
/*!40000 ALTER TABLE `cupones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `datos_envio_usuario`
--

DROP TABLE IF EXISTS `datos_envio_usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `datos_envio_usuario` (
  `id_usuario` int NOT NULL,
  `telefono` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ciudad` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado_envio` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cp` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `actualizado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  CONSTRAINT `fk_envio_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `datos_envio_usuario`
--

LOCK TABLES `datos_envio_usuario` WRITE;
/*!40000 ALTER TABLE `datos_envio_usuario` DISABLE KEYS */;
/*!40000 ALTER TABLE `datos_envio_usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ofertas_dia`
--

DROP TABLE IF EXISTS `ofertas_dia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ofertas_dia` (
  `id` int NOT NULL AUTO_INCREMENT,
  `dia_semana` tinyint NOT NULL,
  `id_producto` int NOT NULL,
  `porcentaje` decimal(5,2) NOT NULL,
  `orden` tinyint NOT NULL DEFAULT '0',
  `activo` tinyint NOT NULL DEFAULT '1',
  `imagen_url` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `imagen_public_id` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_oferta_dia_producto` (`dia_semana`,`id_producto`),
  KEY `fk_oferta_dia_producto` (`id_producto`),
  CONSTRAINT `fk_oferta_dia_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ofertas_dia`
--

LOCK TABLES `ofertas_dia` WRITE;
/*!40000 ALTER TABLE `ofertas_dia` DISABLE KEYS */;
INSERT INTO `ofertas_dia` VALUES (1,0,1,10.00,0,1,NULL,NULL),(2,0,2,12.00,1,1,NULL,NULL),(3,0,3,15.00,2,1,NULL,NULL),(4,1,4,10.00,0,1,NULL,NULL),(5,1,5,12.00,1,1,NULL,NULL),(6,1,6,15.00,2,1,NULL,NULL),(7,2,1,15.00,2,1,NULL,NULL),(8,2,7,10.00,0,1,NULL,NULL),(9,2,8,12.00,1,1,NULL,NULL),(10,3,2,10.00,0,1,NULL,NULL),(11,3,3,12.00,1,1,NULL,NULL),(12,3,4,15.00,2,1,NULL,NULL),(13,4,5,10.00,0,1,NULL,NULL),(14,4,6,12.00,1,1,NULL,NULL),(15,4,7,15.00,2,1,NULL,NULL),(16,5,1,12.00,1,1,NULL,NULL),(17,5,2,15.00,2,1,NULL,NULL),(18,5,8,10.00,0,1,NULL,NULL),(19,6,3,10.00,0,1,NULL,NULL),(20,6,4,12.00,1,1,NULL,NULL),(21,6,5,15.00,2,1,NULL,NULL);
/*!40000 ALTER TABLE `ofertas_dia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedido_items`
--

DROP TABLE IF EXISTS `pedido_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedido_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_pedido` int NOT NULL,
  `id_producto` int NOT NULL,
  `nombre` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `cantidad` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `id_pedido` (`id_pedido`),
  CONSTRAINT `pedido_items_ibfk_1` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedido_items`
--

LOCK TABLES `pedido_items` WRITE;
/*!40000 ALTER TABLE `pedido_items` DISABLE KEYS */;
INSERT INTO `pedido_items` VALUES (1,1,6,'Mouse Gamer RGB',449.00,1),(2,1,7,'Mouse Pad XL',349.00,2);
/*!40000 ALTER TABLE `pedido_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos`
--

DROP TABLE IF EXISTS `pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedidos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `numero` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_usuario` int DEFAULT NULL,
  `correo` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ciudad` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado_envio` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cp` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `metodo_envio` enum('estandar','express','recoger') COLLATE utf8mb4_unicode_ci NOT NULL,
  `costo_envio` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `descuento` decimal(10,2) NOT NULL DEFAULT '0.00',
  `cupon_codigo` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total` decimal(10,2) NOT NULL,
  `metodo_pago` enum('tarjeta','mercadopago','paypal','transferencia') COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('Pendiente de pago','Pagado','En preparación','Enviado','Entregado','Cancelado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendiente de pago',
  `referencia_pago` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `creado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `numero` (`numero`),
  KEY `ix_pedidos_correo` (`correo`),
  KEY `ix_pedidos_usuario` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos`
--

LOCK TABLES `pedidos` WRITE;
/*!40000 ALTER TABLE `pedidos` DISABLE KEYS */;
INSERT INTO `pedidos` VALUES (1,'AIN-000001',1,'angelvaldez20622@gmail.com','Angel','pene','pene','pene','Sinaloa pene','pene','estandar',0.00,1147.00,0.00,NULL,1147.00,'tarjeta','Pagado','SIM-3FF3E45200','2026-11-20 10:21:12');
/*!40000 ALTER TABLE `pedidos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plataformas`
--

DROP TABLE IF EXISTS `plataformas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plataformas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plataformas`
--

LOCK TABLES `plataformas` WRITE;
/*!40000 ALTER TABLE `plataformas` DISABLE KEYS */;
INSERT INTO `plataformas` VALUES (3,'Nintendo Switch'),(4,'PC'),(2,'PlayStation'),(1,'Xbox');
/*!40000 ALTER TABLE `plataformas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `producto_imagenes`
--

DROP TABLE IF EXISTS `producto_imagenes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `producto_imagenes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_producto` int NOT NULL,
  `url` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `public_id` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `orden` int NOT NULL DEFAULT '0',
  `fecha_alta` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_img_producto` (`id_producto`,`orden`),
  CONSTRAINT `fk_img_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `producto_imagenes`
--

LOCK TABLES `producto_imagenes` WRITE;
/*!40000 ALTER TABLE `producto_imagenes` DISABLE KEYS */;
INSERT INTO `producto_imagenes` VALUES (1,9,'https://res.cloudinary.com/e3cp7gdd/image/upload/v1795100269/aincrad/productos/y1b6rr40anb5ilwbej3w.jpg','aincrad/productos/y1b6rr40anb5ilwbej3w',0,'2026-11-19 07:57:50'),(2,10,'https://res.cloudinary.com/e3cp7gdd/image/upload/v1795195643/aincrad/productos/jcqf9ug4vzpd1oihh3jd.jpg','aincrad/productos/jcqf9ug4vzpd1oihh3jd',0,'2026-11-20 10:27:25'),(3,10,'https://res.cloudinary.com/e3cp7gdd/image/upload/v1795195644/aincrad/productos/eya6x5sfudxksfd4ci4r.jpg','aincrad/productos/eya6x5sfudxksfd4ci4r',1,'2026-11-20 10:27:26');
/*!40000 ALTER TABLE `producto_imagenes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `producto_plataformas`
--

DROP TABLE IF EXISTS `producto_plataformas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `producto_plataformas` (
  `id_producto` int NOT NULL,
  `id_plataforma` int NOT NULL,
  PRIMARY KEY (`id_producto`,`id_plataforma`),
  KEY `fk_pp_plataforma` (`id_plataforma`),
  CONSTRAINT `fk_pp_plataforma` FOREIGN KEY (`id_plataforma`) REFERENCES `plataformas` (`id`),
  CONSTRAINT `fk_pp_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `producto_plataformas`
--

LOCK TABLES `producto_plataformas` WRITE;
/*!40000 ALTER TABLE `producto_plataformas` DISABLE KEYS */;
INSERT INTO `producto_plataformas` VALUES (1,1),(2,1),(8,1),(3,2),(4,2),(8,2),(10,2),(8,3),(1,4),(2,4),(4,4),(5,4),(6,4),(7,4),(8,4),(9,4);
/*!40000 ALTER TABLE `producto_plataformas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productos`
--

DROP TABLE IF EXISTS `productos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `productos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `caracteristicas` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `id_categoria` int NOT NULL,
  `id_vendedor` int DEFAULT NULL,
  `condicion` enum('Nuevo','Original','Reconstruido') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Nuevo',
  `conectividad` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `precio` decimal(10,2) NOT NULL,
  `precio_oferta` decimal(10,2) DEFAULT NULL,
  `oferta_hasta` datetime DEFAULT NULL,
  `stock` int NOT NULL DEFAULT '0',
  `ventas` int NOT NULL DEFAULT '0',
  `imagen_url` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_alta` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `calificacion_promedio` decimal(3,2) NOT NULL DEFAULT '0.00',
  `total_resenas` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ix_producto_categoria` (`id_categoria`),
  KEY `ix_producto_activo` (`activo`),
  KEY `fk_producto_vendedor` (`id_vendedor`),
  CONSTRAINT `fk_producto_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id`),
  CONSTRAINT `fk_producto_vendedor` FOREIGN KEY (`id_vendedor`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `ck_producto_precio` CHECK ((`precio` >= 0)),
  CONSTRAINT `ck_producto_stock` CHECK ((`stock` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos`
--

LOCK TABLES `productos` WRITE;
/*!40000 ALTER TABLE `productos` DISABLE KEYS */;
INSERT INTO `productos` VALUES (1,'Control Xbox Series X|S','Permite jugar videojuegos en Xbox Series X|S y PC.','Inalámbrico, Bluetooth, vibración, entrada 3.5 mm, diseño ergonómico.',1,NULL,'Original','Inalámbrico, Bluetooth',1399.00,899.00,'2026-11-19 13:23:48',12,40,NULL,1,'2026-11-15 19:53:09',0.00,0),(2,'Control Xbox One','Permite jugar videojuegos en Xbox One y PC.','Inalámbrico, vibración, Bluetooth, revisado y reacondicionado.',1,NULL,'Reconstruido','Inalámbrico, Bluetooth',699.00,NULL,NULL,8,25,NULL,1,'2026-11-15 19:53:09',0.00,0),(3,'DualSense PS5','Controla videojuegos en PlayStation 5.','Vibración háptica, gatillos adaptativos, micrófono integrado, Bluetooth.',1,NULL,'Original','Inalámbrico, Bluetooth',1499.00,NULL,NULL,10,55,NULL,1,'2026-11-15 19:53:09',0.00,0),(4,'DualShock 4 PS4','Permite jugar videojuegos en PlayStation 4 y PC.','Panel táctil, vibración, sensor de movimiento, Bluetooth.',1,NULL,'Reconstruido','Inalámbrico, Bluetooth',649.00,NULL,NULL,6,30,NULL,1,'2026-11-15 19:53:09',0.00,0),(5,'Teclado Gamer Mecánico','Teclado mecánico con iluminación RGB para PC.','Switches mecánicos, retroiluminación RGB, anti-ghosting.',2,NULL,'Nuevo','Alámbrico',699.00,599.00,NULL,15,18,NULL,1,'2026-11-15 19:53:09',0.00,0),(6,'Mouse Gamer RGB','Mouse ergonómico para juegos en PC.','Sensor óptico de alta precisión, DPI ajustable, iluminación RGB.',2,NULL,'Nuevo','Alámbrico',449.00,NULL,NULL,19,23,NULL,1,'2026-11-15 19:53:09',0.00,0),(7,'Mouse Pad XL','Superficie amplia para mouse y teclado.','Base antiderrapante, superficie de tela, bordes cosidos.',3,NULL,'Nuevo',NULL,349.00,NULL,NULL,23,14,NULL,1,'2026-11-15 19:53:09',0.00,0),(8,'Audífonos Gamer Logitech','Audífonos con micrófono para consola y PC.','Micrófono con cancelación de ruido, almohadillas acolchadas, control de volumen.',3,NULL,'Nuevo','Alámbrico',899.00,NULL,NULL,9,15,NULL,1,'2026-11-15 19:53:09',0.00,0),(9,'Mamadas','las mejores mamadas del condado de oregon','Rikas, sabrosas, deliciosas, glamorosas, rikas',2,1,'Nuevo','siemporciento sexual',500.00,NULL,NULL,2,0,NULL,0,'2026-11-19 07:57:49',0.00,0),(10,'eahsmfhvsb','asdasdesdgefw3qwdesfbgdewsdefbgewqwdfg','asdasdanksvvsahdgdgxfcasjgjcjgjsdgdhgdzgsfcfdgc',1,1,'Nuevo',NULL,12.00,NULL,NULL,1,0,NULL,0,'2026-11-20 10:27:24',0.00,0);
/*!40000 ALTER TABLE `productos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resenas`
--

DROP TABLE IF EXISTS `resenas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resenas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_producto` int NOT NULL,
  `id_usuario` int NOT NULL,
  `calificacion` tinyint NOT NULL,
  `comentario` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `creado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_resena` (`id_producto`,`id_usuario`),
  KEY `fk_resena_usuario` (`id_usuario`),
  CONSTRAINT `fk_resena_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_resena_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resenas`
--

LOCK TABLES `resenas` WRITE;
/*!40000 ALTER TABLE `resenas` DISABLE KEYS */;
/*!40000 ALTER TABLE `resenas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitudes_socio`
--

DROP TABLE IF EXISTS `solicitudes_socio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `solicitudes_socio` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `motivo` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('pendiente','aprobada','rechazada') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `fecha_solicitud` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_resolucion` datetime DEFAULT NULL,
  `id_admin` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_sol_admin` (`id_admin`),
  KEY `ix_sol_estado` (`estado`),
  KEY `ix_sol_usuario` (`id_usuario`),
  CONSTRAINT `fk_sol_admin` FOREIGN KEY (`id_admin`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `fk_sol_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudes_socio`
--

LOCK TABLES `solicitudes_socio` WRITE;
/*!40000 ALTER TABLE `solicitudes_socio` DISABLE KEYS */;
INSERT INTO `solicitudes_socio` VALUES (1,2,'penes a domicilio','rechazada','2026-11-18 18:44:43','2026-11-18 18:47:06',1),(2,2,'femboys rikos y sabrosos','aprobada','2026-11-19 08:00:41','2026-11-19 08:01:05',1),(3,3,'LAptops, y cargadores de laptops','aprobada','2026-11-24 10:07:59','2026-11-24 10:08:30',1);
/*!40000 ALTER TABLE `solicitudes_socio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('cliente','socio','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cliente',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_alta` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (1,'Angel','angelvaldez20622@gmail.com','$2a$11$h5Iq.B0EthNEBRfuFRAnW.FeowpphviqcMi3B2B0sNpEm.jFZ/x/i','admin',1,'2026-11-17 08:35:59'),(2,'Dilan','dilanmiguelon@gmail.com','$2a$11$4SyLHOsILMUOjfrcbKjeuegCw6vhJJbm2UCL2OCQg8cxWlnLpVZoW','socio',1,'2026-11-18 18:44:27'),(3,'dilan','dilan@gmail.com','$2a$11$sjkg7BDbTt8.l04sm83O7.UjjqjioJZvrpzihXIa9HyJwKiKYvv0y','socio',1,'2026-11-24 10:07:39');
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'aincrad'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_oferta_actual` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_oferta_actual`(p_id INT, p_precio DECIMAL(10,2), p_oferta DECIMAL(10,2), p_hasta DATETIME) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
  DECLARE v_man DECIMAL(10,2);
  DECLARE v_dia DECIMAL(10,2);
  SET v_man = fn_oferta_vigente(p_oferta, p_hasta);
  SET v_dia = fn_oferta_dia(p_id, p_precio);
  IF v_man IS NULL THEN RETURN v_dia; END IF;
  IF v_dia IS NULL THEN RETURN v_man; END IF;
  RETURN LEAST(v_man, v_dia);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_oferta_dia` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_oferta_dia`(p_id INT, p_precio DECIMAL(10,2)) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
  DECLARE v_pct DECIMAL(5,2);
  SELECT MAX(porcentaje) INTO v_pct
    FROM ofertas_dia
   WHERE id_producto = p_id AND activo = 1 AND dia_semana = WEEKDAY(NOW());
  IF v_pct IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN ROUND(p_precio * (1 - v_pct / 100), 2);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_oferta_fin` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_oferta_fin`(p_id INT, p_precio DECIMAL(10,2), p_oferta DECIMAL(10,2), p_hasta DATETIME) RETURNS datetime
    READS SQL DATA
BEGIN
  DECLARE v_man DECIMAL(10,2);
  DECLARE v_dia DECIMAL(10,2);
  SET v_man = fn_oferta_vigente(p_oferta, p_hasta);
  SET v_dia = fn_oferta_dia(p_id, p_precio);
  IF v_dia IS NOT NULL AND (v_man IS NULL OR v_dia <= v_man) THEN
    RETURN TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY));
  END IF;
  IF v_man IS NOT NULL THEN
    RETURN p_hasta;
  END IF;
  RETURN NULL;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_oferta_vigente` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_oferta_vigente`(p_oferta DECIMAL(10,2), p_hasta DATETIME) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
  IF p_oferta IS NOT NULL AND (p_hasta IS NULL OR p_hasta > NOW()) THEN
    RETURN p_oferta;
  END IF;
  RETURN NULL;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_categorias_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_categorias_listar`()
BEGIN
  SELECT id, nombre FROM categorias WHERE activo = 1 ORDER BY id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_datos_envio_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_datos_envio_obtener`(IN p_id_usuario INT)
BEGIN
  SELECT telefono, direccion, ciudad, estado_envio, cp
    FROM datos_envio_usuario
   WHERE id_usuario = p_id_usuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_ofertas_dia_admin_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ofertas_dia_admin_listar`()
BEGIN
  SELECT
    o.id, o.dia_semana, o.id_producto, p.nombre AS producto,
    p.precio, p.stock, o.porcentaje, o.orden,
    CAST(o.activo AS UNSIGNED) AS activo,
    o.imagen_url,
    ROUND(p.precio * (1 - o.porcentaje / 100), 2) AS precio_con_oferta,
    COALESCE((SELECT i.url FROM producto_imagenes i
               WHERE i.id_producto = p.id ORDER BY i.orden, i.id LIMIT 1), p.imagen_url) AS producto_imagen
  FROM ofertas_dia o
  JOIN productos p ON p.id = o.id_producto
  WHERE p.activo = 1
  ORDER BY o.dia_semana, o.orden, o.id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_ofertas_dia_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ofertas_dia_listar`()
BEGIN
  SELECT
    p.id, p.nombre, p.descripcion, p.caracteristicas,
    p.id_categoria, c.nombre AS categoria, p.id_vendedor,
    p.condicion, p.conectividad,
    p.precio,
    fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS precio_oferta,
    fn_oferta_fin(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS oferta_hasta,
    p.stock,
    COALESCE((SELECT i.url FROM producto_imagenes i
               WHERE i.id_producto = p.id ORDER BY i.orden, i.id LIMIT 1), p.imagen_url) AS imagen_url,
    (SELECT GROUP_CONCAT(pl.nombre ORDER BY pl.nombre SEPARATOR ', ')
       FROM producto_plataformas pp
       JOIN plataformas pl ON pl.id = pp.id_plataforma
      WHERE pp.id_producto = p.id) AS plataformas,
    o.imagen_url AS imagen_oferta
  FROM ofertas_dia o
  JOIN productos p ON p.id = o.id_producto
  JOIN categorias c ON c.id = p.id_categoria
  WHERE o.activo = 1
    AND o.dia_semana = WEEKDAY(NOW())
    AND p.activo = 1
    AND p.stock > 0
  ORDER BY o.orden, o.id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_dia_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_dia_eliminar`(IN p_id INT)
BEGIN
  DECLARE v_anterior VARCHAR(200);

  IF NOT EXISTS (SELECT 1 FROM ofertas_dia WHERE id = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta no existe';
  END IF;

  SELECT imagen_public_id INTO v_anterior FROM ofertas_dia WHERE id = p_id;
  DELETE FROM ofertas_dia WHERE id = p_id;
  SELECT v_anterior AS public_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_dia_guardar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_dia_guardar`(
  IN p_id          INT,
  IN p_dia         TINYINT,
  IN p_id_producto INT,
  IN p_porcentaje  DECIMAL(5,2),
  IN p_orden       TINYINT,
  IN p_activo      TINYINT
)
BEGIN
  DECLARE v_id INT;

  IF p_dia IS NULL OR p_dia < 0 OR p_dia > 6 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Día no válido';
  END IF;
  IF p_porcentaje IS NULL OR p_porcentaje < 1 OR p_porcentaje > 70 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El descuento debe estar entre 1 % y 70 %';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id_producto AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
  END IF;
  IF p_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM ofertas_dia WHERE id = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta no existe';
  END IF;
  IF EXISTS (SELECT 1 FROM ofertas_dia
              WHERE dia_semana = p_dia AND id_producto = p_id_producto
                AND (p_id IS NULL OR id <> p_id)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ese producto ya tiene una oferta ese día';
  END IF;
  IF (SELECT COUNT(*) FROM ofertas_dia
       WHERE dia_semana = p_dia AND (p_id IS NULL OR id <> p_id)) >= 6 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Máximo 6 ofertas por día';
  END IF;

  IF p_id IS NULL THEN
    INSERT INTO ofertas_dia (dia_semana, id_producto, porcentaje, orden, activo)
    VALUES (p_dia, p_id_producto, p_porcentaje, IFNULL(p_orden, 0), IFNULL(p_activo, 1));
    SET v_id = LAST_INSERT_ID();
  ELSE
    UPDATE ofertas_dia
       SET dia_semana = p_dia, id_producto = p_id_producto, porcentaje = p_porcentaje,
           orden = IFNULL(p_orden, 0), activo = IFNULL(p_activo, 1)
     WHERE id = p_id;
    SET v_id = p_id;
  END IF;

  SELECT v_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_dia_imagen_guardar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_dia_imagen_guardar`(
  IN p_id        INT,
  IN p_url       VARCHAR(500),
  IN p_public_id VARCHAR(200)
)
BEGIN
  DECLARE v_anterior VARCHAR(200);

  IF NOT EXISTS (SELECT 1 FROM ofertas_dia WHERE id = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta no existe';
  END IF;

  SELECT imagen_public_id INTO v_anterior FROM ofertas_dia WHERE id = p_id;
  UPDATE ofertas_dia SET imagen_url = p_url, imagen_public_id = p_public_id WHERE id = p_id;
  SELECT v_anterior AS public_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_dia_imagen_quitar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_dia_imagen_quitar`(IN p_id INT)
BEGIN
  DECLARE v_anterior VARCHAR(200);

  IF NOT EXISTS (SELECT 1 FROM ofertas_dia WHERE id = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta no existe';
  END IF;

  SELECT imagen_public_id INTO v_anterior FROM ofertas_dia WHERE id = p_id;
  UPDATE ofertas_dia SET imagen_url = NULL, imagen_public_id = NULL WHERE id = p_id;
  SELECT v_anterior AS public_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedidos_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedidos_usuario`(IN p_id_usuario INT)
BEGIN
  SELECT p.*,
         (SELECT COALESCE(SUM(i.cantidad), 0) FROM pedido_items i WHERE i.id_pedido = p.id) AS articulos
    FROM pedidos p
   WHERE p.id_usuario = p_id_usuario
   ORDER BY p.creado DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_calcular` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedido_calcular`(
  IN  p_items        JSON,
  IN  p_metodo_envio VARCHAR(10),
  IN  p_cupon        VARCHAR(30),
  IN  p_correo       VARCHAR(150),
  IN  p_id_usuario   INT,
  OUT o_subtotal     DECIMAL(10,2),
  OUT o_descuento    DECIMAL(10,2),
  OUT o_envio        DECIMAL(10,2),
  OUT o_total        DECIMAL(10,2),
  OUT o_cupon        VARCHAR(30),
  OUT o_mensaje      VARCHAR(120)
)
BEGIN
  DECLARE c_gratis_desde DECIMAL(10,2) DEFAULT 1000;
  DECLARE v_lineas INT;
  DECLARE v_encontradas INT;
  DECLARE v_sin_stock INT;
  DECLARE v_base DECIMAL(10,2);
  DECLARE v_pct DECIMAL(5,2);
  DECLARE v_solo TINYINT;
  DECLARE v_codigo VARCHAR(30);

  SET o_descuento = 0;
  SET o_cupon = NULL;
  SET o_mensaje = NULL;

  IF p_items IS NULL OR JSON_LENGTH(p_items) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El carrito está vacío';
  END IF;

  SET v_lineas = JSON_LENGTH(p_items);

  -- Precio vigente = oferta manual u oferta del día (la más barata) o el precio normal.
  -- La base del cupón es solo el precio NORMAL de lo que NO está en oferta.
  SELECT COUNT(*),
         COALESCE(SUM(p.stock < j.cantidad), 0),
         COALESCE(SUM(COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio) * j.cantidad), 0),
         COALESCE(SUM(IF(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta) IS NULL, p.precio * j.cantidad, 0)), 0)
    INTO v_encontradas, v_sin_stock, o_subtotal, v_base
    FROM JSON_TABLE(p_items, '$[*]' COLUMNS (id INT PATH '$.id', cantidad INT PATH '$.cantidad')) j
    JOIN productos p ON p.id = j.id AND p.activo = 1;

  IF v_encontradas <> v_lineas THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Algún producto del carrito ya no está disponible';
  END IF;
  IF v_sin_stock > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Algún producto no tiene existencias suficientes';
  END IF;

  SET v_codigo = UPPER(TRIM(IFNULL(p_cupon, '')));
  IF v_codigo <> '' THEN
    SELECT MAX(porcentaje), MAX(solo_primera_compra) INTO v_pct, v_solo
      FROM cupones
     WHERE codigo = v_codigo AND activo = 1 AND (vence_en IS NULL OR vence_en > NOW());

    IF v_pct IS NULL THEN
      SET o_mensaje = 'Cupón no válido o vencido';
    ELSEIF v_solo = 1 AND EXISTS (
        SELECT 1 FROM pedidos
         WHERE estado <> 'Cancelado'
           AND (correo = p_correo OR (p_id_usuario IS NOT NULL AND id_usuario = p_id_usuario))) THEN
      SET o_mensaje = 'Este cupón es solo para tu primera compra';
    ELSEIF v_base <= 0 THEN
      SET o_mensaje = 'El cupón no aplica a productos en oferta';
    ELSE
      SET o_descuento = ROUND(v_base * v_pct / 100, 2);
      SET o_cupon = v_codigo;
    END IF;
  END IF;

  SET o_envio = CASE p_metodo_envio
    WHEN 'recoger' THEN 0
    WHEN 'express' THEN 179
    ELSE IF(o_subtotal - o_descuento >= c_gratis_desde, 0, 99)
  END;

  SET o_total = o_subtotal - o_descuento + o_envio;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_cotizar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedido_cotizar`(
  IN p_items        JSON,
  IN p_metodo_envio VARCHAR(10),
  IN p_cupon        VARCHAR(30),
  IN p_correo       VARCHAR(150),
  IN p_id_usuario   INT
)
BEGIN
  DECLARE v_sub DECIMAL(10,2);
  DECLARE v_desc DECIMAL(10,2);
  DECLARE v_env DECIMAL(10,2);
  DECLARE v_tot DECIMAL(10,2);
  DECLARE v_cup VARCHAR(30);
  DECLARE v_msg VARCHAR(120);

  CALL sp_pedido_calcular(p_items, p_metodo_envio, p_cupon, p_correo, p_id_usuario,
                          v_sub, v_desc, v_env, v_tot, v_cup, v_msg);

  SELECT v_sub AS subtotal, v_desc AS descuento, v_env AS costo_envio, v_tot AS total,
         v_cup AS cupon, v_msg AS mensaje, 1000 AS envio_gratis_desde;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_crear` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedido_crear`(
  IN p_id_usuario INT, IN p_correo VARCHAR(150), IN p_nombre VARCHAR(120),
  IN p_telefono VARCHAR(30), IN p_direccion VARCHAR(200), IN p_ciudad VARCHAR(80),
  IN p_estado_envio VARCHAR(80), IN p_cp VARCHAR(10),
  IN p_metodo_envio VARCHAR(10), IN p_metodo_pago VARCHAR(20),
  IN p_cupon VARCHAR(30), IN p_items JSON)
BEGIN
  DECLARE v_sub DECIMAL(10,2);
  DECLARE v_desc DECIMAL(10,2);
  DECLARE v_env DECIMAL(10,2);
  DECLARE v_tot DECIMAL(10,2);
  DECLARE v_cup VARCHAR(30);
  DECLARE v_msg VARCHAR(120);
  DECLARE v_id INT;
  DECLARE v_numero VARCHAR(20);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  CALL sp_pedido_calcular(p_items, p_metodo_envio, p_cupon, p_correo, p_id_usuario,
                          v_sub, v_desc, v_env, v_tot, v_cup, v_msg);

  IF TRIM(IFNULL(p_cupon, '')) <> '' AND v_cup IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  START TRANSACTION;

  INSERT INTO pedidos (numero, id_usuario, correo, nombre, telefono, direccion, ciudad,
    estado_envio, cp, metodo_envio, costo_envio, subtotal, descuento, cupon_codigo, total, metodo_pago)
  VALUES (LEFT(UUID(), 20), p_id_usuario, p_correo, p_nombre, p_telefono, p_direccion, p_ciudad,
    p_estado_envio, p_cp, p_metodo_envio, v_env, v_sub, v_desc, v_cup, v_tot, p_metodo_pago);

  SET v_id = LAST_INSERT_ID();
  SET v_numero = CONCAT('AIN-', LPAD(v_id, 6, '0'));
  UPDATE pedidos SET numero = v_numero WHERE id = v_id;

  -- Cada línea guarda el precio vigente con el que se vendió
  INSERT INTO pedido_items (id_pedido, id_producto, nombre, precio, cantidad)
  SELECT v_id, p.id, p.nombre,
         COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio), j.cantidad
    FROM JSON_TABLE(p_items, '$[*]' COLUMNS (id INT PATH '$.id', cantidad INT PATH '$.cantidad')) j
    JOIN productos p ON p.id = j.id;

  -- Con sesión iniciada, se guardan teléfono y dirección para la próxima compra
  IF p_id_usuario IS NOT NULL THEN
    INSERT INTO datos_envio_usuario (id_usuario, telefono, direccion, ciudad, estado_envio, cp)
    VALUES (p_id_usuario, p_telefono, p_direccion, p_ciudad, p_estado_envio, p_cp)
    ON DUPLICATE KEY UPDATE
      telefono = VALUES(telefono),
      direccion = VALUES(direccion),
      ciudad = VALUES(ciudad),
      estado_envio = VALUES(estado_envio),
      cp = VALUES(cp);
  END IF;

  COMMIT;

  SELECT v_numero AS numero;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedido_obtener`(IN p_numero VARCHAR(20))
BEGIN
  SELECT * FROM pedidos WHERE numero = p_numero;
  SELECT i.* FROM pedido_items i JOIN pedidos p ON p.id = i.id_pedido WHERE p.numero = p_numero;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pedido_pagar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pedido_pagar`(IN p_numero VARCHAR(20), IN p_referencia VARCHAR(80))
BEGIN
  DECLARE v_estado VARCHAR(30);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT estado INTO v_estado FROM pedidos WHERE numero = p_numero;
  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido no encontrado';
  END IF;
  IF v_estado <> 'Pendiente de pago' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido ya no está pendiente de pago';
  END IF;

  START TRANSACTION;

  UPDATE pedidos SET estado = 'Pagado', referencia_pago = p_referencia WHERE numero = p_numero;

  UPDATE productos p
    JOIN pedido_items i ON i.id_producto = p.id
    JOIN pedidos o ON o.id = i.id_pedido
     SET p.stock = GREATEST(p.stock - i.cantidad, 0),
         p.ventas = p.ventas + i.cantidad
   WHERE o.numero = p_numero;

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_plataformas_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_plataformas_listar`()
BEGIN
  SELECT id, nombre FROM plataformas ORDER BY id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_productos_gestion_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_productos_gestion_listar`(
  IN p_id_usuario INT,
  IN p_es_admin   TINYINT
)
BEGIN
  SELECT
    p.id, p.nombre, p.descripcion, p.caracteristicas,
    p.id_categoria, c.nombre AS categoria, p.id_vendedor,
    p.condicion, p.conectividad,
    p.precio, p.precio_oferta, p.oferta_hasta, p.stock,
    COALESCE((SELECT i.url FROM producto_imagenes i
               WHERE i.id_producto = p.id ORDER BY i.orden, i.id LIMIT 1), p.imagen_url) AS imagen_url,
    (SELECT GROUP_CONCAT(pl.nombre ORDER BY pl.nombre SEPARATOR ', ')
       FROM producto_plataformas pp
       JOIN plataformas pl ON pl.id = pp.id_plataforma
      WHERE pp.id_producto = p.id) AS plataformas
  FROM productos p
  JOIN categorias c ON c.id = p.id_categoria
  WHERE p.activo = 1
    AND (p_es_admin = 1 OR p.id_vendedor = p_id_usuario)
  ORDER BY p.id DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_productos_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_productos_listar`(
  IN p_buscar        VARCHAR(100),
  IN p_id_categoria  INT,
  IN p_id_plataforma INT,
  IN p_condicion     VARCHAR(20),
  IN p_precio_min    DECIMAL(10,2),
  IN p_precio_max    DECIMAL(10,2),
  IN p_solo_oferta   TINYINT,
  IN p_orden         VARCHAR(20)
)
BEGIN
  SELECT
    p.id, p.nombre, p.descripcion, p.caracteristicas,
    p.id_categoria, c.nombre AS categoria, p.id_vendedor,
    p.condicion, p.conectividad,
    p.precio,
    fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS precio_oferta,
    fn_oferta_fin(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS oferta_hasta,
    p.stock,
    p.ventas, p.calificacion_promedio, p.total_resenas,
    COALESCE((SELECT i.url FROM producto_imagenes i
               WHERE i.id_producto = p.id ORDER BY i.orden, i.id LIMIT 1), p.imagen_url) AS imagen_url,
    (SELECT GROUP_CONCAT(pl.nombre ORDER BY pl.nombre SEPARATOR ', ')
       FROM producto_plataformas pp
       JOIN plataformas pl ON pl.id = pp.id_plataforma
      WHERE pp.id_producto = p.id) AS plataformas
  FROM productos p
  JOIN categorias c ON c.id = p.id_categoria
  WHERE p.activo = 1
    AND (p_buscar IS NULL OR p_buscar = ''
         OR p.nombre LIKE CONCAT('%', p_buscar, '%')
         OR p.descripcion LIKE CONCAT('%', p_buscar, '%'))
    AND (p_id_categoria IS NULL OR p.id_categoria = p_id_categoria)
    AND (p_id_plataforma IS NULL OR EXISTS (
          SELECT 1 FROM producto_plataformas pp
           WHERE pp.id_producto = p.id AND pp.id_plataforma = p_id_plataforma))
    AND (p_condicion IS NULL OR p_condicion = '' OR p.condicion = p_condicion)
    AND (p_precio_min IS NULL
         OR COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio) >= p_precio_min)
    AND (p_precio_max IS NULL
         OR COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio) <= p_precio_max)
    AND (IFNULL(p_solo_oferta, 0) = 0
         OR fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta) IS NOT NULL)
  ORDER BY
    CASE WHEN p_orden = 'precio_asc'  THEN COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio) END ASC,
    CASE WHEN p_orden = 'precio_desc' THEN COALESCE(fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta), p.precio) END DESC,
    CASE WHEN p_orden = 'vendidos'    THEN p.ventas END DESC,
    CASE WHEN p_orden = 'novedades'   THEN p.fecha_alta END DESC,
    p.id ASC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_actualizar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_actualizar`(
  IN p_id              INT,
  IN p_nombre          VARCHAR(150),
  IN p_descripcion     VARCHAR(500),
  IN p_caracteristicas VARCHAR(500),
  IN p_id_categoria    INT,
  IN p_condicion       VARCHAR(20),
  IN p_conectividad    VARCHAR(60),
  IN p_precio          DECIMAL(10,2),
  IN p_precio_oferta   DECIMAL(10,2),
  IN p_oferta_hasta    DATETIME,
  IN p_stock           INT,
  IN p_plataformas     VARCHAR(100),
  IN p_id_usuario      INT,
  IN p_es_admin        TINYINT
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
  END IF;

  IF p_es_admin = 0 AND NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id AND id_vendedor = p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tienes permiso sobre este artículo';
  END IF;

  IF p_precio_oferta IS NULL THEN SET p_oferta_hasta = NULL; END IF;

  IF p_precio_oferta IS NOT NULL AND p_precio_oferta >= p_precio THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio de oferta debe ser menor al precio normal';
  END IF;
  IF p_oferta_hasta IS NOT NULL AND p_oferta_hasta <= NOW() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta debe terminar en una fecha futura';
  END IF;

  START TRANSACTION;

  UPDATE productos
     SET nombre = p_nombre,
         descripcion = p_descripcion,
         caracteristicas = p_caracteristicas,
         id_categoria = p_id_categoria,
         condicion = p_condicion,
         conectividad = p_conectividad,
         precio = p_precio,
         precio_oferta = p_precio_oferta,
         oferta_hasta = p_oferta_hasta,
         stock = p_stock
   WHERE id = p_id;

  DELETE FROM producto_plataformas WHERE id_producto = p_id;

  INSERT INTO producto_plataformas (id_producto, id_plataforma)
  SELECT p_id, pl.id FROM plataformas pl
   WHERE FIND_IN_SET(pl.id, IFNULL(p_plataformas, '')) > 0;

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_crear` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_crear`(
  IN p_nombre          VARCHAR(150),
  IN p_descripcion     VARCHAR(500),
  IN p_caracteristicas VARCHAR(500),
  IN p_id_categoria    INT,
  IN p_condicion       VARCHAR(20),
  IN p_conectividad    VARCHAR(60),
  IN p_precio          DECIMAL(10,2),
  IN p_precio_oferta   DECIMAL(10,2),
  IN p_oferta_hasta    DATETIME,
  IN p_stock           INT,
  IN p_plataformas     VARCHAR(100),
  IN p_id_vendedor     INT
)
BEGIN
  DECLARE v_id INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_precio_oferta IS NULL THEN SET p_oferta_hasta = NULL; END IF;

  IF p_precio_oferta IS NOT NULL AND p_precio_oferta >= p_precio THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio de oferta debe ser menor al precio normal';
  END IF;
  IF p_oferta_hasta IS NOT NULL AND p_oferta_hasta <= NOW() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La oferta debe terminar en una fecha futura';
  END IF;

  START TRANSACTION;

  INSERT INTO productos
    (nombre, descripcion, caracteristicas, id_categoria, id_vendedor, condicion, conectividad,
     precio, precio_oferta, oferta_hasta, stock)
  VALUES
    (p_nombre, p_descripcion, p_caracteristicas, p_id_categoria, p_id_vendedor, p_condicion, p_conectividad,
     p_precio, p_precio_oferta, p_oferta_hasta, p_stock);

  SET v_id = LAST_INSERT_ID();

  INSERT INTO producto_plataformas (id_producto, id_plataforma)
  SELECT v_id, pl.id FROM plataformas pl
   WHERE FIND_IN_SET(pl.id, IFNULL(p_plataformas, '')) > 0;

  COMMIT;

  SELECT v_id AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_eliminar`(
  IN p_id         INT,
  IN p_id_usuario INT,
  IN p_es_admin   TINYINT
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
  END IF;

  IF p_es_admin = 0 AND NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id AND id_vendedor = p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tienes permiso sobre este artículo';
  END IF;

  UPDATE productos SET activo = 0 WHERE id = p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_imagen_agregar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_imagen_agregar`(
  IN p_id_producto INT,
  IN p_url         VARCHAR(500),
  IN p_public_id   VARCHAR(200),
  IN p_id_usuario  INT,
  IN p_es_admin    TINYINT
)
BEGIN
  DECLARE v_total INT;
  DECLARE v_orden INT;

  IF NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id_producto AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
  END IF;

  IF p_es_admin = 0 AND NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id_producto AND id_vendedor = p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tienes permiso sobre este artículo';
  END IF;

  SELECT COUNT(*), COALESCE(MAX(orden), -1) + 1
    INTO v_total, v_orden
    FROM producto_imagenes
   WHERE id_producto = p_id_producto;

  IF v_total >= 6 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Máximo 6 imágenes por artículo';
  END IF;

  INSERT INTO producto_imagenes (id_producto, url, public_id, orden)
  VALUES (p_id_producto, p_url, p_public_id, v_orden);

  SELECT LAST_INSERT_ID() AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_imagen_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_imagen_eliminar`(
  IN p_id_imagen  INT,
  IN p_id_usuario INT,
  IN p_es_admin   TINYINT
)
BEGIN
  DECLARE v_producto  INT;
  DECLARE v_public_id VARCHAR(200);

  SELECT id_producto, public_id INTO v_producto, v_public_id
    FROM producto_imagenes WHERE id = p_id_imagen;

  IF v_producto IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La imagen no existe';
  END IF;

  IF p_es_admin = 0 AND NOT EXISTS (SELECT 1 FROM productos WHERE id = v_producto AND id_vendedor = p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tienes permiso sobre este artículo';
  END IF;

  DELETE FROM producto_imagenes WHERE id = p_id_imagen;

  SELECT v_public_id AS public_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_imagen_principal` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_imagen_principal`(
  IN p_id_imagen  INT,
  IN p_id_usuario INT,
  IN p_es_admin   TINYINT
)
BEGIN
  DECLARE v_producto INT;
  DECLARE v_orden    INT;

  SELECT id_producto INTO v_producto FROM producto_imagenes WHERE id = p_id_imagen;

  IF v_producto IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La imagen no existe';
  END IF;

  IF p_es_admin = 0 AND NOT EXISTS (SELECT 1 FROM productos WHERE id = v_producto AND id_vendedor = p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No tienes permiso sobre este artículo';
  END IF;

  SELECT COALESCE(MIN(orden), 0) - 1 INTO v_orden
    FROM producto_imagenes WHERE id_producto = v_producto;

  UPDATE producto_imagenes SET orden = v_orden WHERE id = p_id_imagen;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_producto_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_producto_obtener`(IN p_id INT)
BEGIN
  SELECT
    p.id, p.nombre, p.descripcion, p.caracteristicas,
    p.id_categoria, c.nombre AS categoria, p.id_vendedor,
    p.condicion, p.conectividad,
    p.precio,
    fn_oferta_actual(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS precio_oferta,
    fn_oferta_fin(p.id, p.precio, p.precio_oferta, p.oferta_hasta) AS oferta_hasta,
    p.stock,
    p.ventas, p.calificacion_promedio, p.total_resenas,
    COALESCE((SELECT i.url FROM producto_imagenes i
               WHERE i.id_producto = p.id ORDER BY i.orden, i.id LIMIT 1), p.imagen_url) AS imagen_url,
    (SELECT GROUP_CONCAT(pl.nombre ORDER BY pl.nombre SEPARATOR ', ')
       FROM producto_plataformas pp
       JOIN plataformas pl ON pl.id = pp.id_plataforma
      WHERE pp.id_producto = p.id) AS plataformas
  FROM productos p
  JOIN categorias c ON c.id = p.id_categoria
  WHERE p.id = p_id AND p.activo = 1;

  SELECT id, url, orden
    FROM producto_imagenes
   WHERE id_producto = p_id
   ORDER BY orden, id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resenas_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resenas_listar`(IN p_id_producto INT, IN p_id_usuario INT)
BEGIN
  SELECT r.id, r.id_usuario, u.nombre AS autor, r.calificacion, r.comentario,
         r.creado, r.actualizado,
         CASE WHEN p_id_usuario IS NOT NULL AND r.id_usuario = p_id_usuario THEN 1 ELSE 0 END AS es_mia
    FROM resenas r
    JOIN usuarios u ON u.id = r.id_usuario
   WHERE r.id_producto = p_id_producto
   ORDER BY r.creado DESC, r.id DESC;

  SELECT calificacion AS estrellas, COUNT(*) AS total
    FROM resenas
   WHERE id_producto = p_id_producto
   GROUP BY calificacion;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resena_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resena_eliminar`(
  IN p_id         INT,
  IN p_id_usuario INT,
  IN p_es_admin   TINYINT
)
BEGIN
  DECLARE v_producto INT;
  DECLARE v_autor    INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT id_producto, id_usuario INTO v_producto, v_autor FROM resenas WHERE id = p_id;

  IF v_producto IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La reseña no existe';
  END IF;
  IF p_es_admin = 0 AND v_autor <> p_id_usuario THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No puedes eliminar esta reseña';
  END IF;

  START TRANSACTION;

  DELETE FROM resenas WHERE id = p_id;

  UPDATE productos
     SET calificacion_promedio = (SELECT COALESCE(ROUND(AVG(calificacion), 2), 0)
                                    FROM resenas WHERE id_producto = v_producto),
         total_resenas = (SELECT COUNT(*) FROM resenas WHERE id_producto = v_producto)
   WHERE id = v_producto;

  COMMIT;

  SELECT calificacion_promedio AS promedio, total_resenas AS total
    FROM productos WHERE id = v_producto;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resena_guardar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resena_guardar`(
  IN p_id_producto INT,
  IN p_id_usuario  INT,
  IN p_calificacion TINYINT,
  IN p_comentario  VARCHAR(1000)
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_calificacion IS NULL OR p_calificacion < 1 OR p_calificacion > 5 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La calificación debe ser de 1 a 5 estrellas';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM productos WHERE id = p_id_producto AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
  END IF;

  -- Solo califica quien ya compró y pagó este producto
  IF NOT EXISTS (SELECT 1
                   FROM pedidos o
                   JOIN pedido_items i ON i.id_pedido = o.id
                  WHERE o.id_usuario = p_id_usuario
                    AND i.id_producto = p_id_producto
                    AND o.estado IN ('Pagado', 'En preparación', 'Enviado', 'Entregado')) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo pueden calificar quienes ya compraron y pagaron este producto';
  END IF;

  START TRANSACTION;

  INSERT INTO resenas (id_producto, id_usuario, calificacion, comentario)
  VALUES (p_id_producto, p_id_usuario, p_calificacion, p_comentario)
  ON DUPLICATE KEY UPDATE
    calificacion = VALUES(calificacion),
    comentario = VALUES(comentario);

  UPDATE productos
     SET calificacion_promedio = (SELECT COALESCE(ROUND(AVG(calificacion), 2), 0)
                                    FROM resenas WHERE id_producto = p_id_producto),
         total_resenas = (SELECT COUNT(*) FROM resenas WHERE id_producto = p_id_producto)
   WHERE id = p_id_producto;

  COMMIT;

  SELECT calificacion_promedio AS promedio, total_resenas AS total
    FROM productos WHERE id = p_id_producto;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resena_mia` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resena_mia`(IN p_id_producto INT, IN p_id_usuario INT)
BEGIN
  SELECT
    EXISTS (SELECT 1
              FROM pedidos o
              JOIN pedido_items i ON i.id_pedido = o.id
             WHERE o.id_usuario = p_id_usuario
               AND i.id_producto = p_id_producto
               AND o.estado IN ('Pagado', 'En preparación', 'Enviado', 'Entregado')) AS compro,
    r.id, r.calificacion, r.comentario
  FROM (SELECT 1 AS uno) x
  LEFT JOIN resenas r ON r.id_producto = p_id_producto AND r.id_usuario = p_id_usuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_salud` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_salud`()
BEGIN
  SELECT 1 AS ok;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_solicitudes_socio_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_solicitudes_socio_listar`(IN p_estado VARCHAR(20))
BEGIN
  SELECT s.id, s.id_usuario, u.nombre, u.correo, s.motivo, s.estado,
         s.fecha_solicitud, s.fecha_resolucion
    FROM solicitudes_socio s
    JOIN usuarios u ON u.id = s.id_usuario
   WHERE (p_estado IS NULL OR p_estado = '' OR s.estado = p_estado)
   ORDER BY (s.estado = 'pendiente') DESC, s.fecha_solicitud DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_solicitud_socio_crear` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_solicitud_socio_crear`(
  IN p_id_usuario INT,
  IN p_motivo     VARCHAR(500)
)
BEGIN
  DECLARE v_rol VARCHAR(20);

  SELECT rol INTO v_rol FROM usuarios WHERE id = p_id_usuario AND activo = 1;

  IF v_rol IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El usuario no existe';
  END IF;

  IF v_rol <> 'cliente' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tu cuenta ya tiene permisos de socio o administrador';
  END IF;

  IF EXISTS (SELECT 1 FROM solicitudes_socio WHERE id_usuario = p_id_usuario AND estado = 'pendiente') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya tienes una solicitud pendiente';
  END IF;

  INSERT INTO solicitudes_socio (id_usuario, motivo) VALUES (p_id_usuario, p_motivo);

  SELECT LAST_INSERT_ID() AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_solicitud_socio_mia` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_solicitud_socio_mia`(IN p_id_usuario INT)
BEGIN
  SELECT s.id, s.id_usuario, u.nombre, u.correo, s.motivo, s.estado,
         s.fecha_solicitud, s.fecha_resolucion
    FROM solicitudes_socio s
    JOIN usuarios u ON u.id = s.id_usuario
   WHERE s.id_usuario = p_id_usuario
   ORDER BY s.id DESC
   LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_solicitud_socio_resolver` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_solicitud_socio_resolver`(
  IN p_id       INT,
  IN p_aprobar  TINYINT,
  IN p_id_admin INT
)
BEGIN
  DECLARE v_estado  VARCHAR(20);
  DECLARE v_usuario INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT estado, id_usuario INTO v_estado, v_usuario FROM solicitudes_socio WHERE id = p_id;

  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud no existe';
  END IF;

  IF v_estado <> 'pendiente' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud ya fue resuelta';
  END IF;

  START TRANSACTION;

  UPDATE solicitudes_socio
     SET estado = IF(p_aprobar = 1, 'aprobada', 'rechazada'),
         fecha_resolucion = NOW(),
         id_admin = p_id_admin
   WHERE id = p_id;

  IF p_aprobar = 1 THEN
    UPDATE usuarios SET rol = 'socio' WHERE id = v_usuario AND rol = 'cliente';
  END IF;

  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_obtener`(IN p_id INT)
BEGIN
  SELECT id, nombre, correo, rol
    FROM usuarios
   WHERE id = p_id AND activo = 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_obtener_por_correo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_obtener_por_correo`(IN p_correo VARCHAR(150))
BEGIN
  SELECT id, nombre, correo, password_hash, rol
    FROM usuarios
   WHERE correo = p_correo AND activo = 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_registrar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_registrar`(
  IN p_nombre         VARCHAR(100),
  IN p_correo         VARCHAR(150),
  IN p_password_hash  VARCHAR(100)
)
BEGIN
  IF EXISTS (SELECT 1 FROM usuarios WHERE correo = p_correo) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo ya está registrado';
  END IF;

  INSERT INTO usuarios (nombre, correo, password_hash)
  VALUES (p_nombre, p_correo, p_password_hash);

  SELECT LAST_INSERT_ID() AS id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-27 10:43:42
