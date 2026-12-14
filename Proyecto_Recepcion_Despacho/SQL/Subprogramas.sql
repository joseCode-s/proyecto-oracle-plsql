--Subprograma 1: SP_LISTAR_PRODUCTOS_MAESTRO
CREATE OR REPLACE PROCEDURE SP_LISTAR_PRODUCTOS_MAESTRO AS
BEGIN
    DBMS_OUTPUT.PUT_LINE('CODIGO | DESCRIPCION | STOCK | UNIDAD | ESTADO');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    FOR r IN (SELECT codigo_de_id_producto, descripcion, stock_, unidad_medida_, estado
              FROM PRODUCTO
              ORDER BY codigo_de_id_producto) LOOP
        DBMS_OUTPUT.PUT_LINE(r.codigo_de_id_producto || ' | ' || r.descripcion || ' | ' ||
                             r.stock_ || ' | ' || r.unidad_medida_ || ' | ' || r.estado);
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al listar productos: ' || SQLERRM);
END SP_LISTAR_PRODUCTOS_MAESTRO;
/
-- PROBAR SP_LISTAR_PRODUCTOS_MAESTRO ---------------------------------------------
EXEC SP_LISTAR_PRODUCTOS_MAESTRO;

--Subprograma 2: SP_CONSULTAR_CLIENTE
CREATE OR REPLACE PROCEDURE SP_CONSULTAR_CLIENTE (
    p_ruc_dni       IN  NUMBER,
    p_razon_social  OUT VARCHAR2,
    p_direccion     OUT VARCHAR2,
    p_telefono      OUT VARCHAR2,
    p_correo        OUT VARCHAR2
) AS
BEGIN
    SELECT razon_social_nombre, direccion, telefono, correo
      INTO p_razon_social, p_direccion, p_telefono, p_correo
      FROM CLIENTE
     WHERE ruc_dni = p_ruc_dni;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_razon_social := NULL;
        p_direccion    := NULL;
        p_telefono     := NULL;
        p_correo       := NULL;
        DBMS_OUTPUT.PUT_LINE('Advertencia: no existe un cliente con RUC/DNI ' || p_ruc_dni);
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al consultar cliente: ' || SQLERRM);
END SP_CONSULTAR_CLIENTE;
/
--PRUEBA DE SP_CONSULTAR_CLIENTE ----------------------------------------------------------
DECLARE
    v_razon_social VARCHAR2(200);
    v_direccion    VARCHAR2(200);
    v_telefono     VARCHAR2(50);
    v_correo       VARCHAR2(100);
BEGIN
    SP_CONSULTAR_CLIENTE(
        20987654321,
        v_razon_social,
        v_direccion,
        v_telefono,
        v_correo
    );

    DBMS_OUTPUT.PUT_LINE('Razon social: ' || v_razon_social);
    DBMS_OUTPUT.PUT_LINE('Direccion: ' || v_direccion);
    DBMS_OUTPUT.PUT_LINE('Telefono: ' || v_telefono);
    DBMS_OUTPUT.PUT_LINE('Correo: ' || v_correo);
END;
/



--Subprograma 3: SP_INSERTAR_PRODUCTO
CREATE OR REPLACE PROCEDURE SP_INSERTAR_PRODUCTO (
    p_codigo       IN NUMBER,
    p_descripcion  IN VARCHAR2,
    p_stock        IN NUMBER,
    p_unidad       IN VARCHAR2
) AS
    e_stock_invalido EXCEPTION;
BEGIN
    IF p_stock < 0 THEN
        RAISE e_stock_invalido;
    END IF;

    INSERT INTO PRODUCTO (codigo_de_id_producto, descripcion, stock_, unidad_medida_)
    VALUES (p_codigo, p_descripcion, p_stock, p_unidad);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Producto registrado correctamente: ' || p_codigo);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ya existe un producto con el codigo ' || p_codigo);
    WHEN e_stock_invalido THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: el stock inicial no puede ser negativo (' || p_stock || ')');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al insertar producto: ' || SQLERRM);
