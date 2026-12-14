# Sistema de Gestión de Recepción y Despacho de Productos

Sistema de base de datos desarrollado para representar y gestionar los procesos de recepción, almacenamiento, control de inventario y despacho de productos de **Distribuidora Andina S.A.C.**

El proyecto busca organizar la información de las operaciones logísticas mediante una base de datos relacional implementada en Oracle Database, incorporando consultas SQL y subprogramas PL/SQL para automatizar determinadas operaciones y reglas del negocio.

## Descripción del proyecto

La solución contempla las principales etapas del proceso logístico:

- **Recepción de productos:** registro de órdenes de compra, constancias de recepción y detalles de los productos recibidos.
- **Almacenamiento e inventario:** gestión de productos, ubicaciones de almacén y movimientos de Kardex.
- **Control de incidencias:** registro y seguimiento de incidencias identificadas durante la recepción.
- **Preparación de pedidos:** gestión de órdenes de despacho y listas de picking.
- **Despacho y entrega:** registro de información relacionada con el transporte y la entrega de productos.

## Tecnologías utilizadas

- Oracle Database
- SQL
- PL/SQL
- Power BI

## Estructura del repositorio

```text
Proyecto_Recepcion_Despacho/
│
├── Documentacion/
│   └── Grupo02_02_Informe.pdf
│
├── Modelado/
│   ├── Modelo_Conceptual.pdf
│   └── Modelo_Logico.pdf
│
├── SQL/
│   ├── DDL.sql
│   ├── DML.sql
│   └── Subprogramas.sql
│
├── Reporte_Gestion/
│   └── Rep.pdf
│
└── README.md
```

## Desarrollo de la base de datos

### 1. Modelado de datos

Se elaboraron los modelos conceptual y lógico para representar las entidades, atributos y relaciones involucradas en los procesos de recepción y despacho.

La estructura relacional contempla **20 tablas**, incluyendo información de clientes, proveedores, productos, personal, almacenes, órdenes de compra, órdenes de despacho, Kardex y entregas.

- [Modelo conceptual](Modelado/Modelo_Conceptual.pdf)
- [Modelo lógico](Modelado/Modelo_Logico.pdf)

### 2. Definición y manipulación de datos

Se desarrollaron los siguientes scripts:

| Archivo | Descripción |
|---|---|
| `DDL.sql` | Creación de tablas, claves primarias, claves foráneas y restricciones. |
| `DML.sql` | Inserción de datos para probar las operaciones del sistema. |
| `Subprogramas.sql` | Implementación y pruebas de procedimientos almacenados y triggers. |

### 3. Programación PL/SQL

Se implementaron **8 procedimientos almacenados y 2 triggers** para automatizar operaciones y aplicar reglas de negocio.

Entre las funcionalidades desarrolladas se encuentran:

- Anulación de órdenes de despacho según su estado.
- Generación de reportes de movimientos de Kardex.
- Registro de constancias de recepción.
- Generación de listas de picking.
- Actualización automática del stock a partir de los movimientos del Kardex.
- Control de determinadas operaciones mediante triggers.

### 4. Reporte de gestión

Se elaboró un reporte de gestión en Power BI para visualizar información relevante de las operaciones logísticas, incluyendo indicadores de inventario, incidencias, órdenes de despacho y entregas.

- [Ver reporte de gestión](Reporte_Gestion/Rep.pdf)

## Mi contribución al proyecto

Este trabajo fue desarrollado en equipo como parte de un proyecto académico. Mi participación incluyó:

- **Análisis del negocio:** participación en el desarrollo de la entrevista y recopilación de información para comprender los procesos operativos.
- **Modelado de datos:** colaboración en la elaboración de los modelos conceptual y lógico de la base de datos.
- **Desarrollo PL/SQL:** implementación de la mayoría de los procedimientos almacenados y participación en la lógica de automatización de operaciones.
- **Documentación:** apoyo en la elaboración y consolidación del informe del proyecto.
- **Trabajo colaborativo:** participación en distintas etapas del análisis, diseño y desarrollo de la solución junto con mi equipo.

## Ejecución

Para revisar y ejecutar los scripts:

1. Abrir Oracle SQL Developer o un entorno compatible con Oracle Database.
2. Ejecutar `DDL.sql` para crear la estructura de la base de datos.
3. Ejecutar `DML.sql` para insertar los datos de prueba.
4. Ejecutar `Subprogramas.sql` para compilar los procedimientos almacenados y triggers.
5. Realizar las consultas de verificación incluidas en los scripts.

Se recomienda ejecutar los archivos en ese orden para respetar las dependencias entre tablas y subprogramas.

## Documentación

El informe completo del proyecto se encuentra en la carpeta `Documentacion`.

---

**Proyecto académico | Base de Datos | 2026-2**  
**Trabajo desarrollado en equipo.**