# Parte E — instancia, arranque y alert log

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, apartados E.1–E.4.
Evidencias: docs/bitacora/lab4/evidencia/, archivos 05 y 06.

- Se completó el prerrequisito pendiente de la Parte B: C##OPS_RO, con contraseña local en config/.env (ignorado por Git). Se verificó el acceso SQLcl como esa cuenta en CDB$ROOT.
- DBID: 1509902213; base FREE. El entorno ya estaba en ARCHIVELOG y se conservó ese modo.
- NOMOUNT: instancia STARTED; parámetros accesibles. ORA-01507 al consultar v$database: aún no se han abierto los control files.
- MOUNT: control files abiertos y 16 datafiles conocidos. ORA-01219 al consultar dba_tables: el diccionario requiere abrir los datafiles.
- OPEN: CDB y FREEPDB1 en READ WRITE. La PDB abrió automáticamente por su estado guardado.
- Verificación final: Docker healthy y READWRITE/READWRITE.

## Parte del reinicio

La parada se solicitó el 29/11/2026 a las 21:24:21.182884 UTC (22:24:21 en Europe/Warsaw).
La siguiente marca tras Completed: ALTER DATABASE OPEN es 21:24:35.584279 UTC: aproximadamente 14,4 segundos desde la petición de parada hasta la apertura completa.
El log registra el cierre limpio y la exclusión de PDB 2 y 3 de Crash Recovery por estar cerradas limpiamente; esas líneas no demuestran por sí solas una recuperación de instancia aplicada.
Durante este reinicio aparecen ORA-00800 [Set Priority Failed] para VKTM y LGWR, clasificados por la guía como avisos conocidos del contenedor.
El extracto amplio también contiene ORA-07427 y ORA-27300/1/2/3 por chdir(): están fechados en julio, no en este reinicio. No se clasifican como avisos benignos; habría que investigarlos si reaparecen.
