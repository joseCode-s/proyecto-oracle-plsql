-- ============================================================================
-- DDL COMPLETO - Proceso de recepcion y despacho de productos
-- Distribuidora Andina S.A.C. | Base de Datos 2026-2 | Grupo 02
-- Orden de creacion respeta las dependencias de claves foraneas.
-- Las 12 tablas originales se mantienen SIN cambios para no romper el DML ni
-- los subprogramas. Las 8 tablas nuevas estan marcadas con [NUEVA].
-- ============================================================================

-- (Opcional) Limpieza previa, en orden inverso de dependencias
/*
DROP TABLE CONSTANCIA_DE_ENTREGA CASCADE CONSTRAINTS;
DROP TABLE CONSTANCIA_DE_DESPACHO CASCADE CONSTRAINTS;
DROP TABLE GUIA_DE_REMISION CASCADE CONSTRAINTS;
DROP TABLE DETALLE_PICKING CASCADE CONSTRAINTS;
DROP TABLE PICKING_LIST CASCADE CONSTRAINTS;
DROP TABLE DETALLE_ORDEN_DESPACHO CASCADE CONSTRAINTS;
DROP TABLE ORDEN_DE_DESPACHO CASCADE CONSTRAINTS;
DROP TABLE KARDEX_MOVIMIENTO CASCADE CONSTRAINTS;
DROP TABLE REPORTE_DE_INCIDENCIA CASCADE CONSTRAINTS;
DROP TABLE DETALLE_CONSTANCIA CASCADE CONSTRAINTS;
DROP TABLE CONSTANCIA_RECEPCION CASCADE CONSTRAINTS;
DROP TABLE DETALLE_ORDEN_COMPRA CASCADE CONSTRAINTS;
DROP TABLE ORDEN_DE_COMPRA CASCADE CONSTRAINTS;
DROP TABLE UBICACION_ALMACEN CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO CASCADE CONSTRAINTS;
DROP TABLE CLIENTE CASCADE CONSTRAINTS;
DROP TABLE PROVEEDOR CASCADE CONSTRAINTS;
DROP TABLE PERSONAL CASCADE CONSTRAINTS;
DROP TABLE TRANSPORTE CASCADE CONSTRAINTS;
DROP TABLE EMPRESA_TRANSPORTE CASCADE CONSTRAINTS;
*/

-- ---------------------------------------------------------------------------
-- 1. Tablas independientes / maestras
-- ---------------------------------------------------------------------------
CREATE TABLE EMPRESA_TRANSPORTE (
    empresa_transporte_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    ruc NUMBER NOT NULL UNIQUE,
    correo VARCHAR2(100)
);

CREATE TABLE TRANSPORTE (
    transporte_id NUMBER PRIMARY KEY,
    empresa_transporte_id NUMBER NOT NULL,
    placa VARCHAR2(10) NOT NULL UNIQUE,
    conductor VARCHAR2(100) NOT NULL,
    CONSTRAINT fk_transporte_empresa FOREIGN KEY (empresa_transporte_id)
        REFERENCES EMPRESA_TRANSPORTE(empresa_transporte_id)
);

CREATE TABLE PERSONAL (
    personal_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    rol VARCHAR2(50) NOT NULL,
    correo VARCHAR2(100) NOT NULL UNIQUE,
    estado VARCHAR2(20) DEFAULT 'ACTIVO' CHECK (estado IN ('ACTIVO', 'INACTIVO'))
);

CREATE TABLE PROVEEDOR (
    proveedor_id NUMBER PRIMARY KEY,
    ruc NUMBER NOT NULL UNIQUE,
    razon_social VARCHAR2(100) NOT NULL,
    contacto VARCHAR2(100),
    telefono VARCHAR2(20)
);

CREATE TABLE CLIENTE (
    cliente_id NUMBER PRIMARY KEY,
    ruc_dni NUMBER NOT NULL UNIQUE,
    razon_social_nombre VARCHAR2(100) NOT NULL,
    direccion VARCHAR2(200) NOT NULL,
    telefono VARCHAR2(20),
    correo VARCHAR2(100)
);

