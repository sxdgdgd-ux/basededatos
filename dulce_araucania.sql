-- ====================================================================
-- Guía de Ejercicios
--     Funciones de conversión
--     Expresiones condicionales
--     Funciones de grupo, GROUP BY y HAVING
-- Escenario : Pastelería "Dulce Araucanía"
-- Script SQL de creación de una base de datos de prueba
-- Asignatura : Bases de Datos Estructuradas
-- Profesor : Patricio Briones Bonvallet
-- Inacap : Sede Temuco
-- Las tablas están construidas con fines didácticos
-- Todos los datos son ficticios y solo con fines académicos
-- ====================================================================

-- --------------------------------------------------------------------
-- 1. Creación de la base de datos
-- --------------------------------------------------------------------
DROP DATABASE IF EXISTS dulce_araucania;

CREATE DATABASE dulce_araucania
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_spanish_ci;

USE dulce_araucania;

-- Asegura que los acentos y la ñ se guarden correctamente
SET NAMES utf8mb4;

-- --------------------------------------------------------------------
-- 2. Creación de tablas (DDL)
-- --------------------------------------------------------------------

-- Catálogo de productos de la pastelería
CREATE TABLE t_producto (
  id              SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  codigo          CHAR(6)          NOT NULL UNIQUE,
  nombre          VARCHAR(60)      NOT NULL,
  categoria       ENUM('Tortas','Kuchenes','Galletas','Panes','Bebidas') NOT NULL,
  precio          INT UNSIGNED     NOT NULL,
  costo           DECIMAL(10,2)    NOT NULL,
  stock           SMALLINT         NOT NULL,
  stock_minimo    TINYINT UNSIGNED NOT NULL,
  peso_gramos     FLOAT            NOT NULL,
  calorias        DOUBLE           NULL,
  sin_gluten      BOOLEAN          NOT NULL DEFAULT FALSE,
  descripcion     TEXT             NULL,
  fecha_creacion  DATE             NOT NULL
) ENGINE = InnoDB;

-- Personal de las tres sucursales
CREATE TABLE t_empleado (
  id              TINYINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  rut             VARCHAR(12)      NOT NULL UNIQUE,
  nombre          VARCHAR(40)      NOT NULL,
  apellido        VARCHAR(40)      NOT NULL,
  cargo           VARCHAR(30)      NOT NULL,
  sucursal        VARCHAR(30)      NOT NULL,
  sueldo          INT UNSIGNED     NOT NULL,
  bono            DECIMAL(10,2)    NULL,
  fecha_ingreso   DATE             NOT NULL,
  hora_entrada    TIME             NOT NULL,
  email           VARCHAR(100)     NULL,
  celular         VARCHAR(15)      NULL,
  activo          BOOLEAN          NOT NULL DEFAULT TRUE
) ENGINE = InnoDB;

-- Clientes registrados
CREATE TABLE t_cliente (
  id              MEDIUMINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nombre          VARCHAR(80)      NOT NULL,
  comuna          VARCHAR(40)      NOT NULL,
  email           VARCHAR(100)     NULL,
  celular         VARCHAR(15)      NULL,
  telefono_fijo   VARCHAR(15)      NULL,
  anio_registro   YEAR             NOT NULL,
  preferencias    SET('Sin azúcar','Sin gluten','Vegano','Sin lactosa') NULL,
  total_compras   INT UNSIGNED     NULL
) ENGINE = InnoDB;

