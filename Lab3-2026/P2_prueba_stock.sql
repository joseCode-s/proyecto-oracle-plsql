SET SERVEROUTPUT ON;
DECLARE 
    v_stock NUMBER;
BEGIN 
    v_stock := FN_STOCK_DISPONIBLE('MP-001');
    
    IF v_stock = -1 THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con codigo MP-001 no existe');
    ELSIF v_stock = -2 THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con codigo MP-001 esta inactiva');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Stock disponible de MP-001: '||v_stock);
    END IF;
    
    v_stock := FN_STOCK_DISPONIBLE('CAJ-ADU-001');
    
    IF v_stock = -1 THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con codigo CAJ-ADU-001 no existe');
    ELSIF v_stock = -2 THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con codigo CAJ-ADU-001 esta inactiva');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Stock disponible de CAJ-ADU-001: '||v_stock);
    END IF;
END;