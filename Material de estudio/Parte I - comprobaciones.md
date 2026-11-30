# Parte I — contenedores, visibilidad y diccionario

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, apartados I.1–I.4 y reto.
Pruebas ejecutadas el 29/11/2026; cierre comprobado el 30/11/2026.

- SYS ve desde la raíz 4 datafiles de CDB$ROOT, 3 de PDB$SEED y 9 de FREEPDB1. Dentro de FREEPDB1 ve solo sus 9.
- V$LOG devuelve 3 grupos con CON_ID=0: el redo pertenece al conjunto de la CDB.
- LAB4_ANALISTA sin permisos no puede consultar datos de Academia ni DBA_TABLES.
- READ ANY TABLE ON SCHEMA admin_academia permite leer sus 3 tablas y los 20000 estudiantes, pero no Clínica ni ejecutar UPDATE.
- C##LAB4_AUDITOR sin CONTAINER_DATA ve 5 tablespaces desde la raíz. C##OPS_RO con CONTAINER_DATA=ALL ve 15: 5 de raíz y 10 de FREEPDB1.
- COMMON_USER_PREFIX=C##. Se observaron los errores esperados ORA-00942, ORA-01031, ORA-41900, ORA-65096, ORA-65094 y ORA-65025.
- PDB_LAB4 se creó desde la semilla, pasó de MOUNTED a READ WRITE y se eliminó tras cerrarla, incluyendo sus archivos.

## Verificación de cierre

No quedan PDB_LAB4, su directorio ni los cuatro nombres de usuarios de prueba.
Los datos siguen siendo 20000 estudiantes, 40 asignaturas y 60000 matrículas. La fila 101 sigue ACTIVO.
FREEPDB1 permanece READ WRITE y PDB$SEED READ ONLY. La sonda confirma READWRITE/READWRITE.

## Reto: acceso temporal a Clínica (diseño, no ejecutado)

Crearía un usuario local en FREEPDB1, porque solo necesita esa PDB:

```sql
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE USER auditor_clinica IDENTIFIED BY "<clave_temporal_segura>";
GRANT CREATE SESSION TO auditor_clinica;
GRANT READ ANY TABLE ON SCHEMA admin_clinica TO auditor_clinica;

-- Al terminar la semana:
REVOKE READ ANY TABLE ON SCHEMA admin_clinica FROM auditor_clinica;
REVOKE CREATE SESSION FROM auditor_clinica;
ALTER USER auditor_clinica ACCOUNT LOCK;
```

El permiso permite leer las tablas actuales y futuras de Clínica sin conceder escritura ni acceso a otros esquemas. Para cortar el acceso al terminar, también revisaría y cerraría sus sesiones abiertas: bloquear la cuenta no expulsa automáticamente las sesiones existentes.
