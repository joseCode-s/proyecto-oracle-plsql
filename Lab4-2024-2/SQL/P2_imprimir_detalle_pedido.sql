SET SERVEROUTPUT ON
CREATE OR REPLACE PROCEDURE sp_imprimir_detalle_pedido (
    p_id_pedido IN ORDEN_PEDIDO.ID_ORDEN_PEDIDO%TYPE
) IS
    v_fecha_registro DATE;
    v_fecha_entrega DATE;
    
    CURSOR C_DETALLE IS 
        SELECT DOP.ID_TIPO_BUS, T.NOMBRE, DOP.CANTIDAD, DOP.PRECIO_VENTA_UNITARIO
        FROM DETALLE_ORD_PEDIDO DOP, TIPO_BUS T
        WHERE DOP.ID_ORDEN_PEDIDO=p_id_pedido AND
              DOP.ID_TIPO_BUS=T.ID_TIPO_BUS;
BEGIN
    SELECT FECHA_REGISTRO, FECHA_ENTREGA 
    INTO  v_fecha_registro, v_fecha_entrega
    FROM ORDEN_PEDIDO
    WHERE ID_ORDEN_PEDIDO=p_id_pedido;
    
    DBMS_OUTPUT.PUT_LINE('Pedido Nro: '||p_id_pedido);
    DBMS_OUTPUT.PUT_LINE('Fecha Registro: '||v_fecha_registro);
    DBMS_OUTPUT.PUT_LINE('Fecha Entrega: '||v_fecha_entrega);
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Detalle de Articulos');
    DBMS_OUTPUT.PUT_LINE('**********************************************************************');
    DBMS_OUTPUT.PUT_LINE('ID TIPO BUS - NOMBRE TIPO BUS - CANTIDAD - PRECIO VENTA UNITARIO');
    DBMS_OUTPUT.PUT_LINE('**********************************************************************');
    
    --FOR
    FOR r IN C_DETALLE LOOP
        DBMS_OUTPUT.PUT_LINE(r.ID_TIPO_BUS||' - '||r.NOMBRE||' - '||
        r.CANTIDAD||' - '||r.PRECIO_VENTA_UNITARIO);
    END LOOP;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('El pedido no existe');
END;
EXEC sp_imprimir_detalle_pedido(10);
EXEC sp_imprimir_detalle_pedido(89);