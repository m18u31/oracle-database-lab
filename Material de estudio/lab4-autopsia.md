# Lab 4 — Informe de autopsia

Fuente del ejercicio: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante.docx, Parte N. Esta es la versión ampliada del kit que acordamos seguir para preparar el Lab 5.

He ejecutado la autopsia con C##OPS_RO. Las comprobaciones adicionales de mensajes y rutas se han hecho como SYSDBA, solo mediante SELECT.

## Estado observado

FREE está OPEN y ACTIVE, en ARCHIVELOG y READ WRITE, con FORCE LOGGING=YES y Flashback=NO. FREEPDB1 está READ WRITE y PDB$SEED READ ONLY. La versión es 23.26.3.0.0.

La SGA máxima mostrada es 1529 MiB; shared pool 752 MiB y buffer cache 736 MiB. La PGA objetivo es 512 MiB y la asignada en ese momento 464 MiB. Estos valores pueden cambiar.

Hay 16 datafiles (5379 MiB), 3 tempfiles (124 MiB), 2 control files (36 MiB redondeados) y 3 miembros de redo (600 MiB). El catálogo muestra 28 archivados no marcados como borrados, unos 4955 MiB; esa consulta por sí sola no comprueba físicamente su existencia.

## Hallazgos

| Sección | Evidencia exacta | Riesgo | Acción propuesta | Prioridad |
|---|---|---|---|---|
| 1 y 4 | ARCHIVELOG, db_recovery_file_dest vacío y tamaño 0 | Los archivados necesitan seguimiento de espacio y una política de copias; ARCHIVELOG solo no garantiza recuperación | Configurar FRA y revisar copias y retención en el Lab 5 | Alta |
| 4 y detalle | control01.ctl y control02.ctl en /opt/oracle/oradata/FREE; grupos de redo 1, 2 y 3 con un miembro cada uno | Las copias de control comparten almacenamiento; cada grupo de redo tiene una sola copia | Multiplexar según el Lab 5 y distinguir copias de archivos de almacenamiento realmente independiente | Alta |
| J y 4 | diagnostic_dest=/opt/oracle; ADR fuera del volumen de datos según el inventario de J | Se puede perder el historial al recrear el contenedor | Persistir diagnósticos o enviarlos a un sistema externo | Media |
| 6 | ALTURA_MAX vacía para CLINICA, FINTECH, LOGISTICA y RETAIL | Faltan estadísticas útiles para evaluar sus índices; no se demuestra por ello un fallo actual | Revisar estadísticas de esos objetos y recogerlas cuando corresponda | Media |
| 6 | ADMIN_ACADEMIA: 2 índices con CF mayor que la mitad de NUM_ROWS; 0 no válidos | Algunos accesos por rango pueden costar muchas lecturas | Medir consultas y agrupamiento en el Lab 5 antes de cambiar índices | Baja |
| 10 | 4 ORA-00800, argumentos Set Priority Failed, procesos VKTM y LGWR | El arranque no consigue aplicar la prioridad solicitada; puede afectar al comportamiento | Revisar trazas y configuración del sistema si se repite; no ocultarlo automáticamente | Media |

TBS_ACADEMIA usa el 2,3 % de su máximo de 1024 MiB y los otros cuatro tablespaces de negocio el 0,6 %. Ningún índice de negocio aparece no válido. La consulta de usuarios propios con DBA no devuelve filas. Los porcentajes son respecto al máximo que presenta la vista, no al espacio libre real del disco.

## Alert log: interpretar antes de actuar

La autopsia devuelve seis mensajes ORA- en las últimas 24 horas. No equivalen necesariamente a seis incidentes independientes.

- Cuatro ORA-00800 corresponden a prioridad de procesos durante los arranques. Oracle indica revisar trazas y configuración; el error no provocó la caída de la instancia. [Documentación oficial](https://docs.oracle.com/en/error-help/db/ora-00800/).
- ORA-65025 aparece al intentar borrar PDB_LAB4 sin cerrarla. Pertenece a la prueba de I; la verificación final confirma que ya no existe. [Documentación oficial](https://docs.oracle.com/en/error-help/db/ora-65025/).
- ORA-959 aparece durante DROP TABLESPACE IF EXISTS tbs_lab4 a las 15:43:32, al comenzar L. Equivale al código ORA-00959 de tablespace inexistente. El prechequeo confirmó que no existía y el script continuó correctamente. No indica que falte un tablespace de negocio. [Documentación oficial](https://docs.oracle.com/en/error-help/db/ora-00959/).

No he aplicado los cambios de configuración propuestos: son acciones para el Lab 5 o para una revisión del entorno.

## Verificación final

16-verificacion-final.sh terminó con código 0 y RESULTADO: TODO OK. Confirma backup lab3-final íntegro, cinco tablespaces de negocio, datos 20000/40/60000, parámetros restaurados, permisos de observabilidad, evidencias 00–15 y ausencia de objetos de prueba. Esto comprueba los criterios del laboratorio; no sustituye a una auditoría de producción.

## Resumen para alguien no técnico

La base funciona y conserva los datos esperados; todas las comprobaciones finales del laboratorio han pasado.
La protección de los archivos y la gestión del espacio de recuperación todavía pueden mejorarse.
El Lab 5 servirá para trabajar esas mejoras y comprobar cómo recuperar el servicio ante fallos.

## Evidencias

- docs/bitacora/lab4/evidencia/spool/20261130T192808Z_15-autopsia-instancia.spool.log
- docs/bitacora/lab4/evidencia/script/20261130T192812Z_16-verificacion-final.script.log
- docs/bitacora/lab4/evidencia/script/20261130_15-detalle-hallazgos.script.log
