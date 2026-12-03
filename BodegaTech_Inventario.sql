-- BodegaTech — Script de Inventario
-- Autor: Valentina Pietroni
-- Fecha: 2026-12-03

USE Practica;
GO
--SECCIÓN DDL: definición de la estructutra 
--Eliminar la tabla inventario si ya existe 
DROP TABLE IF EXISTS inventario;

CREATE TABLE inventario (
     id_producto INT PRIMARY KEY,
     nombre_producto VARCHAR(100), --texto de hasta 100 caracteres
     categoria VARCHAR(50), --texto de hasta 50 caracteres
     precio_unitario DECIMAL(10,2), --precio con dos decimales
     stock_actual INT,--unidades disponibles
     stock_minimo INT, --cantidad minima antes de reponer
     fecha_ingreso DATE, --fecha de  ingreso al inventario
     activo BIT --1 = disponible, 0 = descotinuado
);

--SECCIÓN DML: catga de datos
INSERT INTO inventario (
  id_producto, nombre_producto, categoria, precio_unitario,
  stock_actual, stock_minimo, fecha_ingreso, activo
) 
VALUES
(1, 'Laptop Pro 15', 'Compuatacion', 1200.00, 15, 3, '2024-01-10', 1);

SELECT * FROM inventario;

INSERT INTO inventario (
   id_producto, nombre_producto, categoria, precio_unitario,
   stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES 
(2, 'Mouse Inalambrico', 'Accesorios', 28.00, 80, 10, '2024-01-10', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(3, 'Monitor 4K 27"', 'Computacion', 450.00, 12, 2, '2024-01-15', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(4, 'Teclado mecanico', 'Accesorios', 95.00, 40,5, '2024-01-15', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(5, 'Laptop Basic 14', 'Computación', 650.00, 20, 3, '2024-02-01', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(6, 'Auriculares BT Pro', 'Audio', 120.00, 35, 5, '2024-02-01', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(7, 'Hub USB-C 7 puertos', 'Accesorios', 45.00, 60, 10, '2024-02-10', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(8, 'Webcam HD 1080p', 'Accesorios', 85.00, 25, 5, '2024-02-10', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(9, 'SSD Externo 1TB', 'Almacenamiento', 130.00, 18, 3, '2024-03-01', 1);

INSERT INTO inventario (
    id_producto, nombre_producto, categoria, precio_unitario,
    stock_actual, stock_minimo, fecha_ingreso, activo
)
VALUES
(10, 'Parlante Bluetooth', 'Audio', 60.00, 45, 8, '2024-03-01', 1);

SELECT * FROM inventario;

--vestas del dia: descontar 3 laptos
UPDATE inventario
SET stock_actual = stock_actual -3
WHERE id_producto = 1;

--ventas de 12 mouse
UPDATE inventario
SET stock_actual = stock_actual -12
WHERE id_producto = 2; 

-- Venta de 5 auriculares
UPDATE inventario
SET stock_actual = stock_actual - 5
WHERE id_producto = 6;

-- Marcar la webcam como inactiva
UPDATE inventario
SET activo = 0
WHERE id_producto = 8;


