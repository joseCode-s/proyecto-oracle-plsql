## Laboratorio 4 – Bases de Datos (2024-2)

## Descripción

Este laboratorio reúne ejercicios prácticos desarrollados con Oracle SQL y PL/SQL, enfocados en la implementación de procedimientos almacenados y triggers para automatizar operaciones y aplicar reglas de negocio sobre una base de datos.

El trabajo utiliza un modelo de datos y scripts DDL/DML proporcionados en el contexto del curso. Sobre esa estructura se desarrollaron las soluciones SQL y PL/SQL.

## Ejercicios desarrollados

### P1. Actualización del precio de venta

**Procedimiento:** `sp_actualiza_precio_venta`

Actualiza el precio de venta unitario de los detalles de pedidos, aplicando un margen del 30 % sobre el costo de producción unitario.

**Conceptos aplicados:**

- Cursores explícitos.
- Ciclos `FOR`.
- Consultas con múltiples tablas.
- Sentencias `UPDATE`.

### P2. Impresión del detalle de un pedido

**Procedimiento:** `sp_imprimir_detalle_pedido`

Recibe el identificador de un pedido y muestra sus fechas de registro y entrega, además del detalle de los artículos asociados.

**Conceptos aplicados:**

- Parámetros de entrada.
- Atributo `%TYPE`.
- Cursores explícitos.
- `DBMS_OUTPUT`.
- Manejo de excepciones (`NO_DATA_FOUND`).

### P3. Auditoría de sedes

**Trigger:** `TG_AUDITORIA_SEDE`

Registra automáticamente las fechas de creación y última modificación de una sede, según la operación realizada.

**Conceptos aplicados:**

- Triggers `BEFORE INSERT OR UPDATE`.
- Triggers por fila (`FOR EACH ROW`).
- Condiciones `INSERTING` y `UPDATING`.
- Uso de `:NEW`.
- Función `SYSDATE`.

### P4. Actualización automática del precio de venta

**Trigger:** `TG_ACTUALIZAR_PRECIO_VENTA`

Actualiza el precio de venta unitario de los detalles asociados cuando cambia el costo de producción unitario de una orden de producción.

**Conceptos aplicados:**

- Triggers `AFTER UPDATE OF`.
- Triggers por fila.
- Uso de `:OLD` y `:NEW`.
- Automatización de actualizaciones relacionadas.

## Tecnologías y herramientas

- Oracle Database
- SQL
- PL/SQL
- Oracle SQL Developer

## Estructura del repositorio

```text
Lab4-2024-2/
├── README.md
├── SQL/
│   ├── P1_actualizar_precios.sql
│   ├── P2_imprimir_detalle_pedido.sql
│   ├── P3_auditoria_sede.sql
│   └── P4_actualizar_precio_trigger.sql
└── Evidencias/
```

## Consideraciones

Los ejercicios requieren la estructura de tablas y los datos correspondientes al caso práctico del curso. El modelo de datos y los scripts base DDL/DML fueron proporcionados como material académico; las soluciones de consultas y programación PL/SQL aquí documentadas corresponden al trabajo desarrollado en el laboratorio.
