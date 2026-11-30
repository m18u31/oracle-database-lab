# Parte H — procesos Oracle y Linux

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, H.1, H.2 y reto.

- La consulta Oracle conto 87 entradas de background y 54 SPID distintos. Algunas entradas corresponden a hilos compartiendo proceso Linux.
- La captura posterior de /proc conto 60 procesos con prefijo db_/ora_. Son capturas en momentos diferentes y con criterios diferentes; no deben forzarse a coincidir.
- LGWR: SPID 1487 en V$PROCESS y PID 1487 en /proc dentro del contenedor.
- PMON 1435, DBW0 1485, CKPT 1491, SMON 1493 y LREG 1509 tambien coinciden.
- Hay cuatro ARCn porque la base ya estaba en ARCHIVELOG; se ha conservado ese modo.
- El PID de docker top corresponde al anfitrion; para compararlo con SPID hay que consultar /proc dentro del contenedor.
- No se debe sumar el RSS de todos los procesos como memoria exclusiva: incluye paginas compartidas de la SGA.

## Reto: observar una consulta en ejecucion

Se ejecutaron tres rondas de COUNT(*) sobre el producto de ACA_MATRICULAS consigo misma, filtrando a.matricula_id < 3000, en una sesion SYSDBA etiquetada LAB4_H_CARGA.
Desde una segunda conexion SQLcl como C##OPS_RO se capturo:
- SID 55, SERIAL# 20021, estado ACTIVE.
- SPID 2848, confirmado mediante /proc como oracleFREE con LOCAL=YES y protocolo beq.
- PGA utilizada 3,57 MB; asignada 3,99 MB en el instante de observacion.
La consulta y el observador se guardan en 09-reto-carga.sql y 09-reto-observar.sql. Las cifras son instantaneas, no maximos ni una clasificacion global de consumo.
El bloque termino sin errores; su DBMS_OUTPUT no aparecio porque SET SERVEROUTPUT se habia establecido antes del cambio de contenedor. La captura de la segunda sesion acredita la ejecucion activa.
Estado final: Docker healthy; CDB y FREEPDB1 READ WRITE.