END SP_INSERTAR_PRODUCTO;
/
-- PRUEBAS SP_INSERTAR_PRODUCTO ---------------------------------------------------
-- 1. Caso exitoso (inserción normal con stock positivo)
EXEC SP_INSERTAR_PRODUCTO(1001, 'Producto de prueba', 50, 'UNIDAD');
-- 2. Caso exitoso en valor límite (stock inicial igual a 0, permitido por stock_ >= 0)
EXEC SP_INSERTAR_PRODUCTO(1002, 'Algodon Hidrofilo 500g', 0, 'Paquete');
-- 3. Prueba de DUP_VAL_ON_INDEX (código de producto duplicado)
EXEC SP_INSERTAR_PRODUCTO(1001, 'Producto duplicado', 30, 'Caja');



--Subprograma 4: SP_ACTUALIZAR_UBICACION_ALMACEN
CREATE OR REPLACE PROCEDURE SP_ACTUALIZAR_UBICACION_ALMACEN (
    p_ubicacion_id     IN NUMBER,
    p_nueva_capacidad  IN NUMBER,
    p_nuevo_estado     IN VARCHAR2
) AS
    v_existe NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_existe
      FROM UBICACION_ALMACEN
     WHERE ubicacion_id = p_ubicacion_id;

    IF v_existe = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'La ubicacion ' || p_ubicacion_id || ' no existe.');
    END IF;

    UPDATE UBICACION_ALMACEN
       SET capacidad_maxima = p_nueva_capacidad,
           estado           = p_nuevo_estado
     WHERE ubicacion_id = p_ubicacion_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Ubicacion ' || p_ubicacion_id || ' actualizada correctamente.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al actualizar ubicacion: ' || SQLERRM);
END SP_ACTUALIZAR_UBICACION_ALMACEN;
/
-- PRUEBA SP_ACTUALIZAR_UBICACION_ALMACEN ------------------------------------------------------------
EXEC SP_ACTUALIZAR_UBICACION_ALMACEN(1, 500, 'DISPONIBLE');
--VERIFICAR EL CAMBIO CON EL SIGUIENTE SELECT:
SELECT *
FROM UBICACION_ALMACEN
WHERE UBICACION_ID = 1;
-- VER CON UN ID INEXISTENTE
EXEC SP_ACTUALIZAR_UBICACION_ALMACEN(9999, 500, 'A');




--Subprograma 5: SP_ANULAR_ORDEN_DESPACHO
CREATE OR REPLACE PROCEDURE SP_ANULAR_ORDEN_DESPACHO (
    p_orden_despacho_id IN NUMBER
) AS
    v_estado ORDEN_DE_DESPACHO.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado
      FROM ORDEN_DE_DESPACHO
     WHERE orden_despacho_id = p_orden_despacho_id;

    IF v_estado = 'DESPACHADO' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'No se puede anular la orden ' || p_orden_despacho_id || ': ya fue DESPACHADA.');
    END IF;

    UPDATE ORDEN_DE_DESPACHO
       SET estado = 'ANULADA'
     WHERE orden_despacho_id = p_orden_despacho_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Orden de despacho ' || p_orden_despacho_id || ' anulada correctamente.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: la orden de despacho ' || p_orden_despacho_id || ' no existe.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al anular orden: ' || SQLERRM);
END SP_ANULAR_ORDEN_DESPACHO;
/
-- PROBAR SP_ANULAR_ORDEN_DESPACHO ------------------------------------------------------
-- 1. Caso exitoso: anular la orden 12 (esta en estado PENDIENTE en el DML) 
EXEC SP_ANULAR_ORDEN_DESPACHO(12); 
-- COMPROBAR ANULACION
SELECT orden_despacho_id, estado 
FROM ORDEN_DE_DESPACHO 
WHERE orden_despacho_id = 12; 
-- 2. Caso de excepcion (-20002): 
--intentar anular la orden 11 (ya esta DESPACHADO) 
EXEC SP_ANULAR_ORDEN_DESPACHO(11); 
-- 3. Caso de excepcion (NO_DATA_FOUND): orden inexistente 
EXEC SP_ANULAR_ORDEN_DESPACHO(9999); 



