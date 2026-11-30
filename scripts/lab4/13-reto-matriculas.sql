-- Reto L: prediccion antes de consultar AVG_ROW_LEN y BLOCKS.
WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 180 PAGESIZE 100 FEEDBACK OFF TAB OFF
ALTER SESSION SET CONTAINER=FREEPDB1;
PROMPT Estimacion previa R=36: ids 4+4+2, periodo 7, timestamp 11, cabecera y longitudes 8.
SELECT FLOOR((8192-96)*0.9/36) AS bfr_estimado,
       CEIL(60000/FLOOR((8192-96)*0.9/36)) AS bloques_estimados FROM dual;
EXEC DBMS_STATS.GATHER_TABLE_STATS('ADMIN_ACADEMIA','ACA_MATRICULAS')
SELECT num_rows,avg_row_len,blocks,pct_free,
 FLOOR((8192-96)*(1-pct_free/100)/avg_row_len) AS bfr_u3,
 CEIL(num_rows/FLOOR((8192-96)*(1-pct_free/100)/avg_row_len)) AS bloques_u3,
 ROUND(blocks*8192/(150*1048576),6) AS segundos_hdd
 FROM dba_tables WHERE owner='ADMIN_ACADEMIA' AND table_name='ACA_MATRICULAS';
SELECT COUNT(*) AS bloques_con_filas,MIN(n) AS min_filas,ROUND(AVG(n),2) AS media_filas,MAX(n) AS max_filas
 FROM (SELECT COUNT(*) n FROM admin_academia.aca_matriculas
 GROUP BY DBMS_ROWID.ROWID_BLOCK_NUMBER(ROWID,'BIGFILE'));
SELECT blocks AS bloques_asignados,extents FROM dba_segments
 WHERE owner='ADMIN_ACADEMIA' AND segment_name='ACA_MATRICULAS';
EXIT
