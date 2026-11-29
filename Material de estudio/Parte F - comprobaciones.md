# Parte F — parámetros y PFILE

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, F.1–F.3.

## Resultado

- Arranque con SPFILE; 564 parámetros visibles, 18 no predeterminados y 134 estáticos en esta instalación.
- MEMORY: open_cursors pasó a 400 en memoria; el SPFILE conservó 300.
- BOTH: open_cursors pasó a 500 en ambos; se restituyó 300.
- SPFILE: db_files pasó a 300 solo para el siguiente arranque; RESET eliminó esa entrada. El valor efectivo siguió siendo 200.
- Los rechazos ORA-02095, ORA-02097, ORA-62352 y ORA-65040 son los esperados en el ejercicio.
- FREEPDB1 admitió temporalmente open_cursors=350 y volvió a 300.
- Las capturas 07-estado-anterior.txt y 07-estado-posterior.txt coinciden para los parámetros afectados en memoria, SPFILE y PDB.
- Se conservó un PFILE previo. El PFILE final del SPFILE tiene 32 líneas y el generado desde memoria 122.
- Estado final: Docker healthy; CDB y FREEPDB1 READ WRITE.

## Propuesta de cambio del reto (no aplicada)

Solicitud: investigar ORA-01000 antes de elevar el límite open_cursors de 300 a 1000. El valor actual figura en el SPFILE y en memoria; debe identificarse la PDB y sesión afectadas.
Diagnóstico: medir cursores abiertos de las sesiones implicadas y comprobar si la aplicación cierra sus cursores.
Prueba: en el laboratorio, cambiar open_cursors a 1000 con SCOPE=MEMORY en la PDB afectada y reproducir la carga observando cursores y errores.
Si las medidas justifican el cambio persistente, usar SCOPE=BOTH en esa PDB; registrar que introduce una configuración específica de PDB.
Rollback: restaurar 300 en memoria y, si se persistió el cambio, eliminar la sobreescritura para volver a la herencia anterior del CDB.
Evidencias: valores anteriores y posteriores en memoria/SPFILE, métricas de la carga, errores y PFILE. Esta propuesta no se ha ejecutado.
