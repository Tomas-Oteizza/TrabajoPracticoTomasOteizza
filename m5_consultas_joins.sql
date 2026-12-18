-- =============================================
-- MÓDULO 5: CONSULTAS CON JOINS
-- Base de datos: Ventas_Tech_DB
-- Motor: SQL Server
-- =============================================

USE Ventas_Tech_DB;
GO

-- DATOS DE PRUEBA: ejecutar este bloque una sola vez.
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
VALUES
    (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20'),
    (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
VALUES
    (7, 'Webcam HD', 2, 65.00, 25, 1);


-- =============================================
-- CONSULTA 1: VISTA BASE DEL PROYECTO (INNER JOIN)
-- Propósito: reunir ventas con clientes, productos y categorías.
-- La ciudad permite agrupar y filtrar geográficamente.
-- =============================================

SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;

-- Hallazgo: las 10 ventas registradas quedan enriquecidas con el nombre
-- del cliente, producto, categoría y ciudad, permitiendo analizar ventas
-- por ubicación y por categoría de producto.


-- =============================================
-- CONSULTA 2: CLIENTES SIN VENTAS (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron,
-- para que CRM pueda realizar acciones de seguimiento.
-- =============================================

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.id_cliente;

-- Hallazgo: aparecieron 2 clientes sin compras (Julián Ortiz y Sofía Paz).
-- CRM puede contactarlos con acciones de bienvenida o incentivo a la primera compra.


-- =============================================
-- CONSULTA 3: PRODUCTOS SIN VENTAS (LEFT JOIN)
-- Propósito: identificar artículos sin movimiento para que
-- el área de producto pueda evaluarlos.
-- =============================================

SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
LEFT JOIN ventas AS v
    ON p.id_producto = v.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;

-- Hallazgo: apareció 1 producto sin ventas: Webcam HD, de la categoría
-- Accesorios, con un precio de $65. El área de producto puede evaluar
-- su promoción, visibilidad o permanencia en el catálogo.


-- =============================================
-- CONSULTA 4: CONSOLIDADO POR ORIGEN DE ANÁLISIS (UNION ALL)
-- Propósito: comparar el total vendido en dos períodos.
-- La columna canal se genera como etiqueta de cada período;
-- no representa un canal real registrado en la base.
-- =============================================

SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Período 1 (05 al 10/03)' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-05'
      AND fecha_venta < '2024-03-11'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Período 2 (11 al 15/03)' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-11'
      AND fecha_venta < '2024-03-16'
) AS consolidado
GROUP BY canal
ORDER BY canal;

-- Hallazgo: el Período 1 acumuló $3.620 y el Período 2 $2.824.
-- El primer período facturó $796 más; la comparación refleja períodos,
-- no canales comerciales reales.
