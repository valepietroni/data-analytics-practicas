-- RetailPro — Consultas SQL de negocio
-- Autor: Valentina Pietroni
-- Motor: SQL Server
-- Fecha: 2026-12-05

USE Ventas_Tech_DB;
GO

-- Consulta 1: Resumen ejecutivo mensual
-- Los datos de esta práctica corresponden a marzo de 2024.
SELECT MONTH(fecha_venta) AS mes,
       SUM(cantidad * precio_unitario) AS total_facturado,
       COUNT(*) AS cantidad_pedidos,
       AVG(cantidad * precio_unitario) AS ticket_promedio
FROM dbo.ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- Consulta 2: Los cinco productos con mayor facturación
SELECT TOP 5 id_producto,
       SUM(cantidad) AS unidades_vendidas,
       SUM(cantidad * precio_unitario) AS total_facturado
FROM dbo.ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto;

-- Consulta 3: Clientes con más de un pedido
SELECT id_cliente,
       COUNT(*) AS cantidad_pedidos,
       SUM(cantidad * precio_unitario) AS total_gastado
FROM dbo.ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC, id_cliente;

-- Consulta 4: Comparación con el promedio de facturación por producto
;WITH facturacion_productos AS (
    SELECT id_producto,
           SUM(cantidad * precio_unitario) AS total_facturado
    FROM dbo.ventas
    GROUP BY id_producto
)
SELECT id_producto,
       total_facturado,
       CASE
           WHEN total_facturado >
               (SELECT AVG(total_facturado)
                FROM facturacion_productos)
               THEN 'Por encima'
           WHEN total_facturado <
               (SELECT AVG(total_facturado)
                FROM facturacion_productos)
               THEN 'Por debajo'
           ELSE 'Igual al promedio'
       END AS clasificacion
FROM facturacion_productos
ORDER BY id_producto;

-- HALLAZGOS
-- 1. El producto 1 generó 3600, aproximadamente el 55,87%
--    de la facturación total de 6444.
-- 2. Solo los productos 1 y 3 superaron el promedio
--    de facturación por producto, que fue de 1074.
-- 3. En marzo de 2024 hubo 10 pedidos, con una
--    facturación de 6444 y un ticket promedio de 644,40.