-- Pedidos por encargo (tortas, kuchenes, bandejas de galletas, etc.)
CREATE TABLE t_pedido (
  id                  INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  codigo_transaccion  BIGINT UNSIGNED  NOT NULL,
  cliente             VARCHAR(80)      NOT NULL,
  sucursal            VARCHAR(30)      NOT NULL,
  fecha_pedido        DATETIME         NOT NULL,
  fecha_entrega       DATE             NULL,
  total               INT UNSIGNED     NOT NULL,
  descuento           DECIMAL(5,2)     NULL,
  medio_pago          ENUM('Efectivo','Débito','Crédito','Transferencia') NOT NULL,
  estado              ENUM('Pendiente','Entregado','Anulado') NOT NULL,
  id_vendedor         TINYINT UNSIGNED NOT NULL,
  registrado          TIMESTAMP        DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

-- Detalle de ventas de mostrador
CREATE TABLE t_venta (
  id               INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  fecha            DATE              NOT NULL,
  sucursal         VARCHAR(30)       NOT NULL,
  producto         VARCHAR(60)       NOT NULL,
  categoria        VARCHAR(20)       NOT NULL,
  cantidad         SMALLINT UNSIGNED NOT NULL,
  precio_unitario  INT UNSIGNED      NOT NULL,
  id_vendedor      TINYINT UNSIGNED  NOT NULL
) ENGINE = InnoDB;

-- Insumos cargados desde la planilla de los proveedores.
-- IMPORTANTE : todas las columnas *_txt se importaron como TEXTO,
-- por lo que para operar con ellas es necesario convertirlas.
CREATE TABLE t_insumo_importado (
  id                   INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  codigo_txt           VARCHAR(10)  NOT NULL,
  insumo               VARCHAR(60)  NOT NULL,
  proveedor            VARCHAR(60)  NOT NULL,
  cantidad_txt         VARCHAR(10)  NOT NULL,
  precio_txt           VARCHAR(15)  NOT NULL,
  fecha_recepcion_txt  VARCHAR(20)  NOT NULL,
  vencimiento_txt      VARCHAR(10)  NOT NULL,
  temperatura_txt      VARCHAR(8)   NOT NULL,
  lote_txt             VARCHAR(10)  NOT NULL
) ENGINE = InnoDB;

-- --------------------------------------------------------------------
-- 3. Carga de datos (DML)
-- --------------------------------------------------------------------

-- Productos
INSERT INTO t_producto
(codigo, nombre, categoria, precio, costo, stock, stock_minimo, peso_gramos, calorias, sin_gluten, descripcion, fecha_creacion)
VALUES
('TO-001', 'Torta Selva Negra', 'Tortas', 18990, 9450.0, 6, 4, 1500, 410.5, FALSE, 'Bizcocho de chocolate, crema y guindas', '2019-03-10'),
('TO-002', 'Torta Tres Leches', 'Tortas', 16990, 8120.5, 3, 4, 1400, 385.0, FALSE, NULL, '2019-03-10'),
('TO-003', 'Torta Mil Hojas', 'Tortas', 21990, 11300.0, 5, 3, 1600, 450.2, FALSE, 'Hojarasca con manjar casero', '2018-11-02'),
('TO-004', 'Torta de Piña', 'Tortas', 15990, 7600.0, 0, 3, 1300, 360.0, FALSE, NULL, '2020-05-21'),
('TO-005', 'Torta Merengue Lúcuma', 'Tortas', 22990, 11950.75, 4, 2, 1500, 398.4, FALSE, 'Merengue, crema de lúcuma y nueces', '2021-09-15'),
('TO-006', 'Torta Amor Sin Gluten', 'Tortas', 24990, 13400.0, 2, 2, 1200, 372.9, TRUE, 'Versión sin gluten de la clásica Torta Amor', '2024-01-08'),
('KU-001', 'Kuchen de Murta', 'Kuchenes', 9990, 4300.0, 7, 3, 900, 290.0, FALSE, 'Receta tradicional del sur', '2018-11-02'),
('KU-002', 'Kuchen de Manzana', 'Kuchenes', 8490, 3550.0, 9, 3, 900, 275.5, FALSE, NULL, '2018-11-02'),
('KU-003', 'Kuchen de Frambuesa', 'Kuchenes', 9490, 4100.25, 1, 3, 850, 280.0, FALSE, NULL, '2020-02-14'),
('KU-004', 'Kuchen de Nuez', 'Kuchenes', 10990, 5200.0, 0, 2, 950, 330.8, FALSE, 'Nueces de la Región de La Araucanía', '2022-06-30'),
('GA-001', 'Alfajor de Manjar', 'Galletas', 990, 380.0, 120, 40, 60, 210.0, FALSE, NULL, '2018-11-02'),
('GA-002', 'Galletón de Avena', 'Galletas', 1290, 450.0, 35, 40, 90, 190.3, FALSE, NULL, '2021-04-12'),
('GA-003', 'Calzones Rotos (bolsa)', 'Galletas', 2490, 980.0, 48, 20, 250, NULL, FALSE, 'Bolsa de 250 g', '2019-07-01'),
('GA-004', 'Chilenito', 'Galletas', 1190, 420.5, 75, 30, 70, 205.7, FALSE, NULL, '2018-11-02'),
('GA-005', 'Galletas de Mantequilla Sin Gluten', 'Galletas', 2990, 1350.0, 18, 20, 200, NULL, TRUE, 'Caja de 12 unidades', '2023-10-05'),
('PA-001', 'Marraqueta (kg)', 'Panes', 2190, 950.0, 40, 25, 1000, 270.0, FALSE, NULL, '2018-11-02'),
('PA-002', 'Hallulla (kg)', 'Panes', 2090, 900.0, 22, 25, 1000, 265.0, FALSE, NULL, '2018-11-02'),
('PA-003', 'Pan Amasado', 'Panes', 450, 160.0, 90, 50, 110, 300.1, FALSE, NULL, '2018-11-02'),
('PA-004', 'Pan de Pascua', 'Panes', 6990, 3100.0, 15, 10, 800, 350.0, FALSE, 'Disponible desde noviembre', '2019-11-15'),
('PA-005', 'Pan Integral Sin Gluten', 'Panes', 4590, 2250.0, 8, 6, 600, NULL, TRUE, NULL, '2023-03-01'),
('BE-001', 'Café Americano', 'Bebidas', 1990, 520.0, 200, 50, 0, 5.0, TRUE, 'Vaso de 350 cc', '2018-11-02'),
('BE-002', 'Té de Maqui', 'Bebidas', 1590, 410.0, 150, 50, 0, NULL, TRUE, 'Infusión de maqui', '2022-08-20'),
('BE-003', 'Mote con Huesillo', 'Bebidas', 2490, 890.0, 30, 20, 0, 180.0, TRUE, 'Solo temporada de verano', '2020-12-01'),
('BE-004', 'Jugo Natural de Frutilla', 'Bebidas', 2290, 780.0, 0, 10, 0, 120.4, TRUE, NULL, '2021-01-10');

-- Empleados
INSERT INTO t_empleado
(rut, nombre, apellido, cargo, sucursal, sueldo, bono, fecha_ingreso, hora_entrada, email, celular, activo)
VALUES
('12.456.789-5', 'Camila', 'Huenchumán', 'Administrador', 'Temuco Centro', 1450000, 150000.0, '2016-03-01', '07:30:00', 'camila.h@dulcearaucania.cl', '+56912345678', TRUE),
('15.234.876-K', 'Matías', 'Sepúlveda', 'Pastelero', 'Temuco Centro', 980000, 60000.0, '2018-07-16', '06:00:00', 'matias.s@dulcearaucania.cl', '+56923456789', TRUE),
('17.890.123-4', 'Valentina', 'Ñancupil', 'Pastelero', 'Temuco Centro', 920000, NULL, '2021-02-01', '06:00:00', NULL, '+56934567890', TRUE),
('18.345.678-2', 'Joaquín', 'Lagos', 'Vendedor', 'Temuco Centro', 620000, 35000.0, '2022-09-05', '08:30:00', 'joaquin.l@dulcearaucania.cl', NULL, TRUE),
('19.567.234-1', 'Fernanda', 'Riquelme', 'Cajero', 'Temuco Centro', 590000, NULL, '2024-04-15', '08:30:00', NULL, NULL, TRUE),
('16.789.345-7', 'Diego', 'Painemal', 'Panadero', 'Temuco Centro', 850000, 40000.0, '2019-05-20', '05:00:00', 'diego.p@dulcearaucania.cl', '+56945678901', TRUE),
('14.123.987-6', 'Patricia', 'Cárcamo', 'Administrador', 'Padre Las Casas', 1380000, 120000.0, '2017-08-01', '07:30:00', 'patricia.c@dulcearaucania.cl', '+56956789012', TRUE),
('18.901.234-3', 'Ignacio', 'Millán', 'Vendedor', 'Padre Las Casas', 610000, NULL, '2023-01-09', '09:00:00', NULL, '+56967890123', TRUE),
('20.123.456-8', 'Antonia', 'Curihual', 'Vendedor', 'Padre Las Casas', 600000, 25000.0, '2025-03-03', '09:00:00', 'antonia.c@dulcearaucania.cl', NULL, TRUE),
('16.456.123-9', 'Rodrigo', 'Fuentealba', 'Panadero', 'Padre Las Casas', 870000, NULL, '2015-10-12', '05:00:00', NULL, '+56978901234', TRUE),
('19.876.543-0', 'Catalina', 'Toledo', 'Repartidor', 'Padre Las Casas', 560000, NULL, '2024-11-18', '10:00:00', NULL, '+56989012345', FALSE),
('13.987.654-3', 'Héctor', 'Quilaqueo', 'Administrador', 'Labranza', 1320000, NULL, '2020-01-06', '07:30:00', 'hector.q@dulcearaucania.cl', '+56990123456', TRUE),
('17.345.987-1', 'Daniela', 'Vergara', 'Pastelero', 'Labranza', 940000, 50000.0, '2019-12-02', '06:00:00', 'daniela.v@dulcearaucania.cl', '+56911223344', TRUE),
('19.234.567-6', 'Benjamín', 'Ancalaf', 'Vendedor', 'Labranza', 615000, NULL, '2023-06-19', '08:30:00', NULL, '+56922334455', TRUE),
('20.456.789-2', 'Josefa', 'Mella', 'Cajero', 'Labranza', 585000, 20000.0, '2025-08-04', '08:30:00', 'josefa.m@dulcearaucania.cl', NULL, TRUE),
('18.678.901-5', 'Tomás', 'Cayuqueo', 'Repartidor', 'Labranza', 570000, NULL, '2022-03-14', '10:00:00', NULL, '+56933445566', TRUE);

-- Clientes
INSERT INTO t_cliente
(nombre, comuna, email, celular, telefono_fijo, anio_registro, preferencias, total_compras)
VALUES
('Andrea Catrileo', 'Temuco', 'andrea.catrileo@gmail.com', '+56944556677', '452211223', 2019, 'Sin azúcar', 1250000),
('Luis Henríquez', 'Padre Las Casas', NULL, '+56955667788', NULL, 2020, NULL, 380000),
('Marcela Soto', 'Temuco', 'marcela.soto@hotmail.com', NULL, '452334455', 2021, 'Sin gluten,Sin lactosa', 640000),
('Jorge Llancaqueo', 'Labranza', NULL, NULL, '452445566', 2022, NULL, 95000),
('Rosa Mardones', 'Temuco', NULL, NULL, NULL, 2023, NULL, NULL),
('Cristián Pino', 'Vilcún', 'cpino@yahoo.com', '+56966778899', NULL, 2019, 'Vegano', 1830000),
('Gabriela Neira', 'Temuco', NULL, '+56977889900', NULL, 2024, 'Sin azúcar,Vegano', 15000),
('Felipe Inostroza', 'Padre Las Casas', 'finostroza@gmail.com', NULL, NULL, 2020, NULL, 520000),
('Carolina Alarcón', 'Labranza', NULL, NULL, NULL, 2025, 'Sin gluten', NULL),
('Sergio Manquel', 'Temuco', 's.manquel@outlook.com', '+56988990011', '452556677', 2018, NULL, 2450000),
('Paula Bustos', 'Freire', NULL, '+56999001122', NULL, 2021, 'Sin lactosa', 210000),
('Ricardo Leiva', 'Temuco', NULL, NULL, '452667788', 2022, NULL, 730000),
('Isidora Calfuqueo', 'Labranza', 'isidora.c@gmail.com', NULL, NULL, 2023, 'Sin azúcar', 48000),
('Manuel Torres', 'Vilcún', NULL, NULL, NULL, 2024, NULL, 0),
('Elena Paillán', 'Temuco', 'elena.paillan@gmail.com', '+56910203040', NULL, 2019, 'Vegano,Sin gluten', 990000),
('Hugo Carrasco', 'Padre Las Casas', NULL, '+56920304050', '452778899', 2025, NULL, 125000);

-- Pedidos por encargo
INSERT INTO t_pedido
(codigo_transaccion, cliente, sucursal, fecha_pedido, fecha_entrega, total, descuento, medio_pago, estado, id_vendedor)
VALUES
(202609007950, 'Andrea Catrileo', 'Temuco Centro', '2026-09-02 10:15:00', '2026-09-04', 45980, 10.0, 'Transferencia', 'Entregado', 4),
(202609015962, 'Sergio Manquel', 'Temuco Centro', '2026-09-03 17:40:00', '2026-09-03', 21990, NULL, 'Crédito', 'Entregado', 4),
(202609024036, 'Luis Henríquez', 'Padre Las Casas', '2026-09-05 11:05:00', '2026-09-07', 16990, 0.0, 'Efectivo', 'Entregado', 8),
(202609032172, 'Cristián Pino', 'Labranza', '2026-09-08 09:30:00', '2026-09-12', 74970, 15.0, 'Transferencia', 'Entregado', 14),
(202609040370, 'Marcela Soto', 'Temuco Centro', '2026-09-10 16:20:00', '2026-09-11', 24990, 5.0, 'Débito', 'Entregado', 5),
(202609048630, 'Jorge Llancaqueo', 'Labranza', '2026-09-11 12:00:00', NULL, 9990, NULL, 'Efectivo', 'Anulado', 14),
(202609056952, 'Felipe Inostroza', 'Padre Las Casas', '2026-09-15 18:10:00', '2026-09-18', 38980, 0.0, 'Crédito', 'Entregado', 9),
(202609065336, 'Elena Paillán', 'Temuco Centro', '2026-09-17 09:45:00', '2026-09-17', 49980, 10.0, 'Débito', 'Entregado', 4),
(202609073782, 'Andrea Catrileo', 'Temuco Centro', '2026-09-22 15:30:00', '2026-09-25', 18990, NULL, 'Crédito', 'Entregado', 5),
(202609082290, 'Ricardo Leiva', 'Temuco Centro', '2026-09-28 13:10:00', '2026-10-02', 65970, 12.5, 'Transferencia', 'Entregado', 4),
(202609090860, 'Paula Bustos', 'Padre Las Casas', '2026-10-01 10:00:00', '2026-10-01', 8490, NULL, 'Efectivo', 'Entregado', 8),
(202609099492, 'Sergio Manquel', 'Temuco Centro', '2026-10-04 11:20:00', '2026-10-06', 43980, 10.0, 'Crédito', 'Entregado', 4),
(202609108186, 'Hugo Carrasco', 'Padre Las Casas', '2026-10-07 17:00:00', NULL, 15990, NULL, 'Débito', 'Anulado', 9),
(202609116942, 'Cristián Pino', 'Labranza', '2026-10-09 08:50:00', '2026-10-10', 22990, 5.0, 'Transferencia', 'Entregado', 14),
(202609125760, 'Isidora Calfuqueo', 'Labranza', '2026-10-12 16:35:00', '2026-10-15', 11960, NULL, 'Efectivo', 'Entregado', 15),
(202609134640, 'Marcela Soto', 'Temuco Centro', '2026-10-15 12:25:00', '2026-10-19', 29980, 0.0, 'Débito', 'Entregado', 5),
(202609143582, 'Elena Paillán', 'Temuco Centro', '2026-10-20 10:40:00', '2026-10-21', 24990, 10.0, 'Transferencia', 'Entregado', 4),
(202609152586, 'Luis Henríquez', 'Padre Las Casas', '2026-10-23 14:15:00', '2026-10-26', 31980, NULL, 'Crédito', 'Entregado', 8),
(202609161652, 'Gabriela Neira', 'Temuco Centro', '2026-10-27 09:05:00', NULL, 15000, NULL, 'Efectivo', 'Anulado', 5),
(202609170780, 'Ricardo Leiva', 'Temuco Centro', '2026-10-30 18:30:00', '2026-11-03', 54970, 15.0, 'Crédito', 'Entregado', 4),
(202609179970, 'Felipe Inostroza', 'Padre Las Casas', '2026-11-02 11:45:00', '2026-11-04', 21990, NULL, 'Débito', 'Entregado', 9),
(202609189222, 'Andrea Catrileo', 'Temuco Centro', '2026-11-05 10:10:00', '2026-11-06', 37980, 10.0, 'Transferencia', 'Entregado', 4),
(202609198536, 'Cristián Pino', 'Labranza', '2026-11-09 15:55:00', '2026-11-14', 89960, 20.0, 'Transferencia', 'Entregado', 14),
(202609207912, 'Hugo Carrasco', 'Padre Las Casas', '2026-11-12 12:30:00', '2026-11-13', 9490, NULL, 'Efectivo', 'Entregado', 9),
(202609217350, 'Sergio Manquel', 'Temuco Centro', '2026-11-16 17:20:00', '2026-11-20', 68970, 12.5, 'Crédito', 'Entregado', 5),
(202609226850, 'Jorge Llancaqueo', 'Labranza', '2026-11-18 09:15:00', '2026-11-19', 13980, NULL, 'Débito', 'Entregado', 15),
(202609236412, 'Elena Paillán', 'Temuco Centro', '2026-11-21 11:00:00', NULL, 47980, 10.0, 'Transferencia', 'Pendiente', 4),
(202609246036, 'Paula Bustos', 'Padre Las Casas', '2026-11-23 16:45:00', NULL, 20980, NULL, 'Crédito', 'Pendiente', 8),
(202609255722, 'Cristián Pino', 'Labranza', '2026-11-25 10:20:00', NULL, 45980, 15.0, 'Transferencia', 'Pendiente', 14),
(202609265470, 'Marcela Soto', 'Temuco Centro', '2026-11-26 13:35:00', NULL, 24990, 5.0, 'Débito', 'Pendiente', 5);

-- Ventas de mostrador (agosto a noviembre de 2026)
INSERT INTO t_venta
(fecha, sucursal, producto, categoria, cantidad, precio_unitario, id_vendedor)
VALUES
('2026-08-03', 'Temuco Centro', 'Kuchen de Manzana', 'Kuchenes', 1, 8490, 4),
('2026-08-04', 'Temuco Centro', 'Galletas de Mantequilla Sin Gluten', 'Galletas', 2, 2990, 4),
('2026-08-05', 'Padre Las Casas', 'Kuchen de Frambuesa', 'Kuchenes', 1, 9490, 8),
('2026-08-05', 'Labranza', 'Galletas de Mantequilla Sin Gluten', 'Galletas', 1, 2990, 14),
('2026-08-07', 'Padre Las Casas', 'Café Americano', 'Bebidas', 1, 1990, 9),
('2026-08-08', 'Padre Las Casas', 'Alfajor de Manjar', 'Galletas', 5, 990, 8),
('2026-08-09', 'Temuco Centro', 'Torta Mil Hojas', 'Tortas', 1, 21990, 4),
('2026-08-09', 'Temuco Centro', 'Alfajor de Manjar', 'Galletas', 5, 990, 4),
('2026-08-10', 'Temuco Centro', 'Café Americano', 'Bebidas', 1, 1990, 4),
('2026-08-13', 'Labranza', 'Kuchen de Manzana', 'Kuchenes', 1, 8490, 14),
('2026-08-14', 'Temuco Centro', 'Marraqueta (kg)', 'Panes', 4, 2190, 5),
('2026-08-14', 'Temuco Centro', 'Té de Maqui', 'Bebidas', 1, 1590, 5),
('2026-08-16', 'Padre Las Casas', 'Calzones Rotos (bolsa)', 'Galletas', 3, 2490, 8),
('2026-08-17', 'Labranza', 'Kuchen de Manzana', 'Kuchenes', 1, 8490, 14),
('2026-08-17', 'Temuco Centro', 'Galletón de Avena', 'Galletas', 4, 1290, 5),
('2026-08-20', 'Padre Las Casas', 'Calzones Rotos (bolsa)', 'Galletas', 3, 2490, 9),
('2026-08-21', 'Labranza', 'Alfajor de Manjar', 'Galletas', 4, 990, 14),
('2026-08-29', 'Padre Las Casas', 'Calzones Rotos (bolsa)', 'Galletas', 2, 2490, 8),
('2026-08-29', 'Temuco Centro', 'Té de Maqui', 'Bebidas', 2, 1590, 4),
('2026-09-01', 'Labranza', 'Marraqueta (kg)', 'Panes', 3, 2190, 14),
('2026-09-02', 'Labranza', 'Kuchen de Manzana', 'Kuchenes', 2, 8490, 15),
('2026-09-02', 'Temuco Centro', 'Alfajor de Manjar', 'Galletas', 6, 990, 5),
('2026-09-05', 'Temuco Centro', 'Café Americano', 'Bebidas', 2, 1990, 4),
('2026-09-08', 'Temuco Centro', 'Té de Maqui', 'Bebidas', 3, 1590, 5),
('2026-09-09', 'Temuco Centro', 'Torta Selva Negra', 'Tortas', 1, 18990, 5),
('2026-09-17', 'Labranza', 'Marraqueta (kg)', 'Panes', 3, 2190, 15),
('2026-09-22', 'Temuco Centro', 'Café Americano', 'Bebidas', 1, 1990, 5),
('2026-09-23', 'Labranza', 'Pan Amasado', 'Panes', 6, 450, 14),
('2026-10-01', 'Temuco Centro', 'Kuchen de Murta', 'Kuchenes', 2, 9990, 5),
('2026-10-01', 'Temuco Centro', 'Marraqueta (kg)', 'Panes', 1, 2190, 4),
('2026-10-03', 'Padre Las Casas', 'Café Americano', 'Bebidas', 1, 1990, 9),
('2026-10-05', 'Temuco Centro', 'Marraqueta (kg)', 'Panes', 3, 2190, 5),
('2026-10-06', 'Padre Las Casas', 'Chilenito', 'Galletas', 2, 1190, 8),
('2026-10-06', 'Padre Las Casas', 'Café Americano', 'Bebidas', 4, 1990, 8),
('2026-10-07', 'Labranza', 'Marraqueta (kg)', 'Panes', 4, 2190, 14),
('2026-10-11', 'Temuco Centro', 'Hallulla (kg)', 'Panes', 1, 2090, 4),
('2026-10-12', 'Labranza', 'Té de Maqui', 'Bebidas', 1, 1590, 14),
('2026-10-14', 'Temuco Centro', 'Alfajor de Manjar', 'Galletas', 7, 990, 4),
('2026-10-15', 'Temuco Centro', 'Marraqueta (kg)', 'Panes', 3, 2190, 5),
('2026-10-17', 'Labranza', 'Hallulla (kg)', 'Panes', 2, 2090, 14),
('2026-10-17', 'Padre Las Casas', 'Kuchen de Manzana', 'Kuchenes', 2, 8490, 9),
('2026-10-19', 'Labranza', 'Kuchen de Murta', 'Kuchenes', 1, 9990, 14),
('2026-10-19', 'Temuco Centro', 'Alfajor de Manjar', 'Galletas', 8, 990, 5),
('2026-10-21', 'Temuco Centro', 'Pan Amasado', 'Panes', 10, 450, 4),
('2026-10-21', 'Labranza', 'Té de Maqui', 'Bebidas', 2, 1590, 15),
('2026-10-22', 'Labranza', 'Calzones Rotos (bolsa)', 'Galletas', 3, 2490, 15),
('2026-10-22', 'Temuco Centro', 'Pan Amasado', 'Panes', 10, 450, 5),
('2026-10-24', 'Padre Las Casas', 'Marraqueta (kg)', 'Panes', 1, 2190, 8),
('2026-10-26', 'Padre Las Casas', 'Torta Selva Negra', 'Tortas', 1, 18990, 9),
('2026-10-27', 'Temuco Centro', 'Kuchen de Murta', 'Kuchenes', 1, 9990, 5),
('2026-10-28', 'Temuco Centro', 'Hallulla (kg)', 'Panes', 1, 2090, 5),
('2026-11-02', 'Padre Las Casas', 'Alfajor de Manjar', 'Galletas', 3, 990, 9),
('2026-11-03', 'Padre Las Casas', 'Pan de Pascua', 'Panes', 3, 6990, 9),
('2026-11-04', 'Labranza', 'Té de Maqui', 'Bebidas', 2, 1590, 14),
('2026-11-04', 'Labranza', 'Kuchen de Murta', 'Kuchenes', 1, 9990, 15),
('2026-11-08', 'Temuco Centro', 'Pan de Pascua', 'Panes', 2, 6990, 4),
('2026-11-09', 'Padre Las Casas', 'Torta Tres Leches', 'Tortas', 1, 16990, 8),
('2026-11-09', 'Temuco Centro', 'Pan Amasado', 'Panes', 4, 450, 4),
('2026-11-09', 'Temuco Centro', 'Café Americano', 'Bebidas', 4, 1990, 5),
('2026-11-10', 'Temuco Centro', 'Hallulla (kg)', 'Panes', 2, 2090, 5),
('2026-11-12', 'Temuco Centro', 'Alfajor de Manjar', 'Galletas', 5, 990, 4),
('2026-11-12', 'Labranza', 'Galletón de Avena', 'Galletas', 3, 1290, 15),
('2026-11-15', 'Padre Las Casas', 'Pan de Pascua', 'Panes', 3, 6990, 8),
('2026-11-17', 'Padre Las Casas', 'Chilenito', 'Galletas', 3, 1190, 8),
('2026-11-19', 'Temuco Centro', 'Calzones Rotos (bolsa)', 'Galletas', 1, 2490, 4),
('2026-11-19', 'Temuco Centro', 'Torta Mil Hojas', 'Tortas', 1, 21990, 4),
('2026-11-20', 'Temuco Centro', 'Kuchen de Manzana', 'Kuchenes', 2, 8490, 5),
('2026-11-20', 'Padre Las Casas', 'Torta Tres Leches', 'Tortas', 1, 16990, 9),
('2026-11-21', 'Labranza', 'Hallulla (kg)', 'Panes', 3, 2090, 15),
('2026-11-21', 'Labranza', 'Kuchen de Manzana', 'Kuchenes', 2, 8490, 15),
('2026-11-21', 'Temuco Centro', 'Té de Maqui', 'Bebidas', 2, 1590, 4),
('2026-11-22', 'Labranza', 'Calzones Rotos (bolsa)', 'Galletas', 2, 2490, 14);

-- Insumos importados (todas las columnas *_txt son texto)
INSERT INTO t_insumo_importado
(codigo_txt, insumo, proveedor, cantidad_txt, precio_txt, fecha_recepcion_txt, vencimiento_txt, temperatura_txt, lote_txt)
VALUES
('00125', 'Harina sin polvos 25 kg', 'Molino Cautín', '12', '18990.50', '2026-07-28 08:40:00', '2027-01-31', '20', '0042'),
('00087', 'Azúcar flor 1 kg', 'Distribuidora Sur', '100', '1450.00', '2026-08-03 10:15:00', '2027-08-03', '20', '0107'),
('00310', 'Crema de leche 1 L', 'Lácteos Malleco', '24', '3890.90', '2026-08-14 09:05:00', '2026-09-10', '4', '0009'),
('00042', 'Manjar 5 kg', 'Lácteos Malleco', '8', '15990.00', '2026-08-14 09:20:00', '2026-12-14', '8', '0230'),
('00500', 'Mantequilla 10 kg', 'Lácteos Malleco', '5', '62990.00', '2026-08-21 07:55:00', '2026-11-21', '4', '0015'),
('00733', 'Murta congelada 2 kg', 'Frutos del Sur', '15', '8990.00', '2026-09-02 11:30:00', '2027-03-02', '-18.5', '1201'),
('00734', 'Frambuesa congelada 2 kg', 'Frutos del Sur', '20', '7490.00', '2026-09-02 11:45:00', '2027-03-02', '-18.0', '1202'),
('00090', 'Huevos bandeja 180 un', 'Avícola Lautaro', '30', '32500.00', '2026-09-09 06:50:00', '2026-10-07', '8', '0077'),
('00211', 'Chocolate cobertura 5 kg', 'Distribuidora Sur', '6', '41990.00', '2026-09-18 14:10:00', '2027-09-18', '18', '0310'),
('00876', 'Nueces mariposa 1 kg', 'Frutos del Sur', '9', '12990.00', '2026-10-05 10:00:00', '2027-04-05', '15', '0451'),
('00125', 'Harina sin polvos 25 kg', 'Molino Cautín', '40', '18490.00', '2026-10-12 08:30:00', '2027-04-12', '20', '0043'),
('00655', 'Pulpa de lúcuma 1 kg', 'Frutos del Sur', '18', '6990.50', '2026-10-20 12:20:00', '2027-04-20', '-20', '1300'),
('00310', 'Crema de leche 1 L', 'Lácteos Malleco', '36', '3790.00', '2026-11-04 09:00:00', '2026-12-02', '4', '0010'),
('00099', 'Levadura fresca 500 g', 'Distribuidora Sur', '50', '1290.00', '2026-11-10 07:40:00', '2026-12-10', '5', '0505'),
('00733', 'Murta congelada 2 kg', 'Frutos del Sur', '3', '9290.00', '2026-11-17 11:15:00', '2027-05-17', '-18.5', '1305');

-- ============================================================
-- Agrupamiento_Guia.sql
-- 3.3 - Funciones de grupo, GROUP BY y HAVING
-- Base de datos: dulce_araucania
-- ============================================================
USE dulce_araucania;

-- Ejercicio 1
SELECT categoria, COUNT(*) AS cantidad_productos
FROM t_producto
GROUP BY categoria;

-- Ejercicio 2
SELECT categoria,
       SUM(stock) AS stock_total,
       ROUND(AVG(precio)) AS precio_promedio
FROM t_producto
GROUP BY categoria
ORDER BY precio_promedio DESC;

-- Ejercicio 3
SELECT sucursal,
       COUNT(*) AS empleados,
       COUNT(bono) AS con_bono,
       SUM(sueldo) AS total_sueldos,
       SUM(bono) AS total_bonos
FROM t_empleado
WHERE activo = TRUE
GROUP BY sucursal;

-- Ejercicio 4
SELECT cargo,
       MIN(sueldo) AS sueldo_minimo,
       MAX(sueldo) AS sueldo_maximo,
       ROUND(AVG(sueldo)) AS sueldo_promedio
FROM t_empleado
GROUP BY cargo
ORDER BY sueldo_promedio DESC;

-- Ejercicio 5
SELECT producto,
       SUM(cantidad) AS unidades,
       SUM(cantidad * precio_unitario) AS ingreso
FROM t_venta
GROUP BY producto
ORDER BY ingreso DESC;

-- Ejercicio 6
SELECT sucursal,
       SUM(cantidad * precio_unitario) AS ingreso_tortas
FROM t_venta
WHERE categoria = 'Tortas'
GROUP BY sucursal;

-- Ejercicio 7
SELECT producto, SUM(cantidad) AS unidades
FROM t_venta
GROUP BY producto
HAVING SUM(cantidad) > 10
ORDER BY unidades DESC;

-- Ejercicio 8
SELECT medio_pago,
       COUNT(*) AS pedidos,
       SUM(total) AS monto_total
FROM t_pedido
WHERE estado <> 'Anulado'
GROUP BY medio_pago
HAVING SUM(total) > 200000;

-- Ejercicio 9
SELECT cliente,
       COUNT(*) AS pedidos,
       MIN(fecha_pedido) AS primer_pedido,
       MAX(fecha_pedido) AS ultimo_pedido
FROM t_pedido
GROUP BY cliente
HAVING COUNT(*) >= 3;

-- Ejercicio 10
SELECT sucursal,
       categoria,
       COUNT(*) AS ventas,
       SUM(cantidad) AS unidades
FROM t_venta
GROUP BY sucursal, categoria
ORDER BY sucursal, unidades DESC;

-- Ejercicio 11
SELECT YEAR(fecha) AS anio,
       MONTH(fecha) AS mes,
       SUM(cantidad * precio_unitario) AS ingreso
FROM t_venta
GROUP BY YEAR(fecha), MONTH(fecha)
HAVING SUM(cantidad * precio_unitario) > 100000
ORDER BY anio, mes;

-- Ejercicio 12
SELECT sucursal,
       COUNT(*) AS total_pedidos,
       SUM(IF(estado = 'Entregado', 1, 0)) AS entregados,
       SUM(CASE WHEN estado = 'Anulado' THEN 1 ELSE 0 END) AS anulados,
       SUM(IF(estado = 'Entregado', total, 0)) AS recaudado
FROM t_pedido
GROUP BY sucursal
HAVING COUNT(*) >= 8
ORDER BY recaudado DESC;