--Subprograma 6: SP_REPORTE_MOVIMIENTOS_KARDEX
CREATE OR REPLACE PROCEDURE SP_REPORTE_MOVIMIENTOS_KARDEX (
    p_codigo_producto IN NUMBER
) AS
    v_descripcion  PRODUCTO.descripcion%TYPE;
    v_saldo        NUMBER := 0;
    v_total        NUMBER := 0;

    CURSOR c_kardex IS
        SELECT kardex_id, tipo_movimiento, cantidad, fecha_movimiento, saldo_resultante
          FROM KARDEX_MOVIMIENTO
         WHERE codigo_de_id_producto = p_codigo_producto
         ORDER BY fecha_movimiento, kardex_id;

    r_mov c_kardex%ROWTYPE;
BEGIN
    SELECT descripcion INTO v_descripcion
      FROM PRODUCTO
     WHERE codigo_de_id_producto = p_codigo_producto;

    DBMS_OUTPUT.PUT_LINE('KARDEX DEL PRODUCTO ' || p_codigo_producto || ' - ' || v_descripcion);
    DBMS_OUTPUT.PUT_LINE('ID | FECHA | TIPO | CANTIDAD | SALDO ACUMULADO | SALDO REGISTRADO');

    OPEN c_kardex;
    LOOP
        FETCH c_kardex INTO r_mov;
        EXIT WHEN c_kardex%NOTFOUND;

        v_total := v_total + 1;
        IF r_mov.tipo_movimiento = 'ENTRADA' THEN
            v_saldo := v_saldo + r_mov.cantidad;
        ELSIF r_mov.tipo_movimiento = 'SALIDA' THEN
            v_saldo := v_saldo - r_mov.cantidad;
        ELSE
            v_saldo := NVL(r_mov.saldo_resultante, v_saldo);
        END IF;

        DBMS_OUTPUT.PUT_LINE(r_mov.kardex_id || ' | ' ||
                             TO_CHAR(r_mov.fecha_movimiento, 'DD/MM/YYYY') || ' | ' ||
                             r_mov.tipo_movimiento || ' | ' || r_mov.cantidad || ' | ' ||
                             v_saldo || ' | ' || r_mov.saldo_resultante);
    END LOOP;
    CLOSE c_kardex;

    IF v_total = 0 THEN
        DBMS_OUTPUT.PUT_LINE('El producto no tiene movimientos registrados.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Error: el producto ' || p_codigo_producto || ' no existe.');
    WHEN OTHERS THEN
        IF c_kardex%ISOPEN THEN
            CLOSE c_kardex;
        END IF;
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error en el reporte de kardex: ' || SQLERRM);
END SP_REPORTE_MOVIMIENTOS_KARDEX;
/
-- PRUEBA SP_REPORTE_MOVIMIENTOS_KARDEX ---------------------------------------------
EXEC SP_REPORTE_MOVIMIENTOS_KARDEX(1001);
EXEC SP_REPORTE_MOVIMIENTOS_KARDEX(9999);
EXEC SP_REPORTE_MOVIMIENTOS_KARDEX(1);
EXEC SP_REPORTE_MOVIMIENTOS_KARDEX(2);

--Subprograma 7: TRG_ACTUALIZAR_STOCK_KARDEX
CREATE OR REPLACE TRIGGER TRG_ACTUALIZAR_STOCK_KARDEX
AFTER INSERT ON KARDEX_MOVIMIENTO
FOR EACH ROW
BEGIN
    IF :NEW.tipo_movimiento = 'ENTRADA' THEN
        UPDATE PRODUCTO
           SET stock_ = stock_ + :NEW.cantidad
         WHERE codigo_de_id_producto = :NEW.codigo_de_id_producto;
    ELSIF :NEW.tipo_movimiento = 'SALIDA' THEN
        UPDATE PRODUCTO
           SET stock_ = stock_ - :NEW.cantidad
         WHERE codigo_de_id_producto = :NEW.codigo_de_id_producto;
    END IF;
END TRG_ACTUALIZAR_STOCK_KARDEX;
/
-- PRUEBA TRG_ACTUALIZAR_STOCK_KARDEX---------------------------------------------
-- 1. Consultar estado inicial del producto 1001
SELECT codigo_de_id_producto, descripcion, stock_
FROM PRODUCTO
WHERE codigo_de_id_producto = 1001;

