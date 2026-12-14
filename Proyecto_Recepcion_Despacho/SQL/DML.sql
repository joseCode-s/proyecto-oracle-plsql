-- ============================================================================
-- DML COMPLETO - Datos de prueba (20 tablas) | Grupo 02 | Base de Datos 2026-2
-- Ejecutar DESPUES del DDL completo y ANTES de crear los triggers
-- (TRG_ACTUALIZAR_STOCK_KARDEX modificaria el stock y TRG_AUDITORIA_HORARIO_KARDEX
-- bloquearia inserciones en domingo).
-- Los datos de las 17 tablas originales no cambian; se agregan los de
-- REPORTE_DE_INCIDENCIA, CONSTANCIA_DE_DESPACHO y CONSTANCIA_DE_ENTREGA.
-- ============================================================================

-- 1. Maestros
INSERT INTO PERSONAL VALUES (101, 'Carlos Mendoza', 'Jefe de Almacen', 'cmendoza@andina.com.pe', 'ACTIVO');
INSERT INTO PERSONAL VALUES (102, 'Ana Torres', 'Operario de Picking', 'atorres@andina.com.pe', 'ACTIVO');
INSERT INTO PROVEEDOR VALUES (201, 20123456789, 'DEXZA MEDICA S.A.C.', 'Luis Gomez', '987654321');
INSERT INTO CLIENTE VALUES (301, 20987654321, 'CLINICA SAN PABLO S.A.', 'Av. Encalada 1250, Surco', '912345678', 'compras@sanpablo.com.pe');
INSERT INTO PRODUCTO VALUES (1, 'Guantes de Nitrilo Talla M x100', 500, 'Caja', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (2, 'Alcohol Isopropilico 70% 1L', 200, 'Frasco', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (3, 'Mascarilla KN95 x50', 350, 'Caja', 'DISPONIBLE');
INSERT INTO UBICACION_ALMACEN VALUES (1, 'A', 'R1', 1, 1000, 'DISPONIBLE');
INSERT INTO UBICACION_ALMACEN VALUES (2, 'A', 'R1', 2, 800, 'DISPONIBLE');
INSERT INTO EMPRESA_TRANSPORTE VALUES (1, 'Transportes Médicos del Perú S.A.C.', 20554433221, 'contacto@transmed.com.pe');
INSERT INTO EMPRESA_TRANSPORTE VALUES (2, 'Logística Rápida Lima S.R.L.', 20667788991, 'operaciones@logirapida.com.pe');
INSERT INTO TRANSPORTE VALUES (1, 1, 'ABC-123', 'Jorge Luis Ramírez');
INSERT INTO TRANSPORTE VALUES (2, 2, 'XYZ-789', 'Miguel �?ngel Castro');

-- 2. Vista 1: Compras, recepcion e incidencias
INSERT INTO ORDEN_DE_COMPRA VALUES (10, 201, SYSDATE - 5, 'RECIBIDA');
INSERT INTO ORDEN_DE_COMPRA VALUES (11, 201, SYSDATE - 2, 'PENDIENTE');
INSERT INTO DETALLE_ORDEN_COMPRA VALUES (1, 10, 1, 300);
INSERT INTO DETALLE_ORDEN_COMPRA VALUES (2, 10, 2, 150);
INSERT INTO DETALLE_ORDEN_COMPRA VALUES (3, 11, 3, 200);
INSERT INTO CONSTANCIA_RECEPCION VALUES (1, 10, 101, SYSDATE - 4, 'Recepción conforme al 100%, empaques sellados.');
INSERT INTO DETALLE_CONSTANCIA VALUES (1, 1, 1, 300, 'LOT-GN-2026A', TO_DATE('2028-06-30', 'YYYY-MM-DD'));
INSERT INTO DETALLE_CONSTANCIA VALUES (2, 1, 2, 150, 'LOT-AI-2026B', TO_DATE('2027-12-31', 'YYYY-MM-DD'));
-- (incidencia_id, constancia_id, personal_id, fecha_reporte, descripcion, severidad, accion_tomada, estado_incidencia)
INSERT INTO REPORTE_DE_INCIDENCIA VALUES (1, 1, 101, SYSDATE - 4, 'Etiqueta de lote ilegible en 3 frascos de alcohol isopropilico', 'BAJA', 'Reetiquetado con etiqueta interna de barras', 'CERRADA');

-- 3. Vista 2: Inventario y Kardex
-- Se usan IDs 10, 11 y 12 para dejar libre el ID 1 para la prueba en vivo.
INSERT INTO KARDEX_MOVIMIENTO VALUES (10, 1, 'ENTRADA', 300, SYSDATE - 4, 500, 1, 101);
INSERT INTO KARDEX_MOVIMIENTO VALUES (11, 2, 'ENTRADA', 150, SYSDATE - 4, 200, 2, 101);
INSERT INTO KARDEX_MOVIMIENTO VALUES (12, 1, 'SALIDA', 50, SYSDATE - 1, 450, 1, 102);

-- 4. Vista 3: Pedido y picking
-- La orden 10 queda en 'PENDIENTE' para probar SP_GENERAR_PICKING_LIST(1, 10, 102).
INSERT INTO ORDEN_DE_DESPACHO VALUES (10, 301, SYSDATE, 'PENDIENTE', 'Av. Encalada 1250, Surco');
INSERT INTO ORDEN_DE_DESPACHO VALUES (11, 301, SYSDATE - 2, 'DESPACHADO', 'Av. Encalada 1250, Surco');
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (1, 10, 1, 100);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (2, 10, 3, 50);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (3, 11, 1, 50);
-- Se usa ID 10 para dejar libre el ID 1 para la prueba en vivo.
INSERT INTO PICKING_LIST VALUES (10, 11, 102, SYSDATE - 2, 'COMPLETADO');
INSERT INTO DETALLE_PICKING VALUES (1, 10, 1, 'LOT-GN-2026A', 50, 1);

-- 5. Vista 4: Despacho y entrega
INSERT INTO GUIA_DE_REMISION VALUES (1, 11, 1, SYSDATE - 1, 'Almacén Central - Ate, Lima', 'Av. Encalada 1250, Surco', 'ENTREGADA');
-- (despacho_id, orden_despacho_id, transporte_id, personal_id, fecha_despacho, hora_carga, hora_salida)
INSERT INTO CONSTANCIA_DE_DESPACHO VALUES (1, 11, 1, 102, SYSDATE - 1, SYSDATE - 1 - 2/24, SYSDATE - 1 - 1/24);
-- (entrega_id, orden_despacho_id, fecha_entrega, firmo_cliente, estado)
INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (1, 11, SYSDATE - 1, 'Patricia Salas Rojas', 'ENTREGADO');

-- COMMIT;

-- Verificacion rapida: las 20 tablas deben tener al menos 1 fila
-- SELECT table_name, num_rows FROM USER_TABLES ORDER BY table_name;



-- ============================================================================
-- DATOS ADICIONALES PARA POWER BI
-- ============================================================================

-- 1. Maestros adicionales (Personal, Proveedores, Clientes, Productos, Ubicaciones)
INSERT INTO PERSONAL VALUES (103, 'Luis Paredes', 'Operario de Recepcion', 'lparedes@andina.com.pe', 'ACTIVO');
INSERT INTO PERSONAL VALUES (104, 'Maria Quispe', 'Supervisor de Calidad', 'mquispe@andina.com.pe', 'ACTIVO');

INSERT INTO PROVEEDOR VALUES (202, 20445566778, 'BIOSEGURIDAD PERU S.A.', 'Rosa Diaz', '984512369');
INSERT INTO PROVEEDOR VALUES (203, 20778899001, 'INSUMOS CLINICOS DEL SUR S.A.C.', 'Pedro Rojas', '976543210');

INSERT INTO CLIENTE VALUES (302, 20512345678, 'CLINICA INTERNACIONAL S.A.', 'Av. Garcilaso de la Vega 1420, Lima', '914567890', 'logistica@clinica.com.pe');
INSERT INTO CLIENTE VALUES (303, 20623456789, 'HOSPITAL NACIONAL REBAGLIATI', 'Av. Edgardo Rebagliati 490, Jesus Maria', '915678901', 'abastecimiento@rebagliati.gob.pe');
INSERT INTO CLIENTE VALUES (304, 20734567890, 'CLINICA RICARDO PALMA S.A.', 'Av. Javier Prado Este 1066, San Isidro', '916789012', 'compras@crp.com.pe');

INSERT INTO PRODUCTO VALUES (6, 'Jeringa Descartable 5ml x100', 420, 'Caja', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (7, 'Bata Quirurgica Esteril', 180, 'Unidad', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (8, 'Gasa Esteril 10x10cm x50', 260, 'Paquete', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (9, 'Termometro Infrarrojo Digital', 95, 'Unidad', 'DISPONIBLE');
INSERT INTO PRODUCTO VALUES (10, 'Gel Antibacterial 500ml', 310, 'Frasco', 'DISPONIBLE');

INSERT INTO UBICACION_ALMACEN VALUES (3, 'A', 'R2', 1, 900, 'LLENO');
INSERT INTO UBICACION_ALMACEN VALUES (4, 'B', 'R1', 1, 1200, 'DISPONIBLE');
INSERT INTO UBICACION_ALMACEN VALUES (5, 'B', 'R2', 2, 600, 'MANTENIMIENTO');

-- 2. Compras, Recepciones e Incidencias (variedad de severidad y estado)
INSERT INTO ORDEN_DE_COMPRA VALUES (12, 202, SYSDATE - 10, 'RECIBIDA');
INSERT INTO ORDEN_DE_COMPRA VALUES (13, 203, SYSDATE - 7, 'RECIBIDA');
INSERT INTO ORDEN_DE_COMPRA VALUES (14, 202, SYSDATE - 3, 'RECIBIDA');

INSERT INTO CONSTANCIA_RECEPCION VALUES (10, 12, 103, SYSDATE - 9, 'Ingreso con observaciones menores en empaque.');
INSERT INTO CONSTANCIA_RECEPCION VALUES (11, 13, 104, SYSDATE - 6, 'Faltante detectado en conteo fisico.');
INSERT INTO CONSTANCIA_RECEPCION VALUES (12, 14, 103, SYSDATE - 2, 'Lote proximo a vencer separado en cuarentena.');

INSERT INTO REPORTE_DE_INCIDENCIA VALUES (2, 10, 103, SYSDATE - 9, 'Cajas de jeringas humedecidas en transporte', 'MEDIA', 'Reposicion solicitada al proveedor', 'EN_PROCESO');
INSERT INTO REPORTE_DE_INCIDENCIA VALUES (3, 11, 104, SYSDATE - 6, 'Faltante de 20 batas quirurgicas en entrega', 'ALTA', 'Nota de credito en tramite', 'ABIERTA');
INSERT INTO REPORTE_DE_INCIDENCIA VALUES (4, 12, 104, SYSDATE - 2, 'Lote de gasas con vencimiento menor a 3 meses', 'ALTA', 'Separado en zona de cuarentena', 'ABIERTA');
INSERT INTO REPORTE_DE_INCIDENCIA VALUES (5, 10, 101, SYSDATE - 8, 'Error menor en rotulado de caja externa', 'BAJA', 'Reetiquetado interno completado', 'CERRADA');
INSERT INTO REPORTE_DE_INCIDENCIA VALUES (6, 11, 103, SYSDATE - 5, 'Sellado defectuoso en 5 frascos de gel', 'MEDIA', 'Merma registrada y reemplazada', 'CERRADA');

-- 3. Movimientos de Kardex (varias fechas, entradas, salidas y ajuste)
INSERT INTO KARDEX_MOVIMIENTO VALUES (20, 6, 'ENTRADA', 200, SYSDATE - 9, 420, 4, 103);
INSERT INTO KARDEX_MOVIMIENTO VALUES (21, 7, 'ENTRADA', 120, SYSDATE - 8, 180, 3, 103);
INSERT INTO KARDEX_MOVIMIENTO VALUES (22, 8, 'ENTRADA', 160, SYSDATE - 7, 260, 4, 104);
INSERT INTO KARDEX_MOVIMIENTO VALUES (23, 6, 'SALIDA', 80, SYSDATE - 6, 340, 4, 102);
INSERT INTO KARDEX_MOVIMIENTO VALUES (24, 9, 'ENTRADA', 60, SYSDATE - 6, 95, 1, 101);
INSERT INTO KARDEX_MOVIMIENTO VALUES (25, 10, 'ENTRADA', 180, SYSDATE - 5, 310, 2, 103);
INSERT INTO KARDEX_MOVIMIENTO VALUES (26, 7, 'SALIDA', 40, SYSDATE - 5, 140, 3, 102);
INSERT INTO KARDEX_MOVIMIENTO VALUES (27, 2, 'SALIDA', 60, SYSDATE - 4, 140, 2, 102);
INSERT INTO KARDEX_MOVIMIENTO VALUES (28, 3, 'SALIDA', 90, SYSDATE - 3, 260, 1, 102);
INSERT INTO KARDEX_MOVIMIENTO VALUES (29, 8, 'AJUSTE', 10, SYSDATE - 3, 250, 4, 104);
INSERT INTO KARDEX_MOVIMIENTO VALUES (30, 10, 'SALIDA', 70, SYSDATE - 2, 240, 2, 102);
INSERT INTO KARDEX_MOVIMIENTO VALUES (31, 9, 'SALIDA', 25, SYSDATE - 1, 70, 1, 102);

-- 4. Ordenes de Despacho, Detalles y Entregas (variedad de clientes y estados)
INSERT INTO ORDEN_DE_DESPACHO VALUES (12, 302, SYSDATE - 1, 'PENDIENTE', 'Av. Garcilaso de la Vega 1420, Lima');
INSERT INTO ORDEN_DE_DESPACHO VALUES (13, 303, SYSDATE - 2, 'EN_PICKING', 'Av. Edgardo Rebagliati 490, Jesus Maria');
INSERT INTO ORDEN_DE_DESPACHO VALUES (14, 302, SYSDATE - 6, 'DESPACHADO', 'Av. Garcilaso de la Vega 1420, Lima');
INSERT INTO ORDEN_DE_DESPACHO VALUES (15, 303, SYSDATE - 5, 'DESPACHADO', 'Av. Edgardo Rebagliati 490, Jesus Maria');
INSERT INTO ORDEN_DE_DESPACHO VALUES (16, 304, SYSDATE - 3, 'DESPACHADO', 'Av. Javier Prado Este 1066, San Isidro');
INSERT INTO ORDEN_DE_DESPACHO VALUES (17, 304, SYSDATE - 4, 'ANULADA', 'Av. Javier Prado Este 1066, San Isidro');
INSERT INTO ORDEN_DE_DESPACHO VALUES (18, 301, SYSDATE - 2, 'DESPACHADO', 'Av. Encalada 1250, Surco');
INSERT INTO ORDEN_DE_DESPACHO VALUES (19, 302, SYSDATE - 4, 'DESPACHADO', 'Av. Garcilaso de la Vega 1420, Lima');

INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (10, 12, 6, 80);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (11, 13, 7, 40);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (12, 14, 6, 80);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (13, 15, 7, 40);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (14, 15, 2, 60);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (15, 16, 3, 90);
INSERT INTO DETALLE_ORDEN_DESPACHO VALUES (16, 18, 10, 70);

INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (2, 14, SYSDATE - 5, 'Carlos Ruiz Vega', 'ENTREGADO');
INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (3, 15, SYSDATE - 4, 'Elena Morales Cruz', 'OBSERVADO');
INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (4, 16, SYSDATE - 2, 'Jorge Silva Paredes', 'ENTREGADO');
INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (5, 18, SYSDATE - 1, 'Patricia Salas Rojas', 'ENTREGADO');
INSERT INTO CONSTANCIA_DE_ENTREGA VALUES (6, 19, SYSDATE - 3, 'Carlos Ruiz Vega', 'RECHAZADO');

COMMIT;


