/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.5.2-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: el_triunfo
-- ------------------------------------------------------
-- Server version	11.5.2-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `administrador`
--

DROP TABLE IF EXISTS `administrador`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `administrador` (
  `idAdmin` int(11) NOT NULL AUTO_INCREMENT,
  `idUsuario` int(11) DEFAULT NULL,
  PRIMARY KEY (`idAdmin`),
  UNIQUE KEY `idUsuario` (`idUsuario`),
  CONSTRAINT `fkAdminUsuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `administrador`
--

LOCK TABLES `administrador` WRITE;
/*!40000 ALTER TABLE `administrador` DISABLE KEYS */;
INSERT INTO `administrador` VALUES
(1,25),
(2,27),
(3,31);
/*!40000 ALTER TABLE `administrador` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `articulo`
--

DROP TABLE IF EXISTS `articulo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `articulo` (
  `idArticulo` int(11) NOT NULL AUTO_INCREMENT,
  `nomArt` varchar(50) NOT NULL,
  `modelo` varchar(50) DEFAULT NULL,
  `precioArticulo` decimal(10,2) DEFAULT NULL,
  `stock` int(11) DEFAULT NULL,
  `unidad` varchar(20) DEFAULT NULL,
  `idClasificacion` int(11) DEFAULT NULL,
  `idMarca` int(11) DEFAULT NULL,
  PRIMARY KEY (`idArticulo`),
  KEY `fkClasificacionArticulo` (`idClasificacion`),
  KEY `fkMarcaArticulo` (`idMarca`),
  CONSTRAINT `fkClasificacionArticulo` FOREIGN KEY (`idClasificacion`) REFERENCES `clasificacion` (`idClasificacion`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fkMarcaArticulo` FOREIGN KEY (`idMarca`) REFERENCES `marca` (`idMarca`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `articulo`
--

LOCK TABLES `articulo` WRITE;
/*!40000 ALTER TABLE `articulo` DISABLE KEYS */;
INSERT INTO `articulo` VALUES
(1,'Pluma Bic Cristal Azul','BC-AZ',6.50,300,'pieza',12,1),
(2,'Lápiz Paper Mate No.2','PM-HB2',4.20,100,'pieza',2,2),
(3,'Cuaderno Profesional Scribe','SCR-100H',35.00,250,'pieza',14,13),
(4,'Tijeras Maped 6\"','MP-6PL',22.00,200,'pieza',2,9),
(5,'Marcador Sharpie Negro','SH-NG',18.00,350,'pieza',12,6),
(6,'Resistol Blanco 850ml','RS-850',28.50,180,'pieza',9,8),
(7,'Goma Kores Blanca','KR-BL',10.00,396,'pieza',13,8),
(8,'Colores Crayola 12pzas','CR-12',42.00,220,'caja',3,12),
(9,'Engrapadora Barrilito Metálica','BR-MT',65.00,150,'pieza',4,18),
(10,'Hojas Carta Scribe 500h','SCR-500',95.00,300,'paquete',14,13),
(11,'Marcadores Faber-Castell 6pzs','FC-6M',85.00,180,'set',3,5),
(12,'Memoria USB 32GB Pilot','PL-32G',129.00,100,'pieza',5,7),
(13,'Calculadora Científica','CAS-240',399.00,100,'pieza',5,7),
(14,'Papel Bond 75g Carta','PB-75C',89.00,200,'paquete',14,13),
(15,'Carpeta Plástica Azul','CP-AZ',25.00,220,'pieza',7,18),
(16,'Tinta Epson Negra','EP-664',120.00,80,'pieza',10,20),
(17,'Caja de Clips 100pz','CL-100',14.00,393,'caja',11,18),
(18,'Cinta Doble Cara Adix','AD-DC',25.00,178,'pieza',9,14),
(19,'Resaltadores Pentel 6pzs','PT-6R',70.00,140,'set',12,16),
(20,'Pintura Acrílica Artesco','ACR-500',55.00,160,'frasco',3,17);
/*!40000 ALTER TABLE `articulo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cargo`
--

DROP TABLE IF EXISTS `cargo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cargo` (
  `idCargo` int(11) NOT NULL AUTO_INCREMENT,
  `nombreCargo` varchar(50) NOT NULL,
  `sueldoBase` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`idCargo`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cargo`
--

LOCK TABLES `cargo` WRITE;
/*!40000 ALTER TABLE `cargo` DISABLE KEYS */;
INSERT INTO `cargo` VALUES
(1,'Administrador',7500.00),
(2,'Vendedor',8200.00),
(3,'Encargado de Almacén',9500.00),
(4,'Supervisor de Ventas',12000.00),
(5,'Gerente',15000.00),
(6,'Auxiliar Administrativo',7800.00),
(7,'Recepcionista',7200.00),
(8,'Repartidor',6800.00),
(9,'Auxiliar de Limpieza',6000.00),
(10,'Jefe de Compras',13000.00),
(11,'Asistente de Gerencia',9800.00),
(12,'Contador',14000.00),
(13,'Marketing y Publicidad',11000.00),
(14,'Soporte Técnico',10500.00),
(15,'Diseñador Gráfico',9500.00),
(16,'Almacenista',7200.00),
(17,'Inventarista',8800.00),
(18,'Cobrador',7600.00),
(19,'Supervisor de Caja',12500.00),
(20,'Vigilante',6500.00),
(21,'Administrador',7500.00),
(22,'Vendedor',8200.00),
(23,'Encargado de Almacén',9500.00),
(24,'Supervisor de Ventas',12000.00),
(25,'Gerente',15000.00),
(26,'Auxiliar Administrativo',7800.00),
(27,'Recepcionista',7200.00),
(28,'Repartidor',6800.00),
(29,'Auxiliar de Limpieza',6000.00),
(30,'Jefe de Compras',13000.00),
(31,'Asistente de Gerencia',9800.00),
(32,'Contador',14000.00),
(33,'Marketing y Publicidad',11000.00),
(34,'Soporte Técnico',10500.00),
(35,'Diseñador Gráfico',9500.00),
(36,'Almacenista',7200.00),
(37,'Inventarista',8800.00),
(38,'Cobrador',7600.00),
(39,'Supervisor de Caja',12500.00),
(40,'Vigilante',6500.00);
/*!40000 ALTER TABLE `cargo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `clasificacion`
--

DROP TABLE IF EXISTS `clasificacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `clasificacion` (
  `idClasificacion` int(11) NOT NULL AUTO_INCREMENT,
  `nombreClasificacion` varchar(50) NOT NULL,
  PRIMARY KEY (`idClasificacion`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clasificacion`
--

LOCK TABLES `clasificacion` WRITE;
/*!40000 ALTER TABLE `clasificacion` DISABLE KEYS */;
INSERT INTO `clasificacion` VALUES
(1,'Papelería general'),
(2,'Útiles escolares'),
(3,'Arte y dibujo'),
(4,'Oficina'),
(5,'Tecnología'),
(6,'Manualidades'),
(7,'Organización'),
(8,'Cómputo'),
(9,'Adhesivos'),
(10,'Impresión'),
(11,'Embalaje'),
(12,'Escritura'),
(13,'Corrección'),
(14,'Papeles y libretas'),
(15,'Accesorios escolares'),
(16,'Suministros de limpieza'),
(17,'Decoración'),
(18,'Didácticos'),
(19,'Material reciclado'),
(20,'Otros');
/*!40000 ALTER TABLE `clasificacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cliente`
--

DROP TABLE IF EXISTS `cliente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cliente` (
  `idCliente` int(11) NOT NULL AUTO_INCREMENT,
  `idUsuario` int(11) DEFAULT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `idDomicilio` int(11) DEFAULT NULL,
  PRIMARY KEY (`idCliente`),
  UNIQUE KEY `idUsuario` (`idUsuario`),
  KEY `fkDomicilioCliente` (`idDomicilio`),
  CONSTRAINT `fkClienteUsuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fkDomicilioCliente` FOREIGN KEY (`idDomicilio`) REFERENCES `domicilio` (`idDomicilio`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cliente`
--

LOCK TABLES `cliente` WRITE;
/*!40000 ALTER TABLE `cliente` DISABLE KEYS */;
INSERT INTO `cliente` VALUES
(1,3,'5511223344',3),
(2,4,'5522334455',4),
(3,6,'5533445566',5),
(4,8,'5544556677',6),
(5,10,'5555667788',7),
(6,12,'5566778899',8),
(7,14,'5577889900',9),
(8,16,'5588990011',10),
(9,18,'5599001122',11),
(10,20,'5500112233',12),
(11,1,'5511002233',13),
(12,2,'5522003344',14),
(13,5,'5533004455',15),
(14,7,'5544005566',16),
(15,9,'5555006677',17),
(16,11,'5566007788',18),
(17,13,'5577008899',19),
(18,15,'5588009900',20),
(19,17,'5599010011',1),
(20,19,'5500120022',2),
(21,26,'9512246798',22),
(22,32,'9515928958',28);
/*!40000 ALTER TABLE `cliente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cortecaja`
--

DROP TABLE IF EXISTS `cortecaja`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cortecaja` (
  `idCorte` int(11) NOT NULL AUTO_INCREMENT,
  `fechaInicio` datetime NOT NULL,
  `fechaCierre` datetime DEFAULT NULL,
  `idEmp` int(11) DEFAULT NULL,
  `montoInicial` decimal(10,2) DEFAULT 0.00,
  `ventasTotales` decimal(10,2) DEFAULT 0.00,
  `ingresos` decimal(10,2) DEFAULT 0.00,
  `egresos` decimal(10,2) DEFAULT 0.00,
  `montoFinal` decimal(10,2) DEFAULT 0.00,
  `observaciones` text DEFAULT NULL,
  PRIMARY KEY (`idCorte`),
  KEY `fkCorteEmpleado` (`idEmp`),
  CONSTRAINT `fkCorteEmpleado` FOREIGN KEY (`idEmp`) REFERENCES `empleado` (`idEmp`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cortecaja`
--

LOCK TABLES `cortecaja` WRITE;
/*!40000 ALTER TABLE `cortecaja` DISABLE KEYS */;
INSERT INTO `cortecaja` VALUES
(1,'2025-11-01 08:00:00','2025-11-01 18:00:00',1,1000.00,125.00,125.00,0.00,1125.00,'Día normal'),
(2,'2025-11-02 08:00:00','2025-11-02 18:00:00',2,1000.00,575.50,575.50,0.00,1575.50,'Buen flujo'),
(3,'2025-11-03 08:00:00','2025-11-03 18:00:00',3,1000.00,470.00,470.00,0.00,1470.00,'Ventas estables'),
(4,'2025-11-04 08:00:00','2025-11-04 18:00:00',4,1000.00,880.00,880.00,0.00,1880.00,'Muy buen día'),
(5,'2025-11-05 08:00:00','2025-11-05 18:00:00',5,1000.00,630.00,630.00,0.00,1630.00,'Normal'),
(6,'2025-11-06 08:00:00','2025-11-06 18:00:00',6,1000.00,625.00,625.00,0.00,1625.00,'Sin novedades'),
(7,'2025-11-07 08:00:00','2025-11-07 18:00:00',7,1000.00,745.00,745.00,0.00,1745.00,'Ventas buenas'),
(8,'2025-11-08 08:00:00','2025-11-08 18:00:00',8,1000.00,529.00,529.00,0.00,1529.00,'Clientes frecuentes'),
(9,'2025-11-09 08:00:00','2025-11-09 18:00:00',9,1000.00,970.00,970.00,0.00,1970.00,'Excelente día'),
(10,'2025-11-10 08:00:00','2025-11-10 18:00:00',10,1000.00,590.00,590.00,0.00,1590.00,'Cierre normal');
/*!40000 ALTER TABLE `cortecaja` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `detallecorte`
--

DROP TABLE IF EXISTS `detallecorte`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `detallecorte` (
  `idDetalleCorte` int(11) NOT NULL AUTO_INCREMENT,
  `idCorte` int(11) NOT NULL,
  `idTipoPago` int(11) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  PRIMARY KEY (`idDetalleCorte`),
  KEY `fkDetCorte` (`idCorte`),
  KEY `fkDetCorteTipo` (`idTipoPago`),
  CONSTRAINT `fkDetCorte` FOREIGN KEY (`idCorte`) REFERENCES `cortecaja` (`idCorte`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fkDetCorteTipo` FOREIGN KEY (`idTipoPago`) REFERENCES `tipopago` (`idTipoPago`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detallecorte`
--

LOCK TABLES `detallecorte` WRITE;
/*!40000 ALTER TABLE `detallecorte` DISABLE KEYS */;
INSERT INTO `detallecorte` VALUES
(1,1,1,500.00),
(2,1,2,400.00),
(3,2,1,300.00),
(4,2,2,275.50),
(5,3,1,200.00),
(6,3,2,170.00),
(7,4,1,480.00),
(8,4,2,300.00),
(9,5,1,330.00),
(10,5,2,300.00),
(11,6,1,325.00),
(12,6,2,300.00),
(13,7,1,345.00),
(14,7,2,250.00),
(15,8,1,229.00),
(16,8,2,300.00),
(17,9,1,470.00),
(18,9,2,300.00),
(19,10,1,290.00),
(20,10,2,300.00);
/*!40000 ALTER TABLE `detallecorte` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `detallepedido`
--

DROP TABLE IF EXISTS `detallepedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `detallepedido` (
  `idDetallePedido` int(11) NOT NULL AUTO_INCREMENT,
  `idPedido` int(11) DEFAULT NULL,
  `idArticulo` int(11) DEFAULT NULL,
  `cantidad` decimal(10,2) NOT NULL,
  `costoUnitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) GENERATED ALWAYS AS (`cantidad` * `costoUnitario`) STORED,
  PRIMARY KEY (`idDetallePedido`),
  KEY `fkDetPedido` (`idPedido`),
  KEY `fkDetArticulo` (`idArticulo`),
  CONSTRAINT `fkDetArticulo` FOREIGN KEY (`idArticulo`) REFERENCES `articulo` (`idArticulo`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fkDetPedido` FOREIGN KEY (`idPedido`) REFERENCES `pedido` (`idPedido`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detallepedido`
--

LOCK TABLES `detallepedido` WRITE;
/*!40000 ALTER TABLE `detallepedido` DISABLE KEYS */;
INSERT INTO `detallepedido` VALUES
(1,1,1,50.00,5.00,250.00),
(2,2,3,20.00,30.00,600.00),
(3,3,4,40.00,18.00,720.00),
(4,4,5,30.00,15.00,450.00),
(5,5,6,20.00,25.00,500.00),
(6,6,7,40.00,8.00,320.00),
(7,7,8,25.00,35.00,875.00),
(8,8,9,10.00,60.00,600.00),
(9,9,10,15.00,80.00,1200.00),
(10,10,11,10.00,70.00,700.00),
(11,11,12,5.00,120.00,600.00),
(12,12,13,8.00,350.00,2800.00),
(13,13,14,10.00,70.00,700.00),
(14,14,15,15.00,20.00,300.00),
(15,15,16,20.00,100.00,2000.00),
(16,16,17,15.00,12.00,180.00),
(17,17,18,10.00,20.00,200.00),
(18,18,19,5.00,60.00,300.00),
(19,19,20,5.00,50.00,250.00),
(20,20,2,100.00,3.50,350.00);
/*!40000 ALTER TABLE `detallepedido` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `domicilio`
--

DROP TABLE IF EXISTS `domicilio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `domicilio` (
  `idDomicilio` int(11) NOT NULL AUTO_INCREMENT,
  `calle` varchar(50) DEFAULT NULL,
  `numero` varchar(10) DEFAULT NULL,
  `colonia` varchar(50) DEFAULT NULL,
  `ciudad` varchar(50) DEFAULT NULL,
  `estado` varchar(50) DEFAULT NULL,
  `cp` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`idDomicilio`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `domicilio`
--

LOCK TABLES `domicilio` WRITE;
/*!40000 ALTER TABLE `domicilio` DISABLE KEYS */;
INSERT INTO `domicilio` VALUES
(1,'Av Hidalgo','123','Centro','Puebla','Puebla','72000'),
(2,'Calle Reforma','45','San Pedro','Toluca','Estado de México','50000'),
(3,'Privada Las Rosas','21','Roma','CDMX','CDMX','06700'),
(4,'Av Juárez','17','San Juan','Veracruz','Veracruz','91700'),
(5,'Calle Luna','8','Mirador','Mérida','Yucatán','97000'),
(6,'Calle del Sol','33','Industrial','Monterrey','Nuevo León','64000'),
(7,'Av Central','50','Centro','Guadalajara','Jalisco','44100'),
(8,'Calle Norte','5','Campestre','León','Guanajuato','37000'),
(9,'Calle Reforma','67','Centro','Querétaro','Querétaro','76000'),
(10,'Av Universidad','100','Las Torres','Tuxtla Gutiérrez','Chiapas','29000'),
(11,'Calle Hidalgo','75','Zaragoza','Pachuca','Hidalgo','42000'),
(12,'Calle 5 de Mayo','23','Centro','San Luis Potosí','SLP','78000'),
(13,'Av Reforma','85','Centro','Tampico','Tamaulipas','89000'),
(14,'Calle Ocampo','41','Juárez','Durango','Durango','34000'),
(15,'Calle Independencia','72','Centro','Oaxaca','Oaxaca','68000'),
(16,'Calle Morelos','19','Centro','Cuernavaca','Morelos','62000'),
(17,'Calle Los Pinos','12','Campestre','Campeche','Campeche','24000'),
(18,'Av Hidalgo','64','Centro','Colima','Colima','28000'),
(19,'Av Revolución','55','Centro','Torreón','Coahuila','27000'),
(20,'Calle Iturbide','89','San Ángel','CDMX','CDMX','01000'),
(21,'jazmines','2','reforma','oaxaca','oaxaca','65789'),
(22,'Sin especificar','S/N','Sin especificar','Ciudad','Estado','00000'),
(23,'jazmines','2','reforma','oaxaca','oaxaca','65789'),
(24,'jazmines','2','reforma','oaxaca','oaxaca','65789'),
(25,'jazmines','2','reforma','oaxaca','oaxaca','65789'),
(26,'2','2','la cuesta','Ciudad','Estado','332324'),
(27,'jazmines','2','reforma','oaxaca','oaxaca','65789'),
(28,'Sin especificar','S/N','Sin especificar','Ciudad','Estado','00000');
/*!40000 ALTER TABLE `domicilio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `empleado`
--

DROP TABLE IF EXISTS `empleado`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `empleado` (
  `idEmp` int(11) NOT NULL AUTO_INCREMENT,
  `idUsuario` int(11) DEFAULT NULL,
  `idDomicilio` int(11) DEFAULT NULL,
  `idCargo` int(11) DEFAULT NULL,
  `sueldo` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`idEmp`),
  UNIQUE KEY `idUsuario` (`idUsuario`),
  KEY `fkDomicilioEmpleado` (`idDomicilio`),
  KEY `fkCargoEmpleado` (`idCargo`),
  CONSTRAINT `fkCargoEmpleado` FOREIGN KEY (`idCargo`) REFERENCES `cargo` (`idCargo`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fkDomicilioEmpleado` FOREIGN KEY (`idDomicilio`) REFERENCES `domicilio` (`idDomicilio`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fkEmpleadoUsuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `empleado`
--

LOCK TABLES `empleado` WRITE;
/*!40000 ALTER TABLE `empleado` DISABLE KEYS */;
INSERT INTO `empleado` VALUES
(1,2,1,1,8500.00),
(2,5,2,2,9000.00),
(3,7,3,3,10000.00),
(4,9,4,4,12000.00),
(5,11,5,5,15000.00),
(6,13,6,6,8200.00),
(7,15,7,7,7300.00),
(8,17,8,8,7000.00),
(9,19,9,9,6200.00),
(10,20,10,10,13500.00),
(11,1,11,4,12000.00),
(12,4,12,5,15000.00),
(13,6,13,6,8200.00),
(14,8,14,7,7300.00),
(15,10,15,8,7000.00),
(16,12,16,9,6200.00),
(17,14,17,10,13500.00),
(18,16,18,3,9500.00),
(19,18,19,2,9000.00),
(20,3,20,1,8500.00),
(21,25,21,4,15000.00),
(22,27,23,4,15000.00),
(23,28,24,2,8000.00),
(24,29,25,2,8000.00),
(25,30,26,2,8000.00),
(26,31,27,4,15000.00);
/*!40000 ALTER TABLE `empleado` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `marca`
--

DROP TABLE IF EXISTS `marca`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `marca` (
  `idMarca` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  PRIMARY KEY (`idMarca`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `marca`
--

LOCK TABLES `marca` WRITE;
/*!40000 ALTER TABLE `marca` DISABLE KEYS */;
INSERT INTO `marca` VALUES
(1,'Bic'),
(2,'Paper Mate'),
(3,'Norma'),
(4,'Staedtler'),
(5,'Faber-Castell'),
(6,'Sharpie'),
(7,'Pilot'),
(8,'Kores'),
(9,'Maped'),
(10,'Pelikan'),
(11,'Azor'),
(12,'Crayola'),
(13,'Scribe'),
(14,'Adix'),
(15,'Tombow'),
(16,'Pentel'),
(17,'Artesco'),
(18,'Barrilito'),
(19,'TintaPro'),
(20,'OfficeMax');
/*!40000 ALTER TABLE `marca` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pago`
--

DROP TABLE IF EXISTS `pago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pago` (
  `idPago` int(11) NOT NULL AUTO_INCREMENT,
  `idVenta` int(11) NOT NULL,
  `idTipoPago` int(11) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `referencia` varchar(100) DEFAULT NULL,
  `fechaPago` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`idPago`),
  KEY `fkPagoVenta` (`idVenta`),
  KEY `fkPagoTipo` (`idTipoPago`),
  CONSTRAINT `fkPagoTipo` FOREIGN KEY (`idTipoPago`) REFERENCES `tipopago` (`idTipoPago`) ON UPDATE CASCADE,
  CONSTRAINT `fkPagoVenta` FOREIGN KEY (`idVenta`) REFERENCES `venta` (`idVenta`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pago`
--

LOCK TABLES `pago` WRITE;
/*!40000 ALTER TABLE `pago` DISABLE KEYS */;
INSERT INTO `pago` VALUES
(1,1,1,125.00,'EF-001','2025-11-11 08:44:19'),
(2,2,2,220.50,'TC-002','2025-11-11 08:44:19'),
(3,3,3,355.00,'TR-003','2025-11-11 08:44:19'),
(4,4,1,499.00,'EF-004','2025-11-11 08:44:19'),
(5,5,1,150.00,'EF-005','2025-11-11 08:44:19'),
(6,6,2,320.00,'TC-006','2025-11-11 08:44:19'),
(7,7,3,270.00,'TR-007','2025-11-11 08:44:19'),
(8,8,2,610.00,'TC-008','2025-11-11 08:44:19'),
(9,9,1,480.00,'EF-009','2025-11-11 08:44:19'),
(10,10,2,150.00,'TC-010','2025-11-11 08:44:19'),
(11,11,3,245.00,'TR-011','2025-11-11 08:44:19'),
(12,12,1,380.00,'EF-012','2025-11-11 08:44:19'),
(13,13,2,195.00,'TC-013','2025-11-11 08:44:19'),
(14,14,1,550.00,'EF-014','2025-11-11 08:44:19'),
(15,15,2,99.00,'TC-015','2025-11-11 08:44:19'),
(16,16,3,430.00,'TR-016','2025-11-11 08:44:19'),
(17,17,1,310.00,'EF-017','2025-11-11 08:44:19'),
(18,18,2,660.00,'TC-018','2025-11-11 08:44:19'),
(19,19,3,385.00,'TR-019','2025-11-11 08:44:19'),
(20,20,1,205.00,'EF-020','2025-11-11 08:44:19'),
(21,21,1,92.00,'1','2025-11-20 19:04:34'),
(22,22,2,56.00,'2','2025-11-20 19:07:48'),
(23,23,1,36.00,'3','2025-11-20 19:15:14');
/*!40000 ALTER TABLE `pago` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedido`
--

DROP TABLE IF EXISTS `pedido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedido` (
  `idPedido` int(11) NOT NULL AUTO_INCREMENT,
  `fechaPedido` date NOT NULL,
  `totalPedido` decimal(10,2) DEFAULT NULL,
  `RFC` varchar(20) DEFAULT NULL,
  `idEmp` int(11) DEFAULT NULL,
  PRIMARY KEY (`idPedido`),
  KEY `fkPedidoProveedor` (`RFC`),
  KEY `fkPedidoEmpleado` (`idEmp`),
  CONSTRAINT `fkPedidoEmpleado` FOREIGN KEY (`idEmp`) REFERENCES `empleado` (`idEmp`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fkPedidoProveedor` FOREIGN KEY (`RFC`) REFERENCES `proveedor` (`RFC`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedido`
--

LOCK TABLES `pedido` WRITE;
/*!40000 ALTER TABLE `pedido` DISABLE KEYS */;
INSERT INTO `pedido` VALUES
(1,'2025-10-01',500.00,'PAP010101AAA',1),
(2,'2025-10-02',750.00,'UTL020202BBB',2),
(3,'2025-10-03',1250.00,'ART030303CCC',3),
(4,'2025-10-04',980.00,'OFI040404DDD',4),
(5,'2025-10-05',600.00,'TEC050505EEE',5),
(6,'2025-10-06',420.00,'MAN060606FFF',6),
(7,'2025-10-07',1350.00,'ORG070707GGG',7),
(8,'2025-10-08',860.00,'IMP080808HHH',8),
(9,'2025-10-09',720.00,'FAB090909III',9),
(10,'2025-10-10',1100.00,'DID101010JJJ',10),
(11,'2025-10-11',940.00,'LIM111111KKK',1),
(12,'2025-10-12',780.00,'MAT121212LLL',2),
(13,'2025-10-13',1050.00,'DEC131313MMM',3),
(14,'2025-10-14',1120.00,'SCO141414NNN',4),
(15,'2025-10-15',1330.00,'ECO151515OOO',5),
(16,'2025-10-16',870.00,'MAX161616PPP',6),
(17,'2025-10-17',930.00,'CRA171717QQQ',7),
(18,'2025-10-18',560.00,'TOP181818RRR',8),
(19,'2025-10-19',1020.00,'BAS191919SSS',9),
(20,'2025-10-20',900.00,'GEN202020TTT',10);
/*!40000 ALTER TABLE `pedido` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `proveedor`
--

DROP TABLE IF EXISTS `proveedor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proveedor` (
  `RFC` varchar(20) NOT NULL,
  `razonSocial` varchar(100) NOT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `idDomicilio` int(11) DEFAULT NULL,
  PRIMARY KEY (`RFC`),
  KEY `fkDomicilioProveedor` (`idDomicilio`),
  CONSTRAINT `fkDomicilioProveedor` FOREIGN KEY (`idDomicilio`) REFERENCES `domicilio` (`idDomicilio`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proveedor`
--

LOCK TABLES `proveedor` WRITE;
/*!40000 ALTER TABLE `proveedor` DISABLE KEYS */;
INSERT INTO `proveedor` VALUES
('ART030303CCC','ArteColor México','5576543210',3),
('BAS191919SSS','Básicos de Oficina S.A.','5522334455',19),
('CRA171717QQQ','CraftyHands','5588992211',17),
('DEC131313MMM','DecorArte','5588122233',13),
('DID101010JJJ','Didácticos Creativos','5545671234',10),
('ECO151515OOO','EcoPap S.A.','5533445566',15),
('FAB090909III','Fábrica de Adhesivos López','5588001122',9),
('GEN202020TTT','General Papelerías S.A.','5599556677',20),
('IMP080808HHH','Impresos Express','5590012233',8),
('LIM111111KKK','Suministros Limpiatodo','5577001122',11),
('MAN060606FFF','Manualidades del Valle','5523456789',6),
('MAT121212LLL','Materiales Escolares del Norte','5599900011',12),
('MAX161616PPP','MaxOffice Importaciones','5522113344',16),
('OFI040404DDD','OfiMax Distribuidores','5598765432',4),
('ORG070707GGG','OrganizaPro S.A.','5567891234',7),
('PAP010101AAA','Papelería Central S.A. de C.V.','5551234567',1),
('SCO141414NNN','SchoolOne','5545566677',14),
('TEC050505EEE','TechPap Systems','5512349876',5),
('TOP181818RRR','TopWriter Suppliers','5577889900',18),
('UTL020202BBB','Útiles Escolares del Centro','5587654321',2);
/*!40000 ALTER TABLE `proveedor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tipopago`
--

DROP TABLE IF EXISTS `tipopago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tipopago` (
  `idTipoPago` int(11) NOT NULL AUTO_INCREMENT,
  `nombreTipo` varchar(30) NOT NULL,
  PRIMARY KEY (`idTipoPago`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tipopago`
--

LOCK TABLES `tipopago` WRITE;
/*!40000 ALTER TABLE `tipopago` DISABLE KEYS */;
INSERT INTO `tipopago` VALUES
(1,'Efectivo'),
(2,'Tarjeta'),
(3,'Transferencia');
/*!40000 ALTER TABLE `tipopago` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `usuario` (
  `idUsuario` int(11) NOT NULL AUTO_INCREMENT,
  `nombreCompleto` varchar(70) NOT NULL,
  `correo` varchar(100) NOT NULL,
  `contraseña` varchar(100) NOT NULL,
  `direccion` varchar(100) DEFAULT NULL,
  `tipoUsuario` enum('Administrador','Empleado','Cliente') NOT NULL,
  `activo` tinyint(1) DEFAULT 1,
  PRIMARY KEY (`idUsuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES
(1,'Felipe de Jesus Antonio Ramirez','antram@gmail.com','admin1953','Calle 10 #123','Administrador',1),
(2,'Diana Laura Santiago Hernandez','diaherza@gmail.com','empl4396','Av Reforma','Empleado',1),
(3,'Luis Alberto Moreno Perez','luismp@gmail.com','cli1023','Calle Hidalgo #45','Cliente',1),
(4,'Maria Fernanda Torres Rojas','mfertr@gmail.com','cli2045','Privada Las Rosas #21','Cliente',1),
(5,'Carlos Enrique Zamora Diaz','carzam@gmail.com','emp9876','Av Juarez #17','Empleado',1),
(6,'Ana Sofia Martinez Ruiz','asmaru@gmail.com','cli5543','Calle Luna #8','Cliente',1),
(7,'Pedro Alonso Chavez Vega','pechve@gmail.com','emp1122','Calle del Sol #33','Empleado',1),
(8,'Lucia Daniela Ortiz Lopez','luorlo@gmail.com','cli7788','Av Central #50','Cliente',1),
(9,'Jorge Armando Peña Flores','jorpef@gmail.com','emp3344','Calle Norte #5','Empleado',1),
(10,'Adriana Paola Castillo Mejia','adrcas@gmail.com','cli6633','Calle Reforma #67','Cliente',1),
(11,'Miguel Angel Lopez Lara','miglop@gmail.com','emp5566','Av Universidad #100','Empleado',1),
(12,'Karina Alejandra Sanchez Cruz','karsan@gmail.com','cli9090','Privada Jazmin #13','Cliente',1),
(13,'Francisco Javier Gutierrez Soto','fragus@gmail.com','emp7788','Calle Hidalgo #75','Empleado',1),
(14,'Valeria Monserrat Flores Luna','valflo@gmail.com','cli5050','Calle 5 de Mayo #23','Cliente',1),
(15,'Oscar Eduardo Aguilar Nunez','osagnu@gmail.com','emp9900','Av Reforma #85','Empleado',1),
(16,'Camila Beatriz Romero Ortiz','camrom@gmail.com','cli3322','Calle Ocampo #41','Cliente',1),
(17,'Ruben Alejandro Perez Diaz','rubper@gmail.com','emp4488','Calle Independencia #72','Empleado',1),
(18,'Elena Guadalupe Rios Mendoza','elerm@gmail.com','cli7744','Calle Morelos #19','Cliente',1),
(19,'Daniela Paez Cruz','danpcr@gmail.com','cli5566','Calle Los Pinos #12','Cliente',1),
(20,'Emilio Gerardo Vázquez Silva','emivas@gmail.com','emp2233','Av Hidalgo #64','Empleado',1),
(25,'diana','diana@gmail.com','$2y$10$.UniT8sq5XE/Jo3VerkcNun1dg3eiDr9jUnH6inHCPiBMWadKv00.',NULL,'Administrador',1),
(26,'diana','diana1@gmail.com','$2y$10$mEt4IKq2ssvp/BtweMJ3xeodawC3L26sKiqCz7FGVVO15gkOoaa6.',NULL,'Cliente',1),
(27,'diana  laura','diana3@gmail.com','$2y$10$A4rO7RTGNcfyC2Qc7D0dk.Eei7cIOgwLgcCV0RfhOXwTZeg5e4yKC',NULL,'Administrador',1),
(28,'diana','diana4@gmail.com','$2y$10$zwlqTFNIUdFGMXRjQWMhUex6NDlT91248J/yRzMgbiSj9za5CEOZe',NULL,'Empleado',1),
(29,'felipe','fel@gmail.com','$2y$10$mbhcn8RJKemEuWpqH0Qvo.7/KajPXM3TMfOl3ihdnR27Vj5YQ8.4q',NULL,'Empleado',1),
(30,'olan','OLAN@gmail.com','$2y$10$xpI8rQjMHE1vnnUzT967fOqPDMSwQXGnUnAL1ssHUh0nAj4W7M6Zu',NULL,'Empleado',1),
(31,'felipe','feli@gmail.com','$2y$10$EM4qxGtRoHZuxUQZIBnu9OFpxPD9QpelH1b5MzCmrwEJNAzGsMC.C',NULL,'Administrador',1),
(32,'ABNER cruz','ab@gmail.com','$2y$10$nXA.Jsne3T.IeS0kEraofeGLM3Cun3rbew6cTuZK4GAn.hhbyuU7e',NULL,'Cliente',1);
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `venta`
--

DROP TABLE IF EXISTS `venta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `venta` (
  `idVenta` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `totalVenta` decimal(10,2) DEFAULT NULL,
  `idEmp` int(11) DEFAULT NULL,
  `idCliente` int(11) DEFAULT NULL,
  PRIMARY KEY (`idVenta`),
  KEY `fkVentaEmpleado` (`idEmp`),
  KEY `fkVentaCliente` (`idCliente`),
  CONSTRAINT `fkVentaCliente` FOREIGN KEY (`idCliente`) REFERENCES `cliente` (`idCliente`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fkVentaEmpleado` FOREIGN KEY (`idEmp`) REFERENCES `empleado` (`idEmp`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `venta`
--

LOCK TABLES `venta` WRITE;
/*!40000 ALTER TABLE `venta` DISABLE KEYS */;
INSERT INTO `venta` VALUES
(1,'2025-11-01 10:15:00',125.00,1,1),
(2,'2025-11-01 11:30:00',220.50,2,2),
(3,'2025-11-02 09:45:00',355.00,3,3),
(4,'2025-11-02 14:00:00',499.00,4,4),
(5,'2025-11-03 12:10:00',150.00,5,5),
(6,'2025-11-03 17:30:00',320.00,6,6),
(7,'2025-11-04 10:25:00',270.00,7,7),
(8,'2025-11-04 13:00:00',610.00,8,8),
(9,'2025-11-05 09:00:00',480.00,9,9),
(10,'2025-11-05 18:00:00',150.00,10,10),
(11,'2025-11-06 11:45:00',245.00,1,2),
(12,'2025-11-06 15:00:00',380.00,2,3),
(13,'2025-11-07 10:20:00',195.00,3,4),
(14,'2025-11-07 17:10:00',550.00,4,5),
(15,'2025-11-08 09:50:00',99.00,5,6),
(16,'2025-11-08 16:00:00',430.00,6,7),
(17,'2025-11-09 12:40:00',310.00,7,8),
(18,'2025-11-09 15:25:00',660.00,8,9),
(19,'2025-11-10 09:10:00',385.00,9,10),
(20,'2025-11-10 11:55:00',205.00,10,1),
(21,'2025-11-20 19:04:34',92.00,1,NULL),
(22,'2025-11-20 19:07:48',56.00,1,NULL),
(23,'2025-11-20 19:15:14',36.00,1,NULL);
/*!40000 ALTER TABLE `venta` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ventaarticulo`
--

DROP TABLE IF EXISTS `ventaarticulo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ventaarticulo` (
  `idVentaArticulo` int(11) NOT NULL AUTO_INCREMENT,
  `idVenta` int(11) DEFAULT NULL,
  `idArticulo` int(11) DEFAULT NULL,
  `cantidad` int(11) NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `importe` decimal(10,2) GENERATED ALWAYS AS (`cantidad` * `precio`) STORED,
  PRIMARY KEY (`idVentaArticulo`),
  KEY `fkVentaArtVenta` (`idVenta`),
  KEY `fkVentaArtArticulo` (`idArticulo`),
  CONSTRAINT `fkVentaArtArticulo` FOREIGN KEY (`idArticulo`) REFERENCES `articulo` (`idArticulo`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fkVentaArtVenta` FOREIGN KEY (`idVenta`) REFERENCES `venta` (`idVenta`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ventaarticulo`
--

LOCK TABLES `ventaarticulo` WRITE;
/*!40000 ALTER TABLE `ventaarticulo` DISABLE KEYS */;
INSERT INTO `ventaarticulo` VALUES
(1,1,1,10,6.50,65.00),
(2,2,3,5,35.00,175.00),
(3,3,4,3,22.00,66.00),
(4,4,5,10,18.00,180.00),
(5,5,8,4,42.00,168.00),
(6,6,9,2,65.00,130.00),
(7,7,10,2,95.00,190.00),
(8,8,11,1,85.00,85.00),
(9,9,12,1,129.00,129.00),
(10,10,14,2,89.00,178.00),
(11,11,6,3,28.50,85.50),
(12,12,7,4,9.00,36.00),
(13,13,13,1,399.00,399.00),
(14,14,15,2,25.00,50.00),
(15,15,16,1,120.00,120.00),
(16,16,17,3,15.00,45.00),
(17,17,18,2,25.00,50.00),
(18,18,19,1,70.00,70.00),
(19,19,20,2,55.00,110.00),
(20,20,2,10,4.20,42.00),
(21,21,17,3,14.00,42.00),
(22,21,18,2,25.00,50.00),
(23,22,17,4,14.00,56.00),
(24,23,7,4,9.00,36.00);
/*!40000 ALTER TABLE `ventaarticulo` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2025-11-21 10:47:20


