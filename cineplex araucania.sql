-- -------------------------------------------------------------------------------
-- Asignatura : Bases de Datos Estructuradas
-- Profesor : Patricio Briones Bonvallet
-- Inacap : Sede Temuco
-- Script de ambiente : Cine Araucania
-- Motor : MySQL 8
-- Las tablas están construidas con fines didácticos (no optimizadas técnicamente)
-- Todos los datos son ficticios y solo con fines académicos
-- -------------------------------------------------------------------------------

DROP DATABASE IF EXISTS cine_araucania;
CREATE DATABASE cine_araucania CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE cine_araucania;

-- ---------------------------------------------------------------------
-- t_pelicula : catálogo de películas
-- ---------------------------------------------------------------------
CREATE TABLE t_pelicula (
  id                 SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  codigo             CHAR(6)       NOT NULL UNIQUE,
  titulo             VARCHAR(60)   NOT NULL,
  genero             ENUM('Acción','Animación','Comedia','Drama','Terror','Ciencia ficción') NOT NULL,
  clasificacion      ENUM('TE','TE+7','14','18') NOT NULL,
  duracion_min       SMALLINT UNSIGNED NOT NULL,
  pais               VARCHAR(30)   NOT NULL,
  fecha_estreno      DATE          NOT NULL,
  fecha_salida       DATE          NULL,      -- NULL: sigue en cartelera
  costo_licencia     INT UNSIGNED  NOT NULL,
  nota_publico       DECIMAL(3,1)  NULL,      -- escala 1.0 a 10.0
  nota_critica       DECIMAL(3,1)  NULL       -- escala 1.0 a 10.0
);

-- ---------------------------------------------------------------------
-- t_funcion : funciones programadas en noviembre de 2026
-- ---------------------------------------------------------------------
CREATE TABLE t_funcion (
  id                 INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  pelicula           VARCHAR(60)   NOT NULL,
  sala               TINYINT UNSIGNED NOT NULL,
  tipo_sala          ENUM('Normal','3D','Premium') NOT NULL,
  idioma             ENUM('Doblada','Subtitulada') NOT NULL,
  fecha              DATE          NOT NULL,
  hora               TIME          NOT NULL,
  capacidad          SMALLINT UNSIGNED NOT NULL,
  asistentes         SMALLINT UNSIGNED NOT NULL,
  recaudacion        INT UNSIGNED  NOT NULL,
  estado             ENUM('Realizada','Cancelada') NOT NULL
);

-- ---------------------------------------------------------------------
-- t_entrada : compras de entradas (septiembre a noviembre de 2026)
-- ---------------------------------------------------------------------
CREATE TABLE t_entrada (
  id                 INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  fecha_compra       DATETIME      NOT NULL,
  pelicula           VARCHAR(60)   NOT NULL,
  tipo_entrada       ENUM('General','Estudiante','Adulto mayor','Niño') NOT NULL,
  canal              ENUM('Boletería','Web','App','Tótem') NOT NULL,
  cantidad           TINYINT UNSIGNED NOT NULL,
  precio_unitario    INT UNSIGNED  NOT NULL,
  descuento          DECIMAL(5,2)  NULL,      -- porcentaje; NULL o 0.00 = sin descuento
  medio_pago         ENUM('Efectivo','Débito','Crédito','Puntos') NOT NULL,
  email              VARCHAR(100)  NULL,
  celular            VARCHAR(15)   NULL,
  estado             ENUM('Válida','Anulada') NOT NULL
);

-- ---------------------------------------------------------------------
-- t_confiteria : ventas de confitería (agosto a noviembre de 2026)
-- ---------------------------------------------------------------------
CREATE TABLE t_confiteria (
  id                 INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  fecha              DATE          NOT NULL,
  producto           VARCHAR(40)   NOT NULL,
  categoria          ENUM('Cabritas','Bebidas','Dulces','Combos') NOT NULL,
  tamano             ENUM('Chico','Mediano','Grande') NULL,   -- NULL: no aplica
  cantidad           SMALLINT UNSIGNED NOT NULL,
  precio_unitario    INT UNSIGNED  NOT NULL,
  costo_unitario     INT UNSIGNED  NOT NULL,
  medio_pago         ENUM('Efectivo','Débito','Crédito') NOT NULL
);

