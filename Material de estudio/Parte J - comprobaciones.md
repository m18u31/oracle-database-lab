# Parte J — archivos y plan de copia

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, J.1–J.3 y reto.
Evidencias: 20261130T153439Z_11-archivos.spool.log, 20261130T153433Z_11-archivos-so.script.log y 20261130T153508Z_11-plan-copia.script.log.

## Inventario y permisos

Se concedió SELECT sobre SYS.V_$DIAG_ALERT_EXT a C##OPS_RO con CONTAINER=ALL. El inventario se ejecutó con esa cuenta, sin errores.
La guía clasifica como base de datos los 16 datafiles, 3 tempfiles, 2 control files y 3 redo online.
Son relacionados el SPFILE, password file, redo archivado y ADR. TEMP se recrea; RMAN no respalda sus archivos, aunque un tar del volumen completo sí puede incluirlos.

## Rutas y hallazgos

- Los control files están en /opt/oracle/oradata/FREE, en el mismo volumen. No hay independencia de almacenamiento entre las dos copias.
- Hay tres grupos de redo de 200 MiB, con un miembro por grupo.
- academia01.dbf mide 104865792 bytes: 100 × 1048576 + 8192, un bloque de encabezado físico adicional.
- La carpeta $ORACLE_HOME/dbs enlaza a /opt/oracle/oradata/dbconfig/FREE/dbs. Allí están spfileFREE.ora (3584 bytes) y orapwFREE (2048 bytes).
- El script Linux del kit no los mostró: limita find a profundidad 3 y lista el enlace dbs sin seguirlo. La evidencia del plan resuelve cada archivo con readlink y mide con stat.
- El único montaje de datos inspeccionado es /opt/oracle/oradata. El ADR /opt/oracle/diag queda en la capa del contenedor: se puede perder el historial añadido al recrearlo, aunque reaparezcan entradas incluidas en la imagen.
- ARCHIVELOG está activo y la FRA sin configurar. Se verificaron físicamente los 28 archivados registrados, con 4954,747 MiB. Son archivos arch1_*.dbf directamente en dbs, no un subdirectorio arch.
- El alert log también muestra avisos Time stall / backward drift del 30/11. Se dejan anotados para revisar la sincronización temporal de Windows/WSL y el contenedor; no se atribuye una causa sin comprobarla.

## Reto: tamaño de una copia en frío

Suma de tamaños físicos, sin compresión, de los archivos pedidos por el enunciado:

| Tipo | MiB |
|---|---:|
| 16 datafiles | 5379,125000 |
| 2 control files | 35,843750 |
| 3 redo online | 600,001465 |
| SPFILE | 0,003418 |
| Password file | 0,001953 |
| Total | 6014,975586 |

Total exacto: 6307159040 bytes, aproximadamente 5,874 GiB.
Es una estimación de capacidad del inventario en línea, no una nueva copia consistente: para crear la copia en frío habría que cerrar limpiamente la base.
El total del reto excluye tempfiles, archivados, diagnósticos y otros archivos. El tar del volumen incluiría más contenido, especialmente los aproximadamente 4955 MiB de archivados, y la compresión cambiaría su tamaño.

RMAN respalda datafiles y puede incluir control file y SPFILE. No respalda los online redo logs ni los tempfiles; el password file se conserva aparte. Para recuperación, los archived logs necesarios se respaldan según la estrategia. No hay que borrar estos archivos por no formar parte de un backup set.

## Puntos de control

El password file sirve para autenticación administrativa remota, no almacena datos de usuario ni estructura física de la base.
El enlace de dbs mantiene la configuración en el volumen y permite reutilizarla tras recrear el contenedor.
Los tempfiles contienen trabajo temporal y se pueden recrear; eso no significa que los datos confirmados de una tabla se puedan omitir.

P16: B y D. Control files y online redo forman parte de la base.
P17: C en el escenario NOARCHIVELOG del enunciado. Mi base está en ARCHIVELOG y no debe confundirse con ese supuesto.

Estado final comprobado: Docker healthy y CDB/FREEPDB1 READ WRITE.
