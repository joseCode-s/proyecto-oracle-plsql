SET SERVEROUTPUT ON;
DECLARE 
    v_costo_material NUMBER;
BEGIN
    v_costo_material := FN_COSTO_FICHA_VIGENTE(307,'30');
    IF v_costo_material = -1 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 307 no existe.');
    ELSIF v_costo_material = -2 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 307 no tiene la ficha vigente');
    ELSIF v_costo_material = -3 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 307 no tiene la talla solicitada');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Costo de materiales por par del modelo 307 talla 30: S/ '||v_costo_material);
    END IF;
        
    v_costo_material := FN_COSTO_FICHA_VIGENTE(999,'40');
    IF v_costo_material = -1 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 999 no existe.');
    ELSIF v_costo_material = -2 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 999 no tiene la ficha vigente');
    ELSIF v_costo_material = -3 THEN
        DBMS_OUTPUT.PUT_LINE('El modelo 999 no tiene la talla solicitada');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Costo de materiales por par del modelo 999 talla 40: S/ '||v_costo_material);
    END IF;
END;