INSERT INTO t_pelicula
(codigo, titulo, genero, clasificacion, duracion_min, pais, fecha_estreno, fecha_salida, costo_licencia, nota_publico, nota_critica)
VALUES
('PE-001', 'El Último Faro del Sur', 'Drama', '14', 128, 'Chile', '2026-08-13', '2026-10-08', 3200000, 8.4, 8.9),
('PE-002', 'Galaxia Rota', 'Ciencia ficción', 'TE+7', 156, 'Estados Unidos', '2026-09-03', NULL, 9800000, 7.9, 6.8),
('PE-003', 'Pingüinos en Patines', 'Animación', 'TE', 92, 'Francia', '2026-09-17', NULL, 5400000, 8.1, NULL),
('PE-004', 'La Casa del Volcán', 'Terror', '18', 104, 'Argentina', '2026-10-01', NULL, 2900000, 6.2, 5.9),
('PE-005', 'Furia en la Carretera Austral', 'Acción', '14', 118, 'Chile', '2026-08-20', '2026-10-15', 4100000, 7.0, 6.1),
('PE-006', 'Mi Abuela es Influencer', 'Comedia', 'TE+7', 97, 'México', '2026-09-24', NULL, 2600000, 6.8, 5.2),
('PE-007', 'Protocolo Quimera', 'Acción', '14', 142, 'Estados Unidos', '2026-10-15', NULL, 11200000, 7.6, 7.1),
('PE-008', 'Ecos de Nahuelbuta', 'Drama', 'TE', 111, 'Chile', '2026-10-22', NULL, 1800000, NULL, 8.7),
('PE-009', 'El Robot que Quería Bailar', 'Animación', 'TE', 88, 'Corea del Sur', '2026-10-29', NULL, 4700000, 8.6, 7.8),
('PE-010', 'Noche sin Luna', 'Terror', '18', 99, 'España', '2026-09-10', '2026-11-05', 2400000, 5.4, NULL),
('PE-011', 'Órbita Cero', 'Ciencia ficción', '14', 163, 'Reino Unido', '2026-11-05', NULL, 8900000, 8.8, 8.2),
('PE-012', 'Vacaciones en Chiloé', 'Comedia', 'TE', 101, 'Chile', '2026-11-12', NULL, 1500000, NULL, NULL),
('PE-013', 'Asalto al Tren de Lata', 'Acción', '14', 109, 'Francia', '2026-11-19', NULL, 3600000, 6.5, 6.9),
('PE-014', 'Susurros en el Bosque', 'Terror', '14', 95, 'Chile', '2026-11-26', NULL, 1900000, NULL, NULL),
('PE-015', 'Cartas a Valparaíso', 'Drama', '14', 134, 'Chile', '2026-08-27', '2026-10-22', 2100000, 7.7, 8.3),
('PE-016', 'Dragones de Papel', 'Animación', 'TE', 104, 'Japón', '2026-11-19', NULL, 6100000, 9.1, NULL),
('PE-017', 'Ríe Ahora, Paga Después', 'Comedia', '14', 93, 'Argentina', '2026-08-06', '2026-09-24', 1700000, 5.9, 4.8),
('PE-018', 'Planeta Silencio', 'Ciencia ficción', 'TE+7', 121, 'Canadá', '2026-10-08', '2026-11-26', 5200000, 7.2, 7.5);

