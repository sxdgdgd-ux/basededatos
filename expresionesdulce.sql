USE dulce_araucania;

-- Ejercicio 1
SELECT
  nombre,
  categoria,
  IF(sin_gluten = TRUE, 'Apto celíacos', 'Contiene gluten') AS apto_celiacos
FROM t_producto;

-- Ejercicio 2
SELECT
  nombre,
  stock,
  stock_minimo,
  IF(stock < stock_minimo, 'Reponer', 'Stock suficiente') AS estado
FROM t_producto
ORDER BY estado;

-- Ejercicio 3
SELECT
  nombre,
  categoria,
  CASE categoria
    WHEN 'Tortas' THEN 'Vitrina refrigerada'
    WHEN 'Kuchenes' THEN 'Vitrina refrigerada'
    WHEN 'Galletas' THEN 'Mesón'
    WHEN 'Panes' THEN 'Canasto'
    ELSE 'Barra de bebidas'
  END AS ubicacion
FROM t_producto;

-- Ejercicio 4
SELECT
  id,
  medio_pago,
  total,
  CASE medio_pago
    WHEN 'Crédito' THEN 2.95
    WHEN 'Débito' THEN 1.49
    WHEN 'Transferencia' THEN 0.50
    ELSE 0
  END AS porcentaje,
  ROUND(
    total * (
      CASE medio_pago
        WHEN 'Crédito' THEN 2.95
        WHEN 'Débito' THEN 1.49
        WHEN 'Transferencia' THEN 0.50
        ELSE 0
      END / 100
    )
  ) AS comision
FROM t_pedido
WHERE estado <> 'Anulado';

-- Ejercicio 5
SELECT
  nombre,
  precio,
  CASE
    WHEN precio < 3000 THEN 'Económico'
    WHEN precio BETWEEN 3000 AND 12000 THEN 'Intermedio'
    WHEN precio > 12000 THEN 'Premium'
  END AS segmento
FROM t_producto
ORDER BY precio DESC;

-- Ejercicio 6
SELECT
  nombre,
  apellido,
  fecha_ingreso,
  FLOOR(DATEDIFF('2026-11-30', fecha_ingreso) / 365) AS anios,
  CASE
    WHEN FLOOR(DATEDIFF('2026-11-30', fecha_ingreso) / 365) < 2 THEN 'Junior'
    WHEN FLOOR(DATEDIFF('2026-11-30', fecha_ingreso) / 365) BETWEEN 2 AND 5 THEN 'Semi Senior'
    ELSE 'Senior'
  END AS nivel
FROM t_empleado;

-- Ejercicio 7
-- Prueba inicial (valores NULL anulan la suma):
-- SELECT nombre, sueldo + bono FROM t_empleado;

SELECT
  nombre,
  apellido,
  sueldo,
  IFNULL(bono, 0) AS bono,
  sueldo + IFNULL(bono, 0) AS total_pagar
FROM t_empleado;

-- Ejercicio 8
SELECT
  nombre,
  comuna,
  COALESCE(email, celular, telefono_fijo, 'Sin contacto') AS contacto
FROM t_cliente;

-- Ejercicio 9
SELECT
  nombre,
  precio,
  peso_gramos,
  IFNULL(
    ROUND((precio / NULLIF(peso_gramos, 0)) * 100),
    'No aplica'
  ) AS precio_100g
FROM t_producto;

-- Ejercicio 10
SELECT
  id,
  cliente,
  descuento,
  IFNULL(NULLIF(descuento, 0), 'Sin descuento') AS descuento_aplicado
FROM t_pedido;

-- Ejercicio 11
SELECT
  id,
  cliente,
  fecha_pedido,
  fecha_entrega,
  CASE
    WHEN estado = 'Anulado' THEN 'Anulado'
    WHEN fecha_entrega IS NULL THEN 'Por entregar'
    WHEN DATEDIFF(fecha_entrega, fecha_pedido) = 0 THEN 'Mismo día'
    WHEN DATEDIFF(fecha_entrega, fecha_pedido) <= 2 THEN 'Rápida'
    ELSE 'Programada'
  END AS tipo_entrega
FROM t_pedido;

-- Ejercicio 12
SELECT
  id,
  cliente,
  estado,
  total,
  IF(
    estado = 'Anulado',
    0,
    ROUND(total * (1 - IFNULL(descuento, 0) / 100))
  ) AS monto_final
FROM t_pedido
ORDER BY
  CASE estado
    WHEN 'Pendiente' THEN 1
    WHEN 'Entregado' THEN 2
    ELSE 3
  END,
  monto_final DESC;
