# RetailPro: análisis de ventas

Proyecto educativo de **Valentina Pietroni**. Integra consultas SQL, preparación de datos y un modelo analítico en Power BI para comprender la facturación, los productos y los clientes. Este directorio forma parte del repositorio público `valepietroni/data-analytics-practicas`, que también contiene otras prácticas del curso.

## Herramientas

- SQL Server y SQL Server Management Studio (SSMS).
- Power BI Desktop, Power Query, lenguaje M y DAX.
- GitHub para versionar y compartir los entregables.
- ChatGPT como asistencia para revisión y documentación. Las sugerencias se contrastan con el código y los datos antes de aceptarlas.

## Archivos y orden de trabajo

Los siguientes enlaces son relativos a esta carpeta y apuntan a archivos existentes:

| Etapa | Archivo | Contenido |
|---|---|---|
| M3 | [ventas_tech_db.sql](ventas_tech_db.sql) | Crea y carga `Ventas_Tech_DB`; reinicia las tablas del ejercicio. |
| M4 | [m4_consultas_negocio.sql](m4_consultas_negocio.sql) | Resumen mensual, ranking, clientes recurrentes y comparación con el promedio. |
| M5 | [m5_consultas_joins.sql](m5_consultas_joins.sql) | Vista base con INNER JOIN, búsquedas con LEFT JOIN y consolidación con UNION ALL. |

## Cómo ejecutar SQL

1. Abrí SSMS y conectate a una instancia de SQL Server destinada a prácticas.
2. Si necesitás crear o reiniciar la muestra, abrí `ventas_tech_db.sql`, revisá su sección `DROP` y ejecutalo completo. Necesitás permisos para crear la base si no existe y para recrear y cargar sus tablas.
3. Ejecutá los controles de la siguiente sección. Confirmá que la base actual sea `Ventas_Tech_DB` y que los resultados correspondan a la muestra esperada.
4. Ejecutá `m4_consultas_negocio.sql` y luego `m5_consultas_joins.sql`. Ambos incluyen `USE Ventas_Tech_DB` y solo consultan datos.
5. Podés ejecutar una consulta individual seleccionando su bloque completo, después de establecer la base correcta.

**Alcance del reinicio:** M3 elimina y recrea `ventas`, `productos`, `clientes`, `categorias` y el nombre anterior `categoria`, si existen. No lo ejecutes sobre información que quieras conservar. Para consultar datos ya cargados no es necesario volver a ejecutar M3.

## Controles reproducibles

Estas consultas solo leen información:

```sql
USE Ventas_Tech_DB;
GO
SELECT DB_NAME() AS base_actual;

SELECT 'categorias' AS tabla, COUNT(*) AS filas FROM dbo.categorias
UNION ALL
SELECT 'clientes', COUNT(*) FROM dbo.clientes
UNION ALL
SELECT 'productos', COUNT(*) FROM dbo.productos
UNION ALL
SELECT 'ventas', COUNT(*) FROM dbo.ventas;

SELECT COUNT(*) AS filas_venta,
       COUNT(DISTINCT id_venta) AS ventas_distintas,
       SUM(cantidad * precio_unitario) AS total_facturado,
       AVG(cantidad * precio_unitario) AS importe_promedio_fila
FROM dbo.ventas;

SELECT COUNT(*) AS ventas_sin_coincidencia
FROM dbo.ventas AS v
LEFT JOIN dbo.clientes AS c ON v.id_cliente = c.id_cliente
LEFT JOIN dbo.productos AS p ON v.id_producto = p.id_producto
LEFT JOIN dbo.categorias AS cat ON p.id_categoria = cat.id_categoria
WHERE c.id_cliente IS NULL
   OR p.id_producto IS NULL
   OR cat.id_categoria IS NULL;
```

Resultados comprobados el **07/12/2026** en la muestra original:

| Control | Resultado esperado |
|---|---:|
| Categorías / clientes / productos / ventas | 4 / 5 / 6 / 10 |
| Identificadores de venta distintos | 10 |
| Facturación de marzo de 2024 | 6.444,00 |
| Importe promedio por fila de venta | 644,40 |
| Ventas sin coincidencia en la vista base | 0 |
| Filas e importe después de los INNER JOIN de M5 | 10 / 6.444,00 |

El ranking TOP 5 devuelve los productos **1, 3, 5, 6 y 2**, con importes **3.600,00; 1.350,00; 390,00; 380,00 y 364,00**. Sus importes suman 6.084,00; los 360,00 restantes corresponden al producto 4, fuera del TOP 5. La moneda no está especificada en los scripts.

## Alcance e interpretación

- `cantidad_pedidos` en M4 usa `COUNT(*)`: cuenta filas de `ventas`. El esquema no contiene un identificador independiente de pedido con varias líneas; el alias es una simplificación de esta práctica.
- El resumen mensual usa `MONTH(fecha_venta)`. Funciona para esta muestra de marzo de 2024. Para incorporar varios años se debe agrupar por `YEAR(fecha_venta)` y `MONTH(fecha_venta)`.
- El ranking muestra cinco productos, no todo el catálogo. El producto con más unidades no necesariamente es el que más factura.
- La vista base de M5 conserva ventas con coincidencia en cliente, producto y categoría. Las FK permiten `NULL`; el control anterior detecta filas que un INNER JOIN excluiría.
- El importe histórico se calcula con `ventas.precio_unitario`, no con el precio actual del catálogo.
- Los LEFT JOIN permiten encontrar clientes o productos sin ventas. El UNION ALL de M5 reúne dos períodos de marzo: su columna `canal` es una etiqueta de período, no un canal comercial Online/Presencial.
- Una muestra de un solo mes no prueba tendencias, causalidad ni rentabilidad. No se midió una mejora de rendimiento SQL.

## Continuidad en Power BI

| Etapa | Base utilizada | Alcance |
|---|---|---|
| SQL M3-M5 | `Ventas_Tech_DB`, scripts de esta carpeta | 10 filas de venta de marzo de 2024; facturación 6.444,00. |
| Power BI M6-M8 | Excel del curso `Pipeline_ETL_Dataset.xlsx` | 50 ventas entre el 10/01/2023 y el 22/07/2024; importe neto 47.578,00. |

Son conjuntos diferentes. No deben combinarse ni presentarse como si sus totales pertenecieran a la misma muestra.

- M6: [modelo ETL](../Pipeline_ETL_Pietroni_Valentina.pbix) y [documentación del pipeline](../Pipeline_ETL_Pietroni_Valentina.pdf).
- M8: [modelo Checkpoint 2](../Pietroni_Valentina_Checkpoint2.pbix) y [evidencias y medidas DAX](../Pietroni_Valentina_Checkpoint2.pdf).

El modelo M8 contiene `Fact_Ventas`, `Dim_Clientes`, `Dim_Productos`, `Dim_Categorias` y `Dim_Fechas`, con cuatro relaciones activas 1:N de filtro único. La relación de categorías pasa por productos, según la consigna. La tabla `_Medidas` reúne Total Ventas, Ventas Online, Ventas YTD, Ventas LY y % Crecimiento Anual.

La página **Validación** muestra las medidas por mes y año, con corte al 22/07/2024. El PBIX incluye los datos importados. Para actualizarlo en otro equipo, se necesita el Excel de origen y ajustar su ruta en Power Query.

## Uso responsable de IA

ChatGPT ayudó a revisar SQL, proponer hallazgos y preparar un primer README. Esta versión incorpora revisión de rutas, controles SQL con resultados esperados y enlaces concretos al modelo. Las validaciones se ejecutaron mediante consultas de solo lectura en SQL Server y un cálculo independiente sobre el script de carga. No se atribuyen a la IA decisiones de negocio ni se presentan hipótesis como hechos comprobados.