INSERT INTO t_funcion
(pelicula, sala, tipo_sala, idioma, fecha, hora, capacidad, asistentes, recaudacion, estado)
VALUES
('Protocolo Quimera', 1, 'Normal', 'Subtitulada', '2026-11-01', '21:45:00', 180, 165, 726000, 'Realizada'),
('La Casa del Volcán', 3, '3D', 'Subtitulada', '2026-11-01', '21:45:00', 160, 37, 219000, 'Realizada'),
('Protocolo Quimera', 4, '3D', 'Doblada', '2026-11-04', '15:30:00', 120, 69, 409500, 'Realizada'),
('Órbita Cero', 6, 'Premium', 'Subtitulada', '2026-11-05', '21:45:00', 48, 31, 268400, 'Realizada'),
('Noche sin Luna', 6, 'Premium', 'Doblada', '2026-11-05', '21:45:00', 48, 42, 370800, 'Realizada'),
('Pingüinos en Patines', 5, 'Premium', 'Doblada', '2026-11-06', '15:30:00', 60, 0, 0, 'Cancelada'),
('Ecos de Nahuelbuta', 3, '3D', 'Subtitulada', '2026-11-06', '16:45:00', 160, 135, 783000, 'Realizada'),
('Pingüinos en Patines', 6, 'Premium', 'Doblada', '2026-11-07', '19:15:00', 48, 2, 17800, 'Realizada'),
('La Casa del Volcán', 1, 'Normal', 'Doblada', '2026-11-08', '18:00:00', 180, 120, 495000, 'Realizada'),
('Órbita Cero', 3, '3D', 'Subtitulada', '2026-11-10', '19:15:00', 160, 147, 862500, 'Realizada'),
('El Robot que Quería Bailar', 4, '3D', 'Doblada', '2026-11-11', '15:30:00', 120, 67, 382500, 'Realizada'),
('Pingüinos en Patines', 5, 'Premium', 'Doblada', '2026-11-11', '15:30:00', 60, 56, 484900, 'Realizada'),
('Planeta Silencio', 4, '3D', 'Doblada', '2026-11-11', '21:45:00', 120, 103, 610500, 'Realizada'),
('Galaxia Rota', 2, 'Normal', 'Subtitulada', '2026-11-12', '20:30:00', 150, 125, 537000, 'Realizada'),
('Protocolo Quimera', 1, 'Normal', 'Doblada', '2026-11-14', '15:30:00', 180, 78, 324000, 'Realizada'),
('Protocolo Quimera', 5, 'Premium', 'Subtitulada', '2026-11-14', '22:30:00', 60, 0, 0, 'Cancelada'),
('Órbita Cero', 1, 'Normal', 'Subtitulada', '2026-11-15', '19:15:00', 180, 39, 166500, 'Realizada'),
('Vacaciones en Chiloé', 4, '3D', 'Subtitulada', '2026-11-15', '19:15:00', 120, 58, 337500, 'Realizada'),
('Protocolo Quimera', 2, 'Normal', 'Subtitulada', '2026-11-15', '22:30:00', 150, 21, 91500, 'Realizada'),
('La Casa del Volcán', 3, '3D', 'Subtitulada', '2026-11-17', '15:30:00', 160, 36, 211500, 'Realizada'),
('Galaxia Rota', 3, '3D', 'Doblada', '2026-11-18', '20:30:00', 160, 0, 0, 'Cancelada'),
('Galaxia Rota', 5, 'Premium', 'Doblada', '2026-11-21', '19:15:00', 60, 19, 169100, 'Realizada'),
('La Casa del Volcán', 5, 'Premium', 'Doblada', '2026-11-21', '22:30:00', 60, 13, 111200, 'Realizada'),
('Pingüinos en Patines', 3, '3D', 'Doblada', '2026-11-22', '18:00:00', 160, 82, 492000, 'Realizada'),
('Planeta Silencio', 5, 'Premium', 'Subtitulada', '2026-11-23', '15:30:00', 60, 14, 121600, 'Realizada'),
('Dragones de Papel', 1, 'Normal', 'Doblada', '2026-11-23', '18:00:00', 180, 116, 496500, 'Realizada'),
('Ecos de Nahuelbuta', 3, '3D', 'Subtitulada', '2026-11-23', '18:00:00', 160, 21, 120000, 'Realizada'),
('Pingüinos en Patines', 5, 'Premium', 'Doblada', '2026-11-23', '19:15:00', 60, 50, 443500, 'Realizada'),
('Asalto al Tren de Lata', 3, '3D', 'Doblada', '2026-11-24', '18:00:00', 160, 35, 201000, 'Realizada'),
('Vacaciones en Chiloé', 4, '3D', 'Doblada', '2026-11-24', '18:00:00', 120, 5, 28500, 'Realizada'),
('Asalto al Tren de Lata', 4, '3D', 'Doblada', '2026-11-25', '20:30:00', 120, 76, 453000, 'Realizada'),
('Planeta Silencio', 2, 'Normal', 'Doblada', '2026-11-26', '15:30:00', 150, 141, 601500, 'Realizada'),
('Órbita Cero', 2, 'Normal', 'Doblada', '2026-11-26', '16:45:00', 150, 135, 583500, 'Realizada'),
('Asalto al Tren de Lata', 3, '3D', 'Doblada', '2026-11-26', '18:00:00', 160, 126, 715500, 'Realizada'),
('Órbita Cero', 4, '3D', 'Subtitulada', '2026-11-26', '20:30:00', 120, 55, 313500, 'Realizada'),
('Asalto al Tren de Lata', 1, 'Normal', 'Doblada', '2026-11-27', '22:30:00', 180, 8, 33000, 'Realizada'),
('Galaxia Rota', 3, '3D', 'Subtitulada', '2026-11-27', '22:30:00', 160, 7, 40500, 'Realizada'),
('Dragones de Papel', 6, 'Premium', 'Doblada', '2026-11-28', '16:45:00', 48, 42, 372300, 'Realizada'),
('Dragones de Papel', 1, 'Normal', 'Doblada', '2026-11-29', '18:00:00', 180, 24, 102000, 'Realizada'),
('Dragones de Papel', 4, '3D', 'Doblada', '2026-11-30', '19:15:00', 120, 103, 613500, 'Realizada');

