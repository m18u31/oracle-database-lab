WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 250 PAGESIZE 100 LONG 10000 FEEDBACK OFF
COLUMN message_text FORMAT A180
SELECT TO_CHAR(originating_timestamp,'YYYY-MM-DD HH24:MI:SS') AS fecha,message_text FROM v$diag_alert_ext
WHERE originating_timestamp > SYSTIMESTAMP - INTERVAL '1' DAY AND message_text LIKE '%ORA-%' ORDER BY originating_timestamp;
SELECT name FROM v$controlfile;
SELECT group#,COUNT(*) AS miembros FROM v$logfile GROUP BY group# ORDER BY group#;
EXIT