-- 2. Insertar movimiento de ENTRADA (+20) para disparar el trigger
INSERT INTO KARDEX_MOVIMIENTO (
    kardex_id,
    codigo_de_id_producto,
    ubicacion_id,
    personal_id,
    tipo_movimiento,
    cantidad,
    fecha_movimiento
)
VALUES (
    100,
    1001,
    1,
    101,
    'ENTRADA',
    20,
    SYSDATE
);

-- 3. Comprobar que stock_ aumento en 20 unidades
SELECT codigo_de_id_producto, stock_
FROM PRODUCTO
WHERE codigo_de_id_producto = 1001;

-- 4. Comprobar que el movimiento quedo registrado en el Kardex
SELECT kardex_id,
       codigo_de_id_producto,
       ubicacion_id,
       personal_id,
       tipo_movimiento,
       cantidad,
       fecha_movimiento
FROM KARDEX_MOVIMIENTO
WHERE kardex_id = 100;





--Subprograma 8: SP_REGISTRAR_CONSTANCIA_RECEPCION
CREATE OR REPLACE PROCEDURE SP_REGISTRAR_CONSTANCIA_RECEPCION (
    p_constancia_id    IN NUMBER,
    p_orden_compra_id  IN NUMBER,
    p_personal_id      IN NUMBER,
    p_observaciones    IN VARCHAR2
) AS
    v_estado      ORDEN_DE_COMPRA.estado%TYPE;
    v_recepciones NUMBER;
BEGIN
    SELECT estado INTO v_estado
      FROM ORDEN_DE_COMPRA
     WHERE orden_compra_id = p_orden_compra_id;

    SELECT COUNT(*) INTO v_recepciones
      FROM CONSTANCIA_RECEPCION
     WHERE orden_compra_id = p_orden_compra_id;

    IF v_recepciones > 0 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'La orden de compra ' || p_orden_compra_id || ' ya tiene una recepcion registrada.');
    END IF;

    INSERT INTO CONSTANCIA_RECEPCION (constancia_id, orden_compra_id, personal_id, fecha_recepcion, observaciones)
    VALUES (p_constancia_id, p_orden_compra_id, p_personal_id, SYSDATE, p_observaciones);

    UPDATE ORDEN_DE_COMPRA
       SET estado = 'RECIBIDA'
     WHERE orden_compra_id = p_orden_compra_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Constancia ' || p_constancia_id || ' registrada. Orden de compra ' ||
                         p_orden_compra_id || ' marcada como RECIBIDA.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ya existe la constancia ' || p_constancia_id);
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: la orden de compra ' || p_orden_compra_id || ' no existe.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al registrar la constancia: ' || SQLERRM);
END SP_REGISTRAR_CONSTANCIA_RECEPCION;
/

-- PRUEBA SP_REGISTRAR_CONSTANCIA_RECEPCION ---------------------------------------------

EXEC SP_REGISTRAR_CONSTANCIA_RECEPCION(2, 11, 101, 'Recepcion completa y conforme');
-- comprobamos que se inserto y actualizó la orden
SELECT *
FROM CONSTANCIA_RECEPCION
WHERE CONSTANCIA_ID = 2;

SELECT ORDEN_COMPRA_ID, ESTADO
FROM ORDEN_DE_COMPRA
WHERE ORDEN_COMPRA_ID = 11;
-- PROBAMOS EXCEPCION DE RECEPCION DUPLICADA
EXEC SP_REGISTRAR_CONSTANCIA_RECEPCION(3,11,101,'Segunda recepcion');





--Subprograma 9: TRG_AUDITORIA_HORARIO_KARDEX
CREATE OR REPLACE TRIGGER TRG_AUDITORIA_HORARIO_KARDEX
BEFORE INSERT OR UPDATE OR DELETE ON KARDEX_MOVIMIENTO
BEGIN
    IF TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') = 'SUN' THEN
        RAISE_APPLICATION_ERROR(-20004,
            'Operacion denegada: no se permite modificar el Kardex en dias no laborables.');
    END IF;