INSERT INTO t_entrada
(fecha_compra, pelicula, tipo_entrada, canal, cantidad, precio_unitario, descuento, medio_pago, email, celular, estado)
VALUES
('2026-09-12 21:52:00', 'Noche sin Luna', 'General', 'Tótem', 6, 5500, 0.0, 'Crédito', 'vorellana@inacapmail.cl', '+56951826385', 'Válida'),
('2026-09-15 19:12:00', 'Galaxia Rota', 'General', 'Tótem', 5, 5500, NULL, 'Puntos', 'dlagos@inacapmail.cl', NULL, 'Válida'),
('2026-09-20 18:33:00', 'Pingüinos en Patines', 'Niño', 'Boletería', 6, 3800, 20.0, 'Puntos', NULL, NULL, 'Válida'),
('2026-09-23 13:52:00', 'Galaxia Rota', 'Estudiante', 'Tótem', 1, 7400, 15.0, 'Débito', 'pmunoz@hotmail.com', NULL, 'Válida'),
('2026-09-25 20:05:00', 'Pingüinos en Patines', 'General', 'Web', 4, 7000, NULL, 'Crédito', NULL, '+56993933242', 'Anulada'),
('2026-10-02 17:52:00', 'Noche sin Luna', 'Adulto mayor', 'Tótem', 1, 3500, 0.0, 'Débito', 'pmunoz@inacapmail.cl', NULL, 'Válida'),
('2026-10-15 18:05:00', 'Noche sin Luna', 'General', 'App', 2, 5500, 0.0, 'Débito', 'jcatrileo@inacapmail.cl', NULL, 'Válida'),
('2026-10-16 16:12:00', 'Pingüinos en Patines', 'Niño', 'Boletería', 4, 5300, 20.0, 'Crédito', NULL, '+56965088539', 'Válida'),
('2026-10-16 17:18:00', 'Protocolo Quimera', 'General', 'App', 1, 5500, 10.0, 'Puntos', 'ksoto@inacapmail.cl', '+56972903586', 'Válida'),
('2026-10-17 15:18:00', 'Protocolo Quimera', 'Estudiante', 'Boletería', 5, 5500, 0.0, 'Crédito', NULL, NULL, 'Válida'),
('2026-10-17 17:05:00', 'Galaxia Rota', 'General', 'App', 6, 5500, 20.0, 'Puntos', 'ksoto@inacapmail.cl', '+56928614268', 'Anulada'),
('2026-10-21 16:41:00', 'La Casa del Volcán', 'General', 'App', 3, 8900, 15.0, 'Débito', 'pmunoz@inacapmail.cl', '+56956781129', 'Válida'),
('2026-10-21 21:52:00', 'Pingüinos en Patines', 'Niño', 'Web', 1, 5300, 15.0, 'Débito', 'rnecul@inacapmail.cl', NULL, 'Válida'),
('2026-10-25 19:00:00', 'Protocolo Quimera', 'General', 'Boletería', 6, 5500, 20.0, 'Crédito', NULL, '+56972676586', 'Válida'),
('2026-10-28 12:00:00', 'Mi Abuela es Influencer', 'Niño', 'Web', 2, 3800, 10.0, 'Débito', 'dlagos@gmail.com', '+56958239104', 'Válida'),
('2026-10-28 14:58:00', 'Protocolo Quimera', 'Estudiante', 'App', 5, 4000, 10.0, 'Crédito', NULL, '+56991391101', 'Válida'),
('2026-10-29 12:58:00', 'Pingüinos en Patines', 'Niño', 'Tótem', 2, 3800, 0.0, 'Débito', 'mjara@gmail.com', '+56993056510', 'Válida'),
('2026-10-29 14:52:00', 'El Robot que Quería Bailar', 'Niño', 'Boletería', 2, 5300, NULL, 'Débito', NULL, '+56959584636', 'Anulada'),
('2026-10-29 17:47:00', 'Planeta Silencio', 'Estudiante', 'App', 1, 5500, 15.0, 'Puntos', 'bsandoval@hotmail.com', '+56960013396', 'Válida'),
('2026-10-29 19:24:00', 'La Casa del Volcán', 'General', 'App', 1, 7000, NULL, 'Crédito', 'nquilaqueo@inacapmail.cl', '+56981789402', 'Válida'),
('2026-10-31 15:18:00', 'Pingüinos en Patines', 'Niño', 'App', 2, 5300, 20.0, 'Crédito', 'vorellana@gmail.com', NULL, 'Válida'),
('2026-11-02 20:24:00', 'El Robot que Quería Bailar', 'Niño', 'Boletería', 2, 3800, NULL, 'Débito', NULL, '+56919815488', 'Válida'),
('2026-11-03 19:24:00', 'Ecos de Nahuelbuta', 'General', 'Web', 5, 5500, 10.0, 'Crédito', NULL, '+56921302114', 'Válida'),
('2026-11-03 20:00:00', 'Galaxia Rota', 'Estudiante', 'Tótem', 3, 7400, NULL, 'Débito', 'ksoto@inacapmail.cl', NULL, 'Válida'),
('2026-11-04 15:41:00', 'Protocolo Quimera', 'General', 'App', 2, 5500, 25.0, 'Débito', 'bsandoval@hotmail.com', NULL, 'Válida'),
('2026-11-05 11:41:00', 'La Casa del Volcán', 'Estudiante', 'App', 2, 7400, NULL, 'Crédito', 'vorellana@inacapmail.cl', NULL, 'Válida'),
('2026-11-06 16:52:00', 'El Robot que Quería Bailar', 'Niño', 'Boletería', 2, 3800, 15.0, 'Puntos', 'imarileo@gmail.com', '+56950352315', 'Válida'),
('2026-11-08 13:41:00', 'La Casa del Volcán', 'General', 'Boletería', 5, 8900, 20.0, 'Crédito', 'ksoto@gmail.com', NULL, 'Válida'),
('2026-11-08 15:52:00', 'La Casa del Volcán', 'Estudiante', 'Tótem', 2, 4000, NULL, 'Puntos', 'mjara@inacapmail.cl', NULL, 'Válida'),
('2026-11-08 20:58:00', 'El Robot que Quería Bailar', 'Niño', 'App', 2, 5300, 15.0, 'Débito', 'ahuenchullan@gmail.com', NULL, 'Válida'),
('2026-11-09 12:47:00', 'El Robot que Quería Bailar', 'Niño', 'Boletería', 5, 3800, 25.0, 'Crédito', NULL, '+56966779946', 'Válida'),
('2026-11-09 12:58:00', 'Galaxia Rota', 'General', 'Boletería', 2, 7000, 0.0, 'Crédito', NULL, '+56932328494', 'Válida'),
('2026-11-09 19:58:00', 'Planeta Silencio', 'General', 'Tótem', 4, 5500, NULL, 'Crédito', 'bsandoval@inacapmail.cl', NULL, 'Válida'),
('2026-11-10 21:05:00', 'Mi Abuela es Influencer', 'General', 'Boletería', 1, 5500, 0.0, 'Crédito', NULL, NULL, 'Válida'),
('2026-11-11 16:05:00', 'El Robot que Quería Bailar', 'Estudiante', 'Web', 1, 4000, 15.0, 'Crédito', 'cvaldes@gmail.com', '+56980426917', 'Válida'),
('2026-11-12 17:58:00', 'Planeta Silencio', 'General', 'Web', 4, 7000, 10.0, 'Crédito', 'ahuenchullan@inacapmail.cl', '+56936224842', 'Válida'),
('2026-11-12 19:47:00', 'Órbita Cero', 'General', 'Tótem', 1, 5500, 10.0, 'Puntos', 'ksoto@inacapmail.cl', '+56935592325', 'Válida'),
('2026-11-13 17:05:00', 'Vacaciones en Chiloé', 'General', 'Web', 1, 5500, 15.0, 'Débito', 'bsandoval@inacapmail.cl', NULL, 'Válida'),
('2026-11-15 15:33:00', 'Pingüinos en Patines', 'Niño', 'Tótem', 2, 3800, 20.0, 'Débito', 'mjara@hotmail.com', NULL, 'Válida'),
('2026-11-15 21:12:00', 'La Casa del Volcán', 'Estudiante', 'Tótem', 1, 4000, 0.0, 'Crédito', NULL, '+56979336332', 'Válida'),
('2026-11-18 21:00:00', 'Planeta Silencio', 'General', 'Web', 6, 5500, 25.0, 'Débito', 'pmunoz@gmail.com', NULL, 'Válida'),
('2026-11-19 18:33:00', 'Dragones de Papel', 'Adulto mayor', 'App', 6, 5000, 20.0, 'Crédito', NULL, NULL, 'Válida'),
('2026-11-20 11:18:00', 'Dragones de Papel', 'Adulto mayor', 'App', 6, 5000, 10.0, 'Puntos', 'nquilaqueo@gmail.com', NULL, 'Válida'),
('2026-11-20 14:00:00', 'Asalto al Tren de Lata', 'General', 'App', 3, 7000, 0.0, 'Débito', 'jcatrileo@inacapmail.cl', '+56927985812', 'Válida'),
('2026-11-21 14:18:00', 'El Robot que Quería Bailar', 'General', 'Tótem', 2, 7000, 25.0, 'Crédito', 'tmella@hotmail.com', NULL, 'Anulada'),
('2026-11-21 16:41:00', 'Planeta Silencio', 'General', 'Boletería', 4, 5500, 15.0, 'Efectivo', NULL, '+56946068525', 'Válida'),
('2026-11-21 18:58:00', 'Asalto al Tren de Lata', 'General', 'Tótem', 4, 7000, 0.0, 'Crédito', 'lfuentes@gmail.com', '+56971412691', 'Válida'),
('2026-11-21 19:18:00', 'Órbita Cero', 'Adulto mayor', 'Boletería', 2, 5000, 20.0, 'Débito', NULL, '+56981498171', 'Válida'),
('2026-11-21 19:47:00', 'Dragones de Papel', 'General', 'Tótem', 3, 5500, 20.0, 'Crédito', 'rnecul@inacapmail.cl', NULL, 'Válida'),
('2026-11-22 18:47:00', 'Asalto al Tren de Lata', 'General', 'App', 1, 8900, NULL, 'Débito', 'lfuentes@inacapmail.cl', '+56992102572', 'Válida'),
('2026-11-24 11:05:00', 'Dragones de Papel', 'Adulto mayor', 'Boletería', 5, 5000, 25.0, 'Crédito', 'rnecul@gmail.com', NULL, 'Anulada'),
('2026-11-24 12:52:00', 'Mi Abuela es Influencer', 'General', 'Boletería', 1, 7000, 0.0, 'Efectivo', NULL, NULL, 'Válida'),
('2026-11-24 14:41:00', 'Asalto al Tren de Lata', 'General', 'Web', 2, 8900, 0.0, 'Débito', 'imarileo@inacapmail.cl', NULL, 'Válida'),
('2026-11-24 19:00:00', 'Dragones de Papel', 'Niño', 'App', 4, 5300, 0.0, 'Crédito', 'cvaldes@inacapmail.cl', '+56949454811', 'Válida'),
('2026-11-25 13:52:00', 'Dragones de Papel', 'Niño', 'App', 2, 7200, 0.0, 'Débito', 'rnecul@inacapmail.cl', '+56945994093', 'Válida'),
('2026-11-25 20:58:00', 'Vacaciones en Chiloé', 'Estudiante', 'Web', 3, 4000, NULL, 'Puntos', 'lfuentes@inacapmail.cl', NULL, 'Válida'),
('2026-11-26 13:52:00', 'Asalto al Tren de Lata', 'Estudiante', 'Web', 5, 7400, 25.0, 'Débito', NULL, '+56924113414', 'Válida'),
('2026-11-26 17:18:00', 'Pingüinos en Patines', 'Niño', 'App', 4, 3800, 10.0, 'Débito', 'rnecul@gmail.com', NULL, 'Válida'),
('2026-11-28 12:33:00', 'Órbita Cero', 'General', 'Tótem', 2, 7000, 20.0, 'Crédito', 'imarileo@gmail.com', NULL, 'Válida'),
('2026-11-30 12:58:00', 'Susurros en el Bosque', 'Estudiante', 'Boletería', 2, 4000, 15.0, 'Débito', NULL, NULL, 'Válida');

