-- RetailPro - Pre-entrega 5: Consultas con JOINs para el proyecto
-- Título: Cruzando tablas para enriquecer el análisis
-- Autora: Valentina Pietroni
-- Motor: SQL Server (SSMS)
-- Base: Ventas_Tech_DB, creada y cargada con ventas_tech_db.sql (M3).
-- Este archivo solo consulta datos; no modifica tablas ni registros.
-- Los hallazgos corresponden a los datos de ejemplo del M3.
-- clientes.ciudad aporta la ubicación del cliente y categorias permite agrupar
-- los productos. El esquema ya cuenta con información geográfica para Power BI.

USE Ventas_Tech_DB;
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: integrar ventas, clientes, productos y categorías para Power BI,
-- conservando una fila por venta y permitiendo analizar por categoría y ciudad.
SELECT v.id_venta,
       v.fecha_venta,
       c.id_cliente,
       c.nombre AS nombre_cliente,
       c.email,
       c.ciudad AS ciudad_cliente,
       p.id_producto,
       p.nombre_producto,
       cat.id_categoria,
       cat.nombre_categoria AS categoria,
       v.cantidad,
       v.precio_unitario,
       v.cantidad * v.precio_unitario AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas de los 5 clientes suman 6444,00.
-- Computación aporta 4950,00: es la categoría de mayor facturación en esta muestra.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: identificar clientes pendientes de su primera compra para CRM.
SELECT c.id_cliente,
       c.nombre,
       c.email,
       c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.id_cliente;
-- Hallazgo: aparecen 0 registros; los 5 clientes registrados ya compraron.
-- CRM no tiene clientes pendientes de primera compra en este conjunto de datos.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar artículos del catálogo sin ventas para el área de producto.
SELECT p.id_producto,
       p.nombre_producto,
       cat.nombre_categoria AS categoria,
       p.precio
FROM dbo.productos AS p
LEFT JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN dbo.ventas AS v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;
-- Hallazgo: aparecen 0 registros; los 6 productos tienen al menos una venta.
-- El área de producto no detecta artículos sin ventas registradas en esta muestra.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar la facturación de dos períodos de marzo de 2024.
-- canal se crea como texto literal y representa el período de origen.
-- El esquema no registra el canal comercial (online o presencial).
-- Los intervalos no se superponen y juntos abarcan todo marzo de 2024.
-- UNION ALL conserva cada venta aunque coincidan su fecha e importe con otra.
SELECT canal,
       SUM(total) AS total_canal
FROM (
    SELECT fecha_venta,
           cantidad * precio_unitario AS total,
           'Marzo 2024: del 1 al 10' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240301'
      AND fecha_venta < '20240311'

    UNION ALL

    SELECT fecha_venta,
           cantidad * precio_unitario AS total,
           'Marzo 2024: del 11 al 31' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240311'
      AND fecha_venta < '20240401'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC, canal;
-- Hallazgo: del 1 al 10 se facturaron 3620,00 y del 11 al 31, 2824,00.
-- El primer período aporta 796,00 más; ambos reúnen los 6444,00 del mes.
