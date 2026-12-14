-- =============================================
-- MÓDULO 4: CONSULTAS DE NEGOCIO
-- Base de datos: Ventas_Tech_DB
-- Motor: SQL Server
-- =============================================

USE Ventas_Tech_DB;
GO

-- =============================================
-- CONSULTA 1: RESUMEN EJECUTIVO MENSUAL
-- Total facturado, cantidad de pedidos y ticket promedio
-- agrupados por mes.
-- =============================================

SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- =============================================
-- CONSULTA 2: RANKING DE PRODUCTOS
-- Top 5 por total facturado.
-- =============================================

SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- =============================================
-- CONSULTA 3: CLIENTES RECURRENTES
-- Clientes con más de un pedido.
-- =============================================

SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, total_gastado DESC;


-- =============================================
-- CONSULTA 4: PRODUCTOS POR ENCIMA/POR DEBAJO
-- Comparación del total facturado por producto
-- contra el promedio de esos totales.
-- =============================================

WITH totales_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM totales_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_producto
ORDER BY total_facturado DESC;


-- =============================================
-- BLOQUE DE CIERRE: 3 HALLAZGOS
-- =============================================

-- 1. El producto 1 fue el de mayor facturación, con $3.600,
--    equivalente aproximadamente al 55,9% del total facturado.
--
-- 2. Los cinco clientes realizaron exactamente 2 pedidos cada uno;
--    el cliente 1 registró el mayor gasto, con $2.640.
--
-- 3. El promedio facturado por producto fue de $1.074.
--    Solo los productos 1 ($3.600) y 3 ($1.350) quedaron
--    por encima de ese promedio.