INSERT INTO t_confiteria
(fecha, producto, categoria, tamano, cantidad, precio_unitario, costo_unitario, medio_pago)
VALUES
('2026-08-08', 'Gomitas', 'Dulces', NULL, 36, 1900, 800, 'Débito'),
('2026-08-09', 'Nachos con queso', 'Combos', NULL, 15, 6500, 2600, 'Débito'),
('2026-08-10', 'Combo Pareja', 'Combos', NULL, 12, 12900, 4200, 'Débito'),
('2026-08-11', 'Combo Cumpleaños', 'Combos', NULL, 2, 0, 3900, 'Débito'),
('2026-08-12', 'Bebida', 'Bebidas', 'Mediano', 22, 2900, 700, 'Efectivo'),
('2026-08-12', 'Cabritas saladas', 'Cabritas', 'Grande', 28, 5900, 1500, 'Crédito'),
('2026-08-12', 'Gomitas', 'Dulces', NULL, 5, 1900, 800, 'Débito'),
('2026-08-16', 'Chocolate', 'Dulces', NULL, 27, 2200, 1100, 'Débito'),
('2026-08-16', 'Bebida', 'Bebidas', 'Mediano', 18, 2900, 700, 'Crédito'),
('2026-08-17', 'Bebida', 'Bebidas', 'Mediano', 6, 2900, 700, 'Efectivo'),
('2026-08-17', 'Combo Pareja', 'Combos', NULL, 5, 12900, 4200, 'Débito'),
('2026-08-20', 'Cabritas saladas', 'Cabritas', 'Mediano', 15, 4300, 1100, 'Débito'),
('2026-08-20', 'Bebida', 'Bebidas', 'Mediano', 20, 2900, 700, 'Crédito'),
('2026-08-23', 'Bebida', 'Bebidas', 'Grande', 28, 3600, 850, 'Débito'),
('2026-08-25', 'Cabritas saladas', 'Cabritas', 'Grande', 14, 5900, 1500, 'Débito'),
('2026-08-29', 'Combo Pareja', 'Combos', NULL, 4, 12900, 4200, 'Débito'),
('2026-09-03', 'Cabritas saladas', 'Cabritas', 'Grande', 20, 5900, 1500, 'Efectivo'),
('2026-09-05', 'Gomitas', 'Dulces', NULL, 33, 1900, 800, 'Efectivo'),
('2026-09-05', 'Nachos con queso', 'Combos', NULL, 8, 6500, 2600, 'Efectivo'),
('2026-09-06', 'Combo Familiar', 'Combos', NULL, 13, 18900, 6300, 'Efectivo'),
('2026-09-06', 'Chocolate', 'Dulces', NULL, 13, 2200, 1100, 'Débito'),
('2026-09-09', 'Combo Cumpleaños', 'Combos', NULL, 3, 0, 3900, 'Crédito'),
('2026-09-10', 'Cabritas dulces', 'Cabritas', 'Chico', 15, 3200, 900, 'Efectivo'),
('2026-09-10', 'Gomitas', 'Dulces', NULL, 29, 1900, 800, 'Efectivo'),
('2026-09-12', 'Chocolate', 'Dulces', NULL, 37, 2200, 1100, 'Débito'),
('2026-09-13', 'Nachos con queso', 'Combos', NULL, 12, 6500, 2600, 'Efectivo'),
('2026-09-14', 'Combo Pareja', 'Combos', NULL, 14, 12900, 4200, 'Débito'),
('2026-09-15', 'Cabritas dulces', 'Cabritas', 'Chico', 39, 3200, 900, 'Crédito'),
('2026-09-16', 'Combo Cumpleaños', 'Combos', NULL, 1, 0, 3900, 'Débito'),
('2026-09-22', 'Combo Familiar', 'Combos', NULL, 8, 18900, 6300, 'Crédito'),
('2026-09-28', 'Cabritas saladas', 'Cabritas', 'Grande', 3, 5900, 1500, 'Efectivo'),
('2026-09-29', 'Agua mineral', 'Bebidas', 'Chico', 6, 1800, 450, 'Efectivo'),
('2026-09-30', 'Combo Cumpleaños', 'Combos', NULL, 4, 0, 3900, 'Crédito'),
('2026-10-01', 'Cabritas dulces', 'Cabritas', 'Grande', 23, 5900, 1500, 'Débito'),
('2026-10-02', 'Chocolate', 'Dulces', NULL, 30, 2200, 1100, 'Efectivo'),
('2026-10-03', 'Bebida', 'Bebidas', 'Mediano', 36, 2900, 700, 'Crédito'),
('2026-10-08', 'Agua mineral', 'Bebidas', 'Chico', 8, 1800, 450, 'Efectivo'),
('2026-10-09', 'Cabritas saladas', 'Cabritas', 'Grande', 19, 5900, 1500, 'Débito'),
('2026-10-11', 'Nachos con queso', 'Combos', NULL, 6, 6500, 2600, 'Débito'),
('2026-10-22', 'Combo Familiar', 'Combos', NULL, 8, 18900, 6300, 'Débito'),
('2026-10-22', 'Cabritas saladas', 'Cabritas', 'Grande', 16, 5900, 1500, 'Débito'),
('2026-10-23', 'Cabritas saladas', 'Cabritas', 'Grande', 15, 5900, 1500, 'Efectivo'),
('2026-10-23', 'Chocolate', 'Dulces', NULL, 24, 2200, 1100, 'Débito'),
('2026-10-29', 'Cabritas saladas', 'Cabritas', 'Grande', 22, 5900, 1500, 'Débito'),
('2026-10-29', 'Cabritas dulces', 'Cabritas', 'Grande', 20, 5900, 1500, 'Efectivo'),
('2026-10-31', 'Cabritas dulces', 'Cabritas', 'Grande', 25, 5900, 1500, 'Efectivo'),
('2026-11-03', 'Cabritas dulces', 'Cabritas', 'Chico', 36, 3200, 900, 'Crédito'),
('2026-11-03', 'Cabritas saladas', 'Cabritas', 'Grande', 20, 5900, 1500, 'Débito'),
('2026-11-05', 'Bebida', 'Bebidas', 'Mediano', 30, 2900, 700, 'Efectivo'),
('2026-11-05', 'Bebida', 'Bebidas', 'Mediano', 30, 2900, 700, 'Débito'),
('2026-11-07', 'Bebida', 'Bebidas', 'Mediano', 23, 2900, 700, 'Débito'),
('2026-11-08', 'Gomitas', 'Dulces', NULL, 17, 1900, 800, 'Débito'),
('2026-11-14', 'Agua mineral', 'Bebidas', 'Chico', 30, 1800, 450, 'Crédito'),
('2026-11-16', 'Chocolate', 'Dulces', NULL, 23, 2200, 1100, 'Efectivo'),
('2026-11-20', 'Bebida', 'Bebidas', 'Grande', 16, 3600, 850, 'Crédito'),
('2026-11-22', 'Agua mineral', 'Bebidas', 'Chico', 9, 1800, 450, 'Débito'),
('2026-11-22', 'Gomitas', 'Dulces', NULL, 24, 1900, 800, 'Efectivo'),
('2026-11-22', 'Agua mineral', 'Bebidas', 'Chico', 36, 1800, 450, 'Crédito'),
('2026-11-30', 'Cabritas dulces', 'Cabritas', 'Chico', 20, 3200, 900, 'Débito'),
('2026-11-30', 'Cabritas saladas', 'Cabritas', 'Grande', 23, 5900, 1500, 'Débito');