CREATE TABLE PRODUCTO (
    codigo_de_id_producto NUMBER PRIMARY KEY,
    descripcion VARCHAR2(150) NOT NULL,
    stock_ NUMBER DEFAULT 0 CHECK (stock_ >= 0),
    unidad_medida_ VARCHAR2(20) NOT NULL,
    estado VARCHAR2(20) DEFAULT 'DISPONIBLE' CHECK (estado IN ('DISPONIBLE', 'DESCONTINUADO'))
);

CREATE TABLE UBICACION_ALMACEN (
    ubicacion_id NUMBER PRIMARY KEY,
    pasillo VARCHAR2(10) NOT NULL,
    rack VARCHAR2(10) NOT NULL,
    nivel NUMBER NOT NULL,
    capacidad_maxima NUMBER NOT NULL,
    estado VARCHAR2(20) DEFAULT 'DISPONIBLE' CHECK (estado IN ('DISPONIBLE', 'LLENO', 'MANTENIMIENTO'))
);

-- ---------------------------------------------------------------------------
-- 2. Vista 1: Compras, recepcion e incidencias
-- ---------------------------------------------------------------------------
CREATE TABLE ORDEN_DE_COMPRA (
    orden_compra_id NUMBER PRIMARY KEY,
    proveedor_id NUMBER NOT NULL,
    fecha_emision DATE DEFAULT SYSDATE,
    estado VARCHAR2(20) DEFAULT 'PENDIENTE' CHECK (estado IN ('PENDIENTE', 'RECIBIDA', 'CANCELADA')),
    CONSTRAINT fk_oc_proveedor FOREIGN KEY (proveedor_id) REFERENCES PROVEEDOR(proveedor_id)
);

-- [NUEVA] Orden segun el DML: (detalle_id, orden_compra_id, producto, cantidad_pedido)
CREATE TABLE DETALLE_ORDEN_COMPRA (
    detalle_oc_id NUMBER PRIMARY KEY,
    orden_compra_id NUMBER NOT NULL,
    codigo_de_id_producto NUMBER NOT NULL,
    cantidad_pedido NUMBER NOT NULL CHECK (cantidad_pedido > 0),
    CONSTRAINT fk_doc_oc FOREIGN KEY (orden_compra_id) REFERENCES ORDEN_DE_COMPRA(orden_compra_id),
    CONSTRAINT fk_doc_producto FOREIGN KEY (codigo_de_id_producto) REFERENCES PRODUCTO(codigo_de_id_producto)
);

CREATE TABLE CONSTANCIA_RECEPCION (
    constancia_id NUMBER PRIMARY KEY,
    orden_compra_id NUMBER NOT NULL,
    personal_id NUMBER NOT NULL,
    fecha_recepcion DATE DEFAULT SYSDATE,
    observaciones VARCHAR2(255),
    CONSTRAINT fk_cr_oc FOREIGN KEY (orden_compra_id) REFERENCES ORDEN_DE_COMPRA(orden_compra_id),
    CONSTRAINT fk_cr_personal FOREIGN KEY (personal_id) REFERENCES PERSONAL(personal_id)
);

-- [NUEVA] Orden segun el DML: (detalle_id, constancia_id, producto, cantidad, lote, fecha_vencimiento)
CREATE TABLE DETALLE_CONSTANCIA (
    detalle_constancia_id NUMBER PRIMARY KEY,
    constancia_id NUMBER NOT NULL,
    codigo_de_id_producto NUMBER NOT NULL,
    cantidad_recibida NUMBER NOT NULL CHECK (cantidad_recibida > 0),
    lote VARCHAR2(30) NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    CONSTRAINT fk_dc_constancia FOREIGN KEY (constancia_id) REFERENCES CONSTANCIA_RECEPCION(constancia_id),
    CONSTRAINT fk_dc_producto FOREIGN KEY (codigo_de_id_producto) REFERENCES PRODUCTO(codigo_de_id_producto)
);

