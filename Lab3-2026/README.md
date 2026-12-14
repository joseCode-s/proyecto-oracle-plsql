# Laboratorio 3 – Bases de Datos (2026-1)

## Descripción

Este laboratorio reúne ejercicios prácticos desarrollados con Oracle SQL y PL/SQL, enfocados en la creación y utilización de funciones almacenadas para consultar información, realizar cálculos y aplicar reglas de negocio sobre una base de datos.

A partir de un modelo de datos y scripts DDL/DML proporcionados en el contexto del curso, se desarrollaron funciones y bloques anónimos para resolver distintos requerimientos.

## Ejercicios desarrollados

### P1. Consulta de stock disponible

**Función:** `FN_STOCK_DISPONIBLE`

Consulta el stock actual de una materia prima según su código y verifica si se encuentra activa.

La función devuelve valores diferenciados para identificar si el registro no existe, está inactivo o tiene stock disponible.

**Conceptos aplicados:**
- Funciones almacenadas.
- Parámetros con `%TYPE`.
- Consultas `SELECT INTO`.
- Condiciones `IF / ELSE`.
- Manejo de excepciones (`NO_DATA_FOUND`).

### P2. Validación del stock de materias primas

Bloque anónimo que utiliza `FN_STOCK_DISPONIBLE` para evaluar distintos escenarios y mostrar mensajes según el resultado obtenido.

**Conceptos aplicados:**
- Invocación de funciones.
- Bloques anónimos.
- Variables PL/SQL.
- Estructuras condicionales.
- Salida mediante `DBMS_OUTPUT`.

### P3. Clasificación de ejecutivos

**Función:** `FN_CATEGORIA_EJECUTIVO`

Calcula el monto total de ventas completadas de un ejecutivo y determina su categoría según los rangos establecidos.

| Categoría | Monto de ventas |
|---|---:|
| A | Mayor o igual a S/ 100,000 |
| B | Desde S/ 50,000 hasta menos de S/ 100,000 |
| C | Desde S/ 10,000 hasta menos de S/ 50,000 |
| D | Menos de S/ 10,000 |

**Conceptos aplicados:**
- Funciones almacenadas.
- Consultas con múltiples tablas.
- Funciones de agregación (`SUM`).
- `NVL`.
- Condiciones múltiples.
- Manejo de excepciones.

### P4. Consulta de información de un ejecutivo

Bloque anónimo que obtiene el nombre de un ejecutivo, calcula sus ventas completadas y utiliza `FN_CATEGORIA_EJECUTIVO` para mostrar su clasificación.

**Conceptos aplicados:**
- Invocación de funciones almacenadas.
- Consultas `SELECT INTO`.
- Variables locales.
- Concatenación de cadenas.
- `DBMS_OUTPUT`.

### P5. Cálculo del costo de materiales de una ficha técnica vigente

**Función:** `FN_COSTO_FICHA_VIGENTE`

Calcula el costo de los materiales necesarios para fabricar un par de un modelo y talla determinados, utilizando la ficha técnica vigente.

Antes de realizar el cálculo, verifica las siguientes condiciones:

- Que el modelo exista.
- Que tenga una ficha técnica vigente.
- Que exista información para la talla solicitada.

La función devuelve códigos diferenciados para identificar cada situación de validación.

**Conceptos aplicados:**
- Funciones almacenadas.
- Parámetros con `%TYPE`.
- Consultas `SELECT INTO`.
- Validaciones mediante `COUNT(*)`.
- Consultas con múltiples tablas.
- Funciones de agregación (`SUM`).
- Redondeo mediante `ROUND`.
- Estructuras condicionales.

### P6. Prueba del cálculo del costo de materiales

Bloque anónimo que invoca `FN_COSTO_FICHA_VIGENTE` con diferentes modelos y tallas, mostrando mensajes según las validaciones y el costo calculado.

**Conceptos aplicados:**
- Invocación de funciones.
- Bloques anónimos.
- Variables PL/SQL.
- Estructuras condicionales.
- `DBMS_OUTPUT`.

## Tecnologías y herramientas

- Oracle Database
- SQL
- PL/SQL
- Oracle SQL Developer

## Estructura del laboratorio

```text
Lab3-2026-1/
├── README.md
└── SQL/
    ├── P1_fn_stock_disponible.sql
    ├── P2_prueba_stock.sql
    ├── P3_fn_categoria_ejecutivo.sql
    ├── P4_prueba_categoria.sql
    ├── P5_fn_costo_ficha_vigente.sql
    └── P6_prueba_costo_ficha.sql
```

## Consideraciones

Los ejercicios utilizan la estructura de tablas y los datos correspondientes al caso práctico del curso. El modelo de datos y los scripts base DDL/DML fueron proporcionados como material académico; las funciones y bloques PL/SQL documentados corresponden al trabajo desarrollado en el laboratorio.