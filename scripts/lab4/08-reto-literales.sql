-- Parte G: detectar familias SQL con mas de 50 textos distintos.
-- FORCE_MATCHING_SIGNATURE agrupa sentencias equivalentes salvo literales.
WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 220 PAGESIZE 100 FEEDBACK OFF
COLUMN firma FORMAT A22
COLUMN ejemplo FORMAT A95
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT TO_CHAR(force_matching_signature) AS firma,
       COUNT(DISTINCT sql_id) AS textos_distintos,
       COUNT(*) AS cursores_hijos,
       SUM(executions) AS ejecuciones,
       ROUND(SUM(sharable_mem)/1024) AS kb_shared_pool,
       MIN(SUBSTR(sql_text,1,95)) AS ejemplo
FROM v$sql
WHERE force_matching_signature <> 0
GROUP BY force_matching_signature
HAVING COUNT(DISTINCT sql_id) > 50
ORDER BY textos_distintos DESC;
EXIT