-- Ejercicio 1 : IF
SELECT titulo, duracion_min,
IF (duracion_min > 120, 'Con intermedio', 'Sin intermedio') AS intermedio,
IF (fecha_salida IS NULL, 'En cartelera', 'Fuera de cartelera') AS situacion
FROM t_pelicula
ORDER BY duracion_min DESC;

-- Ejercicio 2 CASE simple 
SELECT titulo, clasificacion,
    CASE clasificacion
        WHEN 'TE' THEN 'Todo espectador'
        WHEN 'TE+7' THEN 'Todo espectador (Inconveniente para menores de 7 años)'
        WHEN '14' THEN 'Mayores de 14 años'
        WHEN '18' THEN 'Mayores de 18 años'
    END AS descripcion
FROM t_pelicula
WHERE fecha_salida IS NULL
ORDER BY titulo;

-- Ejercicio 3 CASE buscado por rangos
SELECT 
    id, 
    pelicula, 
    fecha, 
    hora, 
    capacidad, 
    asistentes,
    ROUND((asistentes * 100) / capacidad) AS ocupacion,
    CASE
        WHEN estado = 'Cancelada' THEN 'Cancelada'
        WHEN ROUND((asistentes * 100) / capacidad) < 30 THEN 'Baja'
        WHEN ROUND((asistentes * 100) / capacidad) BETWEEN 30 AND 70 THEN 'Media'
        ELSE 'Alta'
    END AS nivel_ocupacion
