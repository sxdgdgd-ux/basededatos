USE dulce_araucania;

-- Ejercicio 1
SELECT
  insumo,
  CAST(cantidad_txt AS SIGNED) AS cantidad,
  CAST(precio_txt AS DECIMAL(10,2)) AS precio
FROM t_insumo_importado;

-- Ejercicio 2
SELECT
  insumo,
  proveedor,
  CAST(cantidad_txt AS SIGNED) * CAST(precio_txt AS DECIMAL(10,2)) AS costo_total
FROM t_insumo_importado
ORDER BY costo_total DESC;

-- Ejercicio 3
-- Prueba inicial (orden alfabético de texto):
-- SELECT insumo, cantidad_txt FROM t_insumo_importado ORDER BY cantidad_txt;

SELECT
  insumo,
  CAST(cantidad_txt AS SIGNED) AS cantidad
FROM t_insumo_importado
ORDER BY CAST(cantidad_txt AS SIGNED);

-- Ejercicio 4
SELECT
  codigo_txt,
  insumo,
  CAST(precio_txt AS DECIMAL(10,2)) AS precio
FROM t_insumo_importado
WHERE CAST(precio_txt AS DECIMAL(10,2)) > 10000;

-- Ejercicio 5
SELECT
  insumo,
  CAST(fecha_recepcion_txt AS DATE) AS fecha,
  CAST(fecha_recepcion_txt AS TIME) AS hora
FROM t_insumo_importado;

-- Ejercicio 6
SELECT
  insumo,
  proveedor,
  CAST(fecha_recepcion_txt AS DATE) AS fecha_recepcion
FROM t_insumo_importado
WHERE CAST(fecha_recepcion_txt AS DATE) BETWEEN '2026-09-01' AND '2026-10-31'
ORDER BY CAST(fecha_recepcion_txt AS DATE);

-- Ejercicio 7
SELECT
  insumo,
  lote_txt,
  CAST(temperatura_txt AS DECIMAL(4,1)) AS temperatura
FROM t_insumo_importado
WHERE CAST(temperatura_txt AS DECIMAL(4,1)) < 0;

-- Ejercicio 8
SELECT
  insumo,
  CAST(fecha_recepcion_txt AS DATE) AS fecha_recepcion,
  CAST(vencimiento_txt AS DATE) AS fecha_vencimiento,
  DATEDIFF(
    CAST(vencimiento_txt AS DATE),
    CAST(fecha_recepcion_txt AS DATE)
  ) AS dias_vida_util
FROM t_insumo_importado
ORDER BY dias_vida_util;

-- Ejercicio 9
SELECT
  CAST(codigo_txt AS UNSIGNED) AS codigo,
  insumo,
  CAST(lote_txt AS UNSIGNED) AS lote
FROM t_insumo_importado
ORDER BY CAST(lote_txt AS UNSIGNED);

-- Ejercicio 10
SELECT
  CONCAT(codigo, ' | ', nombre, ' | $', CAST(precio AS CHAR)) AS etiqueta
FROM t_producto
WHERE categoria = 'Kuchenes';

-- Ejercicio 11
-- Prueba inicial (genera error por resta con UNSIGNED):
-- SELECT nombre, stock - stock_minimo AS diferencia FROM t_producto;

SELECT
  nombre,
  stock,
  stock_minimo,
  stock - CAST(stock_minimo AS SIGNED) AS diferencia
FROM t_producto;

-- Ejercicio 12
SELECT
  CAST(codigo_transaccion AS CHAR) AS codigo,
  cliente,
  DATE_FORMAT(fecha_pedido, '%d/%m/%Y') AS fecha,
  CAST(fecha_pedido AS TIME) AS hora,
  CONCAT('$', CAST(total AS CHAR)) AS total
FROM t_pedido
WHERE CAST(fecha_pedido AS DATE) BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY fecha_pedido;
