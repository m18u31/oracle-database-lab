WHENEVER SQLERROR EXIT FAILURE
SET SERVEROUTPUT ON
ALTER SESSION SET CONTAINER=FREEPDB1;
EXEC DBMS_APPLICATION_INFO.SET_MODULE('LAB4_H_CARGA','conteo');
DECLARE n NUMBER;
BEGIN
  FOR i IN 1..3 LOOP
    SELECT /* lab4_h_carga */ COUNT(*) INTO n
    FROM admin_academia.aca_matriculas a, admin_academia.aca_matriculas b
    WHERE a.matricula_id < 3000;
    DBMS_OUTPUT.PUT_LINE('Ronda '||i||': '||n);
  END LOOP;
END;
/
EXIT
