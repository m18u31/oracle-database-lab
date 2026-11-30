WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 240 PAGESIZE 100 FEEDBACK OFF
COLUMN spid FORMAT A10
COLUMN sql_text FORMAT A100
SELECT s.sid,s.serial#,s.status,p.spid,
       ROUND(p.pga_used_mem/1048576,2) AS pga_usada_mb,
       ROUND(p.pga_alloc_mem/1048576,2) AS pga_asignada_mb,
       SUBSTR(q.sql_text,1,100) AS sql_text
FROM v$session s JOIN v$process p ON p.addr=s.paddr
LEFT JOIN v$sql q ON q.sql_id=s.sql_id AND q.child_number=s.sql_child_number
WHERE s.module='LAB4_H_CARGA';