END TRG_AUDITORIA_HORARIO_KARDEX;
/

-- PRUEBA TRG_AUDITORIA_HORARIO_KARDEX---------------------------------------------
--Primero comprobamos que dia es hoy en el oracle
SELECT TO_CHAR(SYSDATE, 'DAY', 'NLS_DATE_LANGUAGE=SPANISH')
FROM DUAL;
--LUEGO PROBAMOS EL INSERT, SI HOY NO ES DOMINGO, EL TRIGGER PERMITIRA CONTINUAR, PERO SI ES DOMINGO ENTONCES BLOQUEARÁ
--LA OPERACION CON EL ERROR 20004
INSERT INTO KARDEX_MOVIMIENTO (
    kardex_id,
    codigo_de_id_producto,
    tipo_movimiento,
    cantidad,
    fecha_movimiento,
    saldo_resultante,
    ubicacion_id,
    personal_id
)
VALUES (
    1, 1, 'ENTRADA', 10, SYSDATE, 510, 1, 101
);

--PROBAMOS EL UPDATE---------------
UPDATE KARDEX_MOVIMIENTO
SET cantidad = 60
WHERE kardex_id = 10;

--PROBAMOS EL DELETE---------------
DELETE FROM KARDEX_MOVIMIENTO
WHERE kardex_id = 10;








--Subprograma 10: SP_GENERAR_PICKING_LIST
CREATE OR REPLACE PROCEDURE SP_GENERAR_PICKING_LIST (
    p_picking_id         IN NUMBER,
    p_orden_despacho_id  IN NUMBER,
    p_personal_id        IN NUMBER
) AS
    v_estado ORDEN_DE_DESPACHO.estado%TYPE;
BEGIN
    SELECT estado INTO v_estado
      FROM ORDEN_DE_DESPACHO
     WHERE orden_despacho_id = p_orden_despacho_id;

    IF v_estado <> 'PENDIENTE' THEN
        RAISE_APPLICATION_ERROR(-20005,
            'La orden ' || p_orden_despacho_id || ' esta en estado ' || v_estado ||
            '; solo se procesan ordenes PENDIENTE.');
    END IF;

    INSERT INTO PICKING_LIST (picking_id, orden_despacho_id, personal_id, fecha_picking, estado)
    VALUES (p_picking_id, p_orden_despacho_id, p_personal_id, SYSDATE, 'EN_PROCESO');

    UPDATE ORDEN_DE_DESPACHO
       SET estado = 'EN_PICKING'
     WHERE orden_despacho_id = p_orden_despacho_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Picking list ' || p_picking_id || ' generada para la orden ' ||
                         p_orden_despacho_id || '.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ya existe la picking list ' || p_picking_id);
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: la orden de despacho ' || p_orden_despacho_id || ' no existe.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error al generar la picking list: ' || SQLERRM);
END SP_GENERAR_PICKING_LIST;
/
-- PROBAR SP_GENERAR_PICKING_LIST -------------------------------------------------------

-- 1. Prueba de DUP_VAL_ON_INDEX: picking_id = 10 ya existe en el DML y la orden 10 sigue PENDIENTE
EXEC SP_GENERAR_PICKING_LIST(10, 10, 102);

-- 2. Caso exitoso: genera la picking list 1 y cambia la orden 10 a EN_PICKING
EXEC SP_GENERAR_PICKING_LIST(1, 10, 102);

-- Comprobamos que se genero la picking list (estado = 'EN_PROCESO')
SELECT *
FROM PICKING_LIST
WHERE PICKING_ID = 1;

-- Comprobamos que cambio el estado de la orden 10 (estado = 'EN_PICKING')
SELECT ORDEN_DESPACHO_ID, ESTADO
FROM ORDEN_DE_DESPACHO
WHERE ORDEN_DESPACHO_ID = 10;

-- 3. Prueba de excepcion (-20005): orden que no esta PENDIENTE (la 11 esta DESPACHADO)
EXEC SP_GENERAR_PICKING_LIST(2, 11, 102);

-- 4. Prueba de excepcion (NO_DATA_FOUND): orden inexistente
EXEC SP_GENERAR_PICKING_LIST(3, 9999, 102);





