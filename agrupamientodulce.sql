USE dulce_araucania;

-- Ejercicio 1
SELECT
  categoria,
  COUNT(*) AS cantidad_productos
FROM t_producto
GROUP BY categoria;

-- Ejercicio 2
SELECT
  categoria,
  SUM(stock) AS stock_total,
  ROUND(AVG(precio)) AS precio_promedio
FROM t_producto
GROUP BY categoria
ORDER BY precio_promedio DESC;

-- Ejercicio 3
SELECT
  sucursal,
  COUNT(*) AS empleados,
  COUNT(bono) AS con_bono,
  SUM(sueldo) AS total_sueldos,
  SUM(bono) AS total_bonos
FROM t_empleado
WHERE activo = TRUE
GROUP BY sucursal;

-- Ejercicio 4
SELECT
  cargo,
  MIN(sueldo) AS sueldo_minimo,
  MAX(sueldo) AS sueldo_maximo,
  ROUND(AVG(sueldo)) AS sueldo_promedio
FROM t_empleado
GROUP BY cargo
ORDER BY sueldo_promedio DESC;

-- Ejercicio 5
SELECT
  producto,
  SUM(cantidad) AS unidades,
  SUM(cantidad * precio_unitario) AS ingreso
FROM t_venta
GROUP BY producto
ORDER BY ingreso DESC;

-- Ejercicio 6
SELECT
  sucursal,
  SUM(cantidad * precio_unitario) AS ingreso_tortas
FROM t_venta
WHERE categoria = 'Tortas'
GROUP BY sucursal;

-- Ejercicio 7
SELECT
  producto,
  SUM(cantidad) AS unidades
FROM t_venta
GROUP BY producto
HAVING SUM(cantidad) > 10
ORDER BY unidades DESC;

-- Ejercicio 8
SELECT
  medio_pago,
  COUNT(*) AS pedidos,
  SUM(total) AS monto_total
FROM t_pedido
WHERE estado <> 'Anulado'
GROUP BY medio_pago
HAVING SUM(total) > 200000;

-- Ejercicio 9
SELECT
  cliente,
  COUNT(*) AS pedidos,
  MIN(fecha_pedido) AS primer_pedido,
  MAX(fecha_pedido) AS ultimo_pedido
FROM t_pedido
GROUP BY cliente
HAVING COUNT(*) >= 3;

-- Ejercicio 10
SELECT
  sucursal,
  categoria,
  COUNT(*) AS ventas,
  SUM(cantidad) AS unidades
FROM t_venta
GROUP BY sucursal, categoria
ORDER BY sucursal, unidades DESC;

-- Ejercicio 11
SELECT
  YEAR(fecha) AS anio,
  MONTH(fecha) AS mes,
  SUM(cantidad * precio_unitario) AS ingreso
FROM t_venta
GROUP BY YEAR(fecha), MONTH(fecha)
HAVING SUM(cantidad * precio_unitario) > 100000
ORDER BY anio, mes;

-- Ejercicio 12
SELECT
  sucursal,
  COUNT(*) AS total_pedidos,
  SUM(IF(estado = 'Entregado', 1, 0)) AS entregados,
  SUM(IF(estado = 'Anulado', 1, 0)) AS anulados,
  SUM(IF(estado = 'Entregado', total, 0)) AS recaudado
FROM t_pedido
GROUP BY sucursal
HAVING COUNT(*) >= 8
ORDER BY recaudado DESC;
