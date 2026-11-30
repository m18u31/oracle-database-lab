WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 180 PAGESIZE 100 FEEDBACK OFF
ALTER SESSION SET CONTAINER=FREEPDB1;
SELECT COUNT(*) AS usuarios_prueba FROM dba_users WHERE username='LAB4_PRUEBAS';
SELECT COUNT(*) AS tablespaces_prueba FROM dba_tablespaces WHERE tablespace_name='TBS_LAB4';
SELECT COUNT(*) AS datafiles_prueba FROM dba_data_files WHERE tablespace_name='TBS_LAB4';
SELECT (SELECT COUNT(*) FROM admin_academia.aca_estudiantes) AS estudiantes,
(SELECT COUNT(*) FROM admin_academia.aca_matriculas) AS matriculas FROM dual;
EXIT