-- [NUEVA] Atributos tomados del diccionario de datos.
-- [VERIFICAR] Las FK a CONSTANCIA_RECEPCION y PERSONAL deben coincidir con la Vista 1 / Vista 2 del modelo logico.
CREATE TABLE REPORTE_DE_INCIDENCIA (
    incidencia_id NUMBER PRIMARY KEY,
    constancia_id NUMBER NOT NULL,
    personal_id NUMBER NOT NULL,
    fecha_reporte DATE DEFAULT SYSDATE,
    descripcion VARCHAR2(255) NOT NULL,
    severidad VARCHAR2(20) NOT NULL CHECK (severidad IN ('BAJA', 'MEDIA', 'ALTA')),
    accion_tomada VARCHAR2(255),
    estado_incidencia VARCHAR2(20) DEFAULT 'ABIERTA' CHECK (estado_incidencia IN ('ABIERTA', 'EN_PROCESO', 'CERRADA')),
    CONSTRAINT fk_ri_constancia FOREIGN KEY (constancia_id) REFERENCES CONSTANCIA_RECEPCION(constancia_id),
    CONSTRAINT fk_ri_personal FOREIGN KEY (personal_id) REFERENCES PERSONAL(personal_id)
);

-- ---------------------------------------------------------------------------
-- 3. Vista 2: Inventario y Kardex
-- ---------------------------------------------------------------------------
CREATE TABLE KARDEX_MOVIMIENTO (
    kardex_id NUMBER PRIMARY KEY,
    codigo_de_id_producto NUMBER NOT NULL,
    tipo_movimiento VARCHAR2(20) NOT NULL CHECK (tipo_movimiento IN ('ENTRADA', 'SALIDA', 'AJUSTE')),
    cantidad NUMBER NOT NULL CHECK (cantidad > 0),
    fecha_movimiento DATE DEFAULT SYSDATE,
    saldo_resultante NUMBER,
    ubicacion_id NUMBER NOT NULL,
    personal_id NUMBER NOT NULL,
    CONSTRAINT fk_kardex_producto FOREIGN KEY (codigo_de_id_producto) REFERENCES PRODUCTO(codigo_de_id_producto),
    CONSTRAINT fk_kardex_ubicacion FOREIGN KEY (ubicacion_id) REFERENCES UBICACION_ALMACEN(ubicacion_id),
    CONSTRAINT fk_kardex_personal FOREIGN KEY (personal_id) REFERENCES PERSONAL(personal_id)
);

-- ---------------------------------------------------------------------------
-- 4. Vista 3: Pedido y picking
-- ---------------------------------------------------------------------------
CREATE TABLE ORDEN_DE_DESPACHO (
    orden_despacho_id NUMBER PRIMARY KEY,
    cliente_id NUMBER NOT NULL,
    fecha_solicitud DATE DEFAULT SYSDATE,
    estado VARCHAR2(20) DEFAULT 'PENDIENTE' CHECK (estado IN ('PENDIENTE', 'EN_PICKING', 'DESPACHADO', 'ANULADA')),
    direccion_entrega VARCHAR2(200) NOT NULL,
    CONSTRAINT fk_od_cliente FOREIGN KEY (cliente_id) REFERENCES CLIENTE(cliente_id)
);

-- [NUEVA] Orden segun el DML: (detalle_id, orden_despacho_id, producto, cantidad)
CREATE TABLE DETALLE_ORDEN_DESPACHO (
    detalle_od_id NUMBER PRIMARY KEY,
    orden_despacho_id NUMBER NOT NULL,
    codigo_de_id_producto NUMBER NOT NULL,
    cantidad_solicitada NUMBER NOT NULL CHECK (cantidad_solicitada > 0),
    CONSTRAINT fk_dod_od FOREIGN KEY (orden_despacho_id) REFERENCES ORDEN_DE_DESPACHO(orden_despacho_id),
    CONSTRAINT fk_dod_producto FOREIGN KEY (codigo_de_id_producto) REFERENCES PRODUCTO(codigo_de_id_producto)
);

CREATE TABLE PICKING_LIST (
    picking_id NUMBER PRIMARY KEY,
    orden_despacho_id NUMBER NOT NULL,
    personal_id NUMBER NOT NULL,
    fecha_picking DATE DEFAULT SYSDATE,
    estado VARCHAR2(20) DEFAULT 'EN_PROCESO' CHECK (estado IN ('EN_PROCESO', 'COMPLETADO')),
    CONSTRAINT fk_picking_od FOREIGN KEY (orden_despacho_id) REFERENCES ORDEN_DE_DESPACHO(orden_despacho_id),
    CONSTRAINT fk_picking_personal FOREIGN KEY (personal_id) REFERENCES PERSONAL(personal_id)
);

-- [NUEVA] Orden segun el DML: (detalle_id, picking_id, producto, lote, cantidad, ubicacion_id)
CREATE TABLE DETALLE_PICKING (
    detalle_picking_id NUMBER PRIMARY KEY,
    picking_id NUMBER NOT NULL,
    codigo_de_id_producto NUMBER NOT NULL,
    lote VARCHAR2(30) NOT NULL,
    cantidad_recogida NUMBER NOT NULL CHECK (cantidad_recogida > 0),
    ubicacion_id NUMBER NOT NULL,
    CONSTRAINT fk_dp_picking FOREIGN KEY (picking_id) REFERENCES PICKING_LIST(picking_id),
    CONSTRAINT fk_dp_producto FOREIGN KEY (codigo_de_id_producto) REFERENCES PRODUCTO(codigo_de_id_producto),
    CONSTRAINT fk_dp_ubicacion FOREIGN KEY (ubicacion_id) REFERENCES UBICACION_ALMACEN(ubicacion_id)
);

-- ---------------------------------------------------------------------------
-- 5. Vista 4: Despacho y entrega
-- ---------------------------------------------------------------------------
-- [NUEVA] Orden segun el DML: (guia_id, orden_despacho_id, transporte_id, fecha_emision,
--                              punto_partida, punto_llegada, estado)
CREATE TABLE GUIA_DE_REMISION (
    guia_id NUMBER PRIMARY KEY,
    orden_despacho_id NUMBER NOT NULL,
    transporte_id NUMBER NOT NULL,
    fecha_emision DATE DEFAULT SYSDATE,
    punto_partida VARCHAR2(200) NOT NULL,
    punto_llegada VARCHAR2(200) NOT NULL,
    estado VARCHAR2(20) DEFAULT 'EMITIDA' CHECK (estado IN ('EMITIDA', 'EN_TRANSITO', 'ENTREGADA', 'ANULADA')),
    CONSTRAINT fk_guia_od FOREIGN KEY (orden_despacho_id) REFERENCES ORDEN_DE_DESPACHO(orden_despacho_id),
    CONSTRAINT fk_guia_transporte FOREIGN KEY (transporte_id) REFERENCES TRANSPORTE(transporte_id)
);

-- [NUEVA] Atributos tomados del diccionario de datos.
-- [VERIFICAR] Las FK deben coincidir con la Vista 4 del modelo logico.
CREATE TABLE CONSTANCIA_DE_DESPACHO (
    despacho_id NUMBER PRIMARY KEY,
    orden_despacho_id NUMBER NOT NULL,
    transporte_id NUMBER NOT NULL,
    personal_id NUMBER NOT NULL,
    fecha_despacho DATE DEFAULT SYSDATE,
    hora_carga DATE,
    hora_salida DATE,
    CONSTRAINT fk_cd_od FOREIGN KEY (orden_despacho_id) REFERENCES ORDEN_DE_DESPACHO(orden_despacho_id),
    CONSTRAINT fk_cd_transporte FOREIGN KEY (transporte_id) REFERENCES TRANSPORTE(transporte_id),
    CONSTRAINT fk_cd_personal FOREIGN KEY (personal_id) REFERENCES PERSONAL(personal_id)
);

-- [NUEVA] Atributos tomados del diccionario de datos.
-- [VERIFICAR] La FK a ORDEN_DE_DESPACHO debe coincidir con la Vista 4 del modelo logico.
CREATE TABLE CONSTANCIA_DE_ENTREGA (
    entrega_id NUMBER PRIMARY KEY,
    orden_despacho_id NUMBER NOT NULL,
    fecha_entrega DATE DEFAULT SYSDATE,
    firmo_cliente VARCHAR2(100),
    estado VARCHAR2(20) DEFAULT 'ENTREGADO' CHECK (estado IN ('ENTREGADO', 'OBSERVADO', 'RECHAZADO')),
    CONSTRAINT fk_ce_od FOREIGN KEY (orden_despacho_id) REFERENCES ORDEN_DE_DESPACHO(orden_despacho_id)
);

-- Verificacion rapida: deben listarse 20 tablas
-- SELECT COUNT(*) FROM USER_TABLES;