FROM t_funcion
WHERE fecha BETWEEN '2026-11-16' AND '2026-11-30'
ORDER BY fecha, hora, id;



-- Ejercicio 4 : IFNULL
SELECT id, pelicula, tipo_entrada, cantidad, precio_unitario,
IFNULL(descuento, 0) AS descuento,
ROUND(cantidad * precio_unitario * (1 - IFNULL(descuento, 0) / 100)) AS total_pagado
FROM t_entrada
WHERE estado = 'Válida' AND canal = 'App'
ORDER BY total_pagado DESC;


-- Parte 2 Funciones de grupo, GROUP BY y HAVING
-- ejercicio 5 : COUNT, SUM, AVG, MAX, MIN
SELECT tipo_sala, COUNT(*) AS funciones, SUM(asistentes) AS total_asistentes,
ROUND(AVG(asistentes)) AS promedio_asistentes, MAX(asistentes) AS max_asistentes, MIN(asistentes) AS min_asistentes
FROM t_funcion
WHERE estado = 'Realizada'
GROUP BY tipo_sala
ORDER BY total_asistentes DESC;


-- ejercicio 6 agregacion sobre expresiones y HAVING
SELECT 
    producto, 
    tamano, 
    SUM(cantidad) AS unidades, 
    SUM(cantidad * precio_unitario) AS ingreso,
    SUM(cantidad * (precio_unitario - costo_unitario)) AS ganancia
FROM t_confiteria 
WHERE categoria <> 'Combos' 
GROUP BY producto, tamano 
HAVING ganancia > 200000 
ORDER BY ganancia DESC;


-- Ejercicio 7: WHERE y HAVING, agrupado por varias columnas
SELECT canal, medio_pago, COUNT(*) AS compras, SUM(cantidad) AS entradas, SUM(cantidad * precio_unitario) AS monto_bruto
FROM t_entrada
WHERE estado = 'Válida'
GROUP BY canal, medio_pago
HAVING SUM(cantidad) >= 8
ORDER BY canal, monto_bruto DESC;