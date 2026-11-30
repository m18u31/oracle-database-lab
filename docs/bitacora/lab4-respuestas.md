# Lab 4 — Respuestas

**Nombre:** Miguel Ángel García Ogando
**Asignatura:** Administración de Bases de Datos
**Issue:** #7

> He preparado estas respuestas con la guía «P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante» y las evidencias de mi repositorio. Hay resultados guardados hasta la Parte N y la verificación final ha terminado con TODO OK. Los números del ejemplo del profesor no los presento como resultados míos.

## Preguntas de comprobación

### 1. ¿Por qué es consistente la copia? ¿Y si la base estuviera abierta?

Porque antes de copiar hice un `SHUTDOWN IMMEDIATE`. Oracle termina el cierre de forma ordenada, deshace lo que no estaba confirmado y deja los archivos consistentes. Después se detiene el contenedor y se copia el volumen.

Si copiara los archivos con la base abierta usando simplemente `tar`, podrían cambiar mientras se están copiando. Tendría archivos de momentos distintos y no podría dar por buena la copia. Para copiar una base abierta hay que usar un procedimiento preparado para ello, como RMAN.

**Evidencia:** [copia del Lab 3][backup], pasos 4 y 5: `Database closed`, `Database dismounted` y `ORACLE instance shut down`.

### 2. ¿Para qué sirven el manifiesto y SHA256SUMS?

El manifiesto me permite saber de qué copia se trata: etiqueta, fecha, contenedor, volumen, imagen y commit. `SHA256SUMS` guarda las huellas de los archivos para comprobar que no han cambiado ni se han dañado.

Antes de restaurar, el script comprueba que Docker responde y verifica esas sumas. Después muestra el manifiesto y pide confirmación, salvo que se haya indicado `--si`. La suma confirma la integridad de los archivos, pero no sustituye a una prueba de restauración.

**Fuente:** script `scripts/ops/restaurar-estado.sh`, pasos 1 y 2. Mi manifiesto indica `tipo=copia en frio consistente (SHUTDOWN IMMEDIATE)` y `archivos_fuera_del_volumen=0`.

### 3. RPO y RTO de mi copia

El RPO indica cuántos datos podemos aceptar perder, medidos como tiempo. Con mi copia `20261129T192836Z_lab3-final` puedo volver al estado que tenía la base cuando se cerró para copiarla. Los cambios posteriores no están en esa copia.

El RTO es el tiempo que tardaría en recuperar el servicio. **Todavía no he medido una restauración completa**, así que no tengo un RTO real. El manifiesto se escribió a las 19:34:16 UTC del 29/11/2026 y la copia ocupa 2,3 GB, pero ni esa hora ni el tamaño sirven para inventar el tiempo de restauración. Los 10 segundos de la sonda corresponden al arranque tras el backup, no a restaurarlo.

**Evidencia:** [log del backup][backup] y `backups/20261129T192836Z_lab3-final/manifiesto.txt`.

### 4. ¿Dónde quedaron los datafiles y por qué?

Oracle los creó con rutas dentro de `$ORACLE_HOME/dbs`, porque se usaron nombres relativos y `DB_CREATE_FILE_DEST` estaba vacío.

En mi equipo hay un detalle importante: `dbs` es un enlace a `/opt/oracle/oradata/dbconfig/FREE/dbs`. Por tanto, los archivos ya estaban físicamente dentro del volumen, aunque en una carpeta poco adecuada. No sería correcto decir que en mi caso se iban a perder necesariamente al borrar el contenedor.

Configurar `DB_CREATE_FILE_DEST` dentro del volumen y crear los tablespaces sin especificar un nombre de archivo permitiría usar OMF. No basta con fijar el parámetro y seguir pasando cualquier ruta relativa.

**Evidencia:** [diagnóstico inicial][diag], apartado B: `DENTRO del volumen, pero en carpeta no estándar`.

### 5. ¿Por qué RENAME DATAFILE no mueve el archivo?

Porque cambia la ruta que Oracle tiene registrada, pero no copia el archivo en Linux. Primero puse el tablespace en `OFFLINE NORMAL`, copié el archivo, cambié la referencia con `RENAME DATAFILE` y volví a ponerlo online. Solo después se podía quitar el original.

**Evidencia:** [reubicación][reubicar]: los cinco archivos aparecen en `FREE/FREEPDB1`, con `MAX_MB=1024`. El orden se ve en `03-reubicar-datafiles.sh`.

### 6. ¿Por qué crear V003 en vez de editar V000?

Porque V000 ya se había aplicado. Cambiarla ahora haría que el archivo dejara de representar lo que se ejecutó. V003 deja registrado el cambio nuevo.

Además, borrar una contraseña del texto no la elimina del historial de Git. Al pasar los usuarios a `NO AUTHENTICATION`, la contraseña antigua deja de servir aunque alguien la encuentre.

**Evidencia:** [V003][v003]: los cinco usuarios tienen `AUTHENTICATION_TYPE=NONE`. La [prueba de acceso][login] devuelve `ORA-01017`.

### 7. ¿Qué demuestra la prueba de persistencia?

Demuestra que puedo borrar el contenedor, crear otro con el mismo volumen y seguir teniendo los esquemas y los datos que había antes. Se hace después de revisar y reubicar los archivos para no dejar datos en la capa que se elimina con el contenedor.

En mi prueba había cinco esquemas y las tablas de Academia todavía estaban vacías. Antes y después salían 0 estudiantes. Los 20.000 estudiantes se cargaron más tarde con V002.

**Evidencia:** [prueba de persistencia][persistencia], apartados 1 y 4. Al final solo se publica el puerto 1521.

### 8. Tres datos de la instancia y tres de la base

De la instancia: nombre `FREE`, host `d6e67dee6d68` y arranque `2026-11-29 21:24:26`. Son datos del entorno que está funcionando.

De la base: DBID `1509902213`, nombre `FREE` y creación `2026-07-05`. La base sigue siendo la misma aunque reinicie la instancia o cambie el contenedor.

**Evidencia:** [instancia y base][instancia], apartados 1 y 2.

### 9. ¿Qué lee en NOMOUNT, MOUNT y OPEN?

En NOMOUNT lee los parámetros del SPFILE o PFILE y prepara memoria y procesos. En MOUNT abre los control files y conoce los archivos de la base. En OPEN abre los datafiles y los redo logs para poder trabajar normalmente.

En NOMOUNT, consultar `v$database` dio `ORA-01507`, porque todavía no había leído el control file. En MOUNT, consultar `dba_tables` dio `ORA-01219`, porque el diccionario está en archivos que aún no estaban abiertos.

**Evidencia:** [arranque por etapas][arranque], pasos 2, 3 y 4.

### 10. Diferencia entre v$parameter y v$spparameter

`v$parameter` muestra el valor efectivo y `v$spparameter` el que está guardado para el arranque. No tienen por qué coincidir.

Con `db_files`, en memoria seguía habiendo 200 mientras en el SPFILE escribí 300. Después hice `RESET`: desapareció el valor explícito del SPFILE y el valor efectivo continuó en 200.

**Evidencia:** [prueba de parámetros][parametros], paso 3.

### 11. ¿Por qué PROCESSES no cambia en memoria?

Porque en esta instalación ese cambio necesita reiniciar: afecta a estructuras preparadas al arrancar. Aunque la vista lo marque como `IMMEDIATE`, la prueba real lo rechaza. Para cambiarlo lo dejaría en el SPFILE y planificaría el reinicio.

**Evidencia:** [prueba de parámetros][parametros], paso 4: `ORA-02097` y `ORA-02095`.

### 12. ¿Qué modelo de memoria uso?

Uso ASMM para la SGA. Lo veo porque `memory_target=0`, `memory_size=0` y `sga_target=1536M`. Oracle reparte la SGA entre sus componentes. La PGA se gestiona aparte con un objetivo de 512 MB y un límite de 2 GB.

Que `db_cache_size` sea 0 no significa que no tenga caché: significa que no he fijado un mínimo con ese parámetro.

**Evidencia:** [memoria][memoria], apartado 1.

### 13. Lecturas lógicas, físicas y tasa de acierto

En frío obtuve 357 lecturas lógicas y 262 físicas. En caliente fueron 247 lógicas y 0 físicas. En ambas consultas salieron 17.600 estudiantes activos.

La segunda ronda ya encontró los bloques en caché. Su tasa de acierto, usando la fórmula del ejercicio, es `1 - 0/247 = 100 %`. En mi primera ronda las lógicas no coinciden con la segunda porque se mide también trabajo adicional de la sesión, como consultas internas del análisis inicial.

**Evidencia:** [experimento de caché][cache], paso 3.

### 14. Literales frente a variables de enlace

Con literales tuve 1.000 análisis duros. Con `:id` tuve uno. Al cambiar el literal cambia el texto SQL; con la variable de enlace se puede reutilizar la misma sentencia.

En `V$SQL` quedaron 1.000 cursores de literales, con 38.845 KB, frente a un cursor con bind y 39 KB. Los tiempos fueron 700 ms y 10 ms en esa ejecución. Son medidas de mi prueba, no tiempos garantizados.

**Evidencia:** [parse y PGA][parse], paso 1 y consulta de `V$SQL`.

### 15. SPID de LGWR y PID de Linux

LGWR tenía SPID 1487 en Oracle. En `/proc`, dentro del contenedor, apareció el PID 1487 como `db_lgwr_FREE`: era el mismo proceso.

`docker top` usa los PID del anfitrión, mientras que Oracle ve los del contenedor. Por eso no hay que comparar directamente esos dos números.

**Evidencia:** [procesos SQL][procesos] y [procesos Linux][procesosso], apartado 4.

### 16. ¿Por qué 16 datafiles desde la raíz y 9 desde FREEPDB1?

Desde la raíz, SYS ve los 4 de CDB$ROOT, los 3 de PDB$SEED y los 9 de FREEPDB1. Al entrar en FREEPDB1, la consulta queda limitada a esa PDB y devuelve solo sus 9 archivos.

**Evidencia:** [visibilidad de usuarios][usuarios], pasos 1 y 2.

### 17. ¿Por qué LAB4_ANALISTA recibe ORA-00942?

Porque no tiene permiso para consultar `DBA_TABLES`. Oracle puede responder como si el objeto no existiera para no mostrar información sobre objetos a los que ese usuario no tiene acceso.

Por eso, ante ese error, revisaría tanto los permisos como el contenedor actual.

**Evidencia:** [visibilidad de usuarios][usuarios], paso 3a.

### 18. Diferencia entre C##LAB4_AUDITOR y C##OPS_RO

Los dos pueden consultar el catálogo, pero el auditor de prueba no tiene `CONTAINER_DATA=ALL`. Desde la raíz solo ve datos de la raíz y los de toda la CDB, no las filas de FREEPDB1.

Para igualar esa visibilidad, conectado como administrador en la raíz, usaría:

```sql
ALTER USER c##lab4_auditor
SET CONTAINER_DATA = ALL CONTAINER = CURRENT;
```

**Evidencia:** [visibilidad de usuarios][usuarios], pasos 5 y 6: el auditor ve 5 tablespaces y OPS_RO aparece con `ALL_CONTAINERS=Y`.

### 19. Ventaja y riesgo del permiso de esquema

Me evita conceder permisos tabla por tabla y también cubre las tablas que se creen después en ese esquema. En la prueba pude leer las tres tablas de Academia, pero no Clínica ni hacer UPDATE.

El riesgo es precisamente que también da acceso a tablas futuras. Si luego añaden datos sensibles al mismo esquema, ese usuario podrá leerlos sin otro GRANT.

**Evidencia:** [visibilidad de usuarios][usuarios], paso 4.

### 20. COMMON_USER_PREFIX en mi base

Vale `C##`. Por eso crear `lab4_local` en la raíz dio `ORA-65096`: allí Oracle esperaba un usuario común con ese prefijo. En FREEPDB1 sí pude crearlo como usuario local.

**Evidencia:** [ciclo de vida de PDB][pdb], paso 3.

### 21. Archivos de la base y archivos relacionados

Según la clasificación del profesor, en mi base hay 16 datafiles, 3 tempfiles, 2 control files y 3 redo online. Los relacionados son el SPFILE, el password file, los redo archivados y los archivos del ADR.

El password file va en “relacionados” porque sirve para autenticar conexiones administrativas por red. No guarda las tablas ni la estructura física de la base. Los tempfiles sí entran en la clasificación de la base, aunque se recrean y RMAN no los respalda.

**Evidencia:** [inventario J][archivosJ], apartados 1–4.

### 22. Diferencia entre 100 MB y 104.865.792 bytes

Lo he comprobado en mi archivo academia01.dbf: Oracle muestra 100 MB y Linux 104.865.792 bytes. La cuenta es 100 × 1.048.576 + 8.192. El bloque extra corresponde al encabezado físico del archivo, no a datos añadidos a la tabla.

**Evidencia:** [inventario J][archivosJ] y [tamaños Linux][linuxJ].

### 23. Puntos únicos de fallo en control files y redo

Mis dos control files están en /opt/oracle/oradata/FREE y comparten el mismo volumen. Tener dos copias ahí no protege si se pierde el almacenamiento que contiene ambas.

Además, tengo tres grupos de redo de 200 MB, cada uno con un solo miembro. Cada grupo carece de otro miembro que cubra la pérdida del único archivo.

**Evidencia:** [inventario J][archivosJ], apartado 1, y [rutas y montaje][planJ]. Mi base está en ARCHIVELOG; no es el supuesto NOARCHIVELOG del ejemplo.

### 24. ¿Qué problema tiene el ADR fuera del volumen?

Que al recrear el contenedor puedo conservar la base y perder el historial añadido de errores y trazas. Después cuesta más averiguar qué pasó. Las entradas que vienen en la imagen pueden reaparecer, pero eso no recupera mi historial.

He comprobado que el ADR está en /opt/oracle/diag, mientras que el volumen se monta en /opt/oracle/oradata. Lo dejaría anotado para guardar los diagnósticos de forma persistente o enviarlos a un sistema de logs.

**Evidencia:** [tamaños Linux][linuxJ], apartado 4, y [montajes][planJ].

### 25. Descomponer el ROWID del estudiante 101

Mi ROWID es **AAAR21AAAAAAAMLAAF**. DBMS_ROWID devuelve el objeto **73141**, el archivo **16**, el bloque **779** y la posición **5** (se cuenta desde 0).

El objeto es ADMIN_ACADEMIA.ACA_ESTUDIANTES y el archivo es /opt/oracle/oradata/FREE/FREEPDB1/academia01.dbf. Como TBS_ACADEMIA es BIGFILE, uso ROWID_BLOCK_NUMBER(rowid, 'BIGFILE') y ROWID_TO_ABSOLUTE_FNO para obtener el archivo.

**Evidencia:** [consulta del bloque][bloqueK], apartado 4.

### 26. nrow, fsbo, fseo y avsp

En mi bloque, nrow=90: hay 90 entradas de filas. fsbo marca el comienzo del hueco libre y fseo su final. avsp es el espacio disponible.

La comprobación es **0x427 - 0xc6 = 0x361**, o en decimal, **1063 - 198 = 865 bytes**. Coincide con avsp.

En el reto, el bloque 1169 tiene 85 filas y quedan 826 bytes: 0x3f6 - 0xbc = 0x33a, es decir, 1014 - 188 = 826.

**Evidencias:** [estudiante 101][bloqueK] y [estudiante 19501][retoK].

### 27. ITL, Lck=90 y Flag --U-

La entrada 1 de mi ITL tiene --U- y Lck=90. La fila 101 lleva lb: 0x1, por lo que está asociada a esa entrada.

Según K.4, la transacción está confirmada, pero quedan marcas pendientes de limpieza. **No significa que haya 90 filas bloqueadas por una transacción activa.** Oracle deja parte de esa limpieza para un acceso posterior.

Si hago un UPDATE, Oracle tendrá que gestionar esas marcas y asociar la fila a la transacción nueva. No puedo asegurar solo con este volcado qué entrada elegirá: puede usar una disponible o reutilizar una que ya no esté activa. La entrada 2 aparece vacía.

En el reto también aparece --U-, pero con Lck=85.

**Evidencias:** [ITL del bloque 779][bloqueK] y [ITL del bloque 1169][retoK]. Fuente: guía v3, K.4.

### 28. ¿De dónde salen los 78 bytes?

Mis siete columnas ocupan 3 + 9 + 9 + 11 + 19 + 6 + 11 = 68 bytes de datos. Añado 3 bytes de cabecera y 7 para las longitudes: **3 + 7 + 68 = 78 bytes**, igual que tl: 78. Con los 2 bytes de su entrada en el directorio, consume **80 bytes**.

Los primeros siete bytes de FECHA_REGISTRO son 78 7e 0b 1d 16 16 25. Al quitar los desplazamientos de año y hora obtengo **29/11/2026 a las 21:21:36**. Los cuatro bytes restantes guardan la fracción de segundo.

Quedan 865 bytes. Otra fila de 80 dejaría 785, por debajo de los aproximadamente 809 que reserva PCTFREE 10 sobre 8088. Esto explica que Oracle pase a otro bloque aunque todavía quede espacio.

En el reto, la fila 19501 tiene 73 bytes de datos: con cabecera y longitudes son **83 bytes**, y con el directorio, 85.

**Evidencias:** [fila 101][bloqueK] y [fila 19501][retoK]. Fuente: guía v3, K.3–K.4.

### 29. Factor de bloqueo y número de bloques

Con mis datos de ACA_ESTUDIANTES:

    bfr = floor((8192 - 96) × 0,90 / 76) = 95 filas/bloque
    b = ceil(20000 / 95) = 211 bloques

La versión de la fórmula que añade cabecera de Oracle y directorio da 93 filas por bloque y 216 bloques. Al contar de verdad, tengo **231 bloques con filas**, una media de **86,6 filas**, **244 bloques bajo la HWM** y **256 asignados**.

No son medidas equivalentes. Las filas tienen tamaños distintos y no todos los bloques están llenos. Además, Oracle reserva espacio por extensiones. Por eso la fórmula sirve para estimar, pero no da exactamente el espacio real.

**Evidencia:** [medición de capacidad][capacidadL], pasos 1–3. Fuente: L.1–L.2.

### 30. Coste de cada lectura con 5a, 5b y 5c

En mi ejecución obtengo:

- **5a:** 400000 lecturas lógicas en 1210 ms de CPU: **3,03 µs por lectura**, con 4 lecturas por búsqueda.
- **5b:** 2825 lecturas físicas en 132,5 ms: **46,9 µs por lectura física**. Incluye CPU y demás trabajo de la prueba; no es solo latencia de disco.
- **5c:** 4597 bloques en **96,6 ms**, aproximadamente **21 µs por bloque**. Son 55 peticiones, 36 multibloque, y unos 84 bloques por petición de media. El script indica 372 MB/s; al dividir por 1048576, realmente usa MiB/s.

Leer esos mismos 4597 bloques uno a uno se estima en **215,6 ms**, unas 2,2 veces el recorrido secuencial. El umbral simplificado del índice en esta ejecución es **0,52 %**. Es una estimación con los supuestos de la guía, no una regla para cualquier consulta.

**Evidencia:** [medición de capacidad][capacidadL], paso 5.

### 31. Umbral para un HDD

Mi banco tiene 400000 filas y 4676 bloques, así que el script redondea bfr a **86**. Con el HDD hipotético de la guía (150 MiB/s y 5 ms de latencia):

    c_secuencial = 8192 / (150 × 1048576) = 52,08 µs
    c_aleatorio = 5000 µs
    cociente = 52,08 / 5000 = 0,010416
    umbral = 0,010416 / 86 × 100 = 0,0121 %

Por encima de ese porcentaje, el modelo favorece el recorrido completo, suponiendo accesos por índice dispersos. No he medido un HDD: es una predicción. Si se usan 150 MB/s decimales, sale aproximadamente 0,0127 %.

**Evidencia del bfr:** [banco de pruebas][capacidadL]. Fuente: L.3–L.4.

### 32. ¿Por qué hay lecturas físicas en microsegundos?

Porque vaciar la buffer cache de Oracle no vacía la caché de páginas de Linux. Un bloque que Oracle necesita leer puede seguir en la RAM del sistema operativo.

En mi prueba, la lectura física aleatoria salió a **46,9 µs**, pero no puedo usar ese dato como si fuera la latencia de un HDD. Mide este entorno y esta ejecución.

También distingo los eventos: db file sequential read es de un bloque; db file scattered read es multibloque a la buffer cache; direct path read evita esa caché y lleva los datos a buffers privados del proceso.

**Evidencia:** [medición de capacidad][capacidadL], pasos 5–6. Fuente: L.3.

### 33. Migración y encadenamiento

Una fila migra cuando crece y ya no cabe en su bloque original, aunque sí cabe entera en otro. En mi prueba, al ampliar el texto de una de cada cinco filas, **1000 de las 5000 filas migraron (20 %)**. ANALYZE dio CHAIN_CNT=1000 y LIST CHAINED ROWS listó esas 1000 filas.

La fila 2200 tenía su cabeza en el archivo 24, bloque 5643, ranura 0. En el volcado aparece fb: --H----- y nrid: 0x00001625.0: queda una cabeza que apunta al bloque **5669**, ranura **0**, del mismo archivo BIGFILE.

El encadenamiento es distinto: la fila necesita varias piezas. En ANCHA inserté una fila con unos 12000 bytes de texto, que no cabe en un bloque de 8 KiB, y otra corta. CHAIN_CNT salió **1**. Ese contador por sí solo no distingue migración de encadenamiento; aquí lo sé por cómo construí las pruebas.

**Evidencia:** [experimento de migración][migracionM], pasos 1–6. Fuente: guía v3, Parte M.

### 34. ¿De dónde sale 3,2 lecturas por búsqueda?

En mi prueba hice 1000 búsquedas y medí **3200 lecturas lógicas** y **200 continuaciones de fila**. Entre esas 1000 filas, una de cada cinco había migrado.

Una búsqueda normal cuesta 3 lecturas y una migrada añade otra:

    (800 × 3 + 200 × 4) / 1000 = 3,2 lecturas por búsqueda

Es un incremento de aproximadamente **6,7 %** frente a las 3000 lecturas del modelo sin migración. Son lecturas lógicas: no significa que se hagan siempre 3200 accesos al disco.

**Evidencia:** [medición de lecturas][migracionM], paso 4.

### 35. ¿Por qué MOVE deja el índice UNUSABLE?

Al mover la tabla cambian las ubicaciones de las filas y el índice conserva referencias a los ROWID anteriores. En mi ejecución, después de ALTER TABLE ... MOVE PCTFREE 20, PK_MIGRA quedó **UNUSABLE**. Tras ALTER INDEX ... REBUILD volvió a **VALID**.

Después de reorganizar, CHAIN_CNT bajó de **1000 a 0**. La tabla pasó de 58 a 63 bloques y PCTFREE quedó en 20: ahora se reserva más espacio para que las filas crezcan. Aumentar PCTFREE por sí solo no arreglaría las filas ya migradas.

El MOVE resolvió la migración de MIGRA. No haría que la fila de 12000 bytes de ANCHA cupiese en un bloque de 8 KiB. No probé MOVE ONLINE en este experimento.

Al terminar se borraron LAB4_PRUEBAS, TBS_LAB4 y su datafile. Los recuentos de negocio siguen en 20000 estudiantes y 60000 matrículas.

**Evidencias:** [MOVE y REBUILD][migracionM], pasos 7–8, y [comprobación de limpieza][limpiezaM].

### 36. Tres hallazgos de la autopsia

En mi base he comprobado estos tres:

- **FRA sin configurar**, aunque ARCHIVELOG ya está activo. db_recovery_file_dest está vacío y su tamaño es 0. Revisaría espacio, copias y retención, y configuraría la FRA en el Lab 5. Prioridad alta.
- **Dos control files en la misma carpeta y un miembro por cada uno de los tres grupos de redo.** Hay riesgo si falla ese almacenamiento o se pierde la única copia de un grupo. Trabajaría la multiplexación en el Lab 5. Prioridad alta.
- **ADR fuera del volumen de datos.** diagnostic_dest es /opt/oracle y el inventario de J sitúa los diagnósticos en la capa del contenedor. Se perderían al recrearlo. Los guardaría de forma persistente o centralizada. Prioridad media.

La autopsia muestra seis mensajes ORA- recientes: cuatro por prioridad de procesos, uno de la prueba de borrar una PDB abierta y otro al intentar borrar el tablespace de pruebas que aún no existía. No los cuento automáticamente como seis incidentes nuevos.

La verificación final dio **TODO OK**, con los datos 20000/40/60000 y sin objetos de prueba pendientes.

**Evidencia:** [autopsia][autopsiaN] y el informe lab4-autopsia.md, con riesgos, acciones y fuentes de los códigos.

### 37. ¿Por qué observar con C##OPS_RO y no SYSTEM?

Porque para consultar el estado no necesito los permisos de administración de SYSTEM. Con OPS_RO reduzco el daño que podría causar un comando equivocado.

Tiene acceso al catálogo y visibilidad de los contenedores, pero no se le han dado permisos para modificar las tablas de negocio, crear usuarios, parar la instancia o cambiar parámetros. Para leer una vista que no cubre su rol se le concede el permiso concreto cuando hace falta.

**Fuente y evidencia:** `02-cuenta-observabilidad.sql` y [creación de OPS_RO][ops].

### 38. ¿Qué exposiciones de contraseñas corrige el laboratorio?

La primera son las contraseñas literales guardadas en las migraciones y en el historial de Git. V003 las invalida convirtiendo los propietarios en cuentas de solo esquema.

La segunda es pasar la contraseña de SYS como argumento del proceso. El nuevo ejecutor usa `/ as sysdba` dentro del contenedor, sin ponerla en la línea de comandos.

**Evidencia:** [V003][v003], [rechazo del acceso antiguo][login] y `08-aplicar-migraciones.sh`.

## Preguntas tipo examen

Respondo con la letra y una explicación corta. Distingo las pruebas ejecutadas de los escenarios teóricos de la guía.

| Pregunta | Respuesta | Justificación |
|---|---|---|
| P1 | A y D | El cierre limpio permite una copia consistente que se puede restaurar y abrir. En [backup][backup] consta SHUTDOWN IMMEDIATE. |
| P2 | B | Hay que poner offline, copiar el archivo, actualizar la ruta y poner online. Parte C. |
| P-D1 | C | NO AUTHENTICATION impide usar una contraseña para iniciar sesión. En [V003][v003] aparece NONE. |
| P3 | A y C | El arranque pertenece a la instancia y la creación a la base. Se distinguen en [instancia][instancia]. |
| P4 | A y C | En NOMOUNT hay parámetros en memoria y se puede crear un control file; aún no está montada la base. Parte E. |
| P5 | B | Para cambiar a ARCHIVELOG se trabaja con la base montada, no abierta. Parte E. |
| P6 | B | Si se arrancó con SPFILE, el alcance por defecto de ese cambio es BOTH. Parte F. |
| P7 | C | PROCESSES no se modifica desde una PDB. Lo comprobé con ORA-65040 en [parámetros][parametros]. |
| P8 | A y C | Se arranca con un PFILE válido y se reconstruye el SPFILE. Parte F. |
| P9 | B | ASMM reparte la SGA y el tamaño fijado de la caché actúa como mínimo. Parte G. |
| P10 | A y D | En servidor dedicado, el área de ordenación y la memoria de sesión están en la PGA. Parte G. |
| P-G1 | B | Usar variables de enlace permite compartir el cursor: en mi [prueba][parse], 1 análisis duro frente a 1000. |
| P-G2 | B | La ordenación no cupo en memoria y necesitó varias pasadas por TEMP. En [PGA][parse] obtuve 6 PASSES. |
| P11 | C | En el COMMIT normal se espera a la escritura del redo por LGWR. Parte H. |
| P12 | B y D | PMON y SMON son procesos básicos; ambos aparecen en [procesos][procesos]. |
| P13 | B | Dentro de FREEPDB1 solo aparecen sus datafiles, con CON_ID=3. [Usuarios][usuarios], paso 2. |
| P14 | B | CONTAINER_DATA=ALL permite ver desde la raíz las filas de otros contenedores. [Usuarios][usuarios], pasos 5 y 6. |
| P15 | A y D | El permiso cubre las tablas futuras de HR, pero no abre otros esquemas. Parte I. |
| P16 | B y D | Los control files y online redo logs forman parte de la base; los otros son archivos relacionados. Parte J. |
| P17 | C | En el escenario descrito en NOARCHIVELOG hay que volver a la copia completa y perder los cambios posteriores. No es el modo de mi base. Parte J. |
| P18 | B | La función asume SMALLFILE si no se indica BIGFILE y puede interpretar mal los bits. Parte K. |
| P19 | A y B | PCTFREE reserva espacio para que crezcan las filas y limita cuánto se llena el bloque con INSERT. Parte K. |
| P20 | B | floor((8192-96)×0,9/180)=40; ceil(2000000/40)=50000 bloques. Parte L. |
| P21 | B | db file scattered read corresponde a lecturas multibloque hacia la caché. Parte L. |
| P22 | A y C | Se identifican las filas y se reorganiza dejando más margen de crecimiento; recoger estadísticas no calcula CHAIN_CNT. Parte M. |
| P23 | B | Una fila de 12000 bytes no cabe en un bloque de 8 KB: moverla no elimina esa necesidad de varias piezas. Parte M. |
| P24 | B | La cuenta de observación tiene permisos de lectura y el permiso puntual que necesita para el alert log. Parte N. |
| P25 | B | PDB$SEED es la plantilla de solo lectura; se usó en el [ciclo de PDB][pdb]. |
| P26 | C | Crear un nombre C## como usuario local dio ORA-65094 en [PDB][pdb]. |
| P27 | B | Se cierra la PDB y luego se elimina incluyendo sus archivos. [PDB][pdb], paso 5. |
| P28 | A y C | Ambas vistas pueden leer información del control file en MOUNT. Parte E y Parte J. |
| P29 | A | KCC corresponde a la capa del control file. En [diccionario][diccionario] aparece X$KCCLE. |
| P30 | B | En una PDB, las vistas CDB_ quedan limitadas al contenedor actual. [Usuarios][usuarios], paso 2. |
| P31 | B | La respuesta se refiere a la política normal de backup/RMAN: los tempfiles se recrean. Mi tar del volumen completo sí puede incluirlos físicamente. Parte J. |
| P32 | B | La instancia sigue con sus parámetros en memoria y se puede generar un SPFILE desde ella. Parte F. |
| P33 | B | V$PWFILE_USERS muestra los usuarios del password file y sus privilegios administrativos. Parte J. |
| P34 | A y B | La ITL y el directorio de filas forman parte de la organización del bloque; no se guarda ahí el SQL ni su plan. Parte K. |
| P35 | B | En el ejemplo de AUTOALLOCATE se empieza con 64 KB y después aparecen extensiones de 1 MB. Parte L. |
| P36 | B | AUTO indica ASSM: el espacio libre se controla con mapas de bits. No significa autoextend. Parte K. |
| P37 | B | Es la opción esperada por la guía para este entorno: BIGFILE y gestión local. En otro entorno comprobaría el tipo predeterminado de la base. Parte J. |
| P38 | A | Las lecturas fueron lógicas, sin físicas; no demuestra que no se usara un índice. Parte G. |
| P39 | A y B | Más espacio reservado o filas más grandes hacen que quepan menos filas por bloque. Parte L. |
| P40 | B | Se enfría la caché compartida y aumentan las lecturas físicas al volver a cargar los bloques. Parte G. |
| P41 | B | En el caso del ejercicio, la migrada se mueve al crecer y la encadenada no cabe en un solo bloque. Parte M. |
| P42 | A | Hay que reconstruir el índice o haber usado una operación que lo mantuviera utilizable. Parte M. |
| P43 | A | V$DIAG_ALERT_EXT permite consultar el alert log con SQL. Parte J. |
| P44 | A y B | Hay que revisar el crecimiento y ampliar capacidad según el tipo de tablespace y el espacio disponible. Parte N. |
| P45 | A y B | Las PDB comparten la instancia, su SGA y procesos, y el conjunto de redo. El undo no tiene por qué ser compartido siempre. Parte I. |
| P46 | B | El usuario local sin privilegios recibió ORA-01031 al intentar cambiar a la raíz. [Usuarios][usuarios], paso 3c. |

## Retos y notas breves de la práctica

### Informe inicial de hallazgos (máximo cinco líneas)

1. Contraseñas en el historial: riesgo alto; invalidarlas primero, porque borrar el texto no elimina la exposición.
2. Contraseña de SYS en argumentos: riesgo alto; sustituir la conexión por autenticación del sistema operativo.
3. Datafiles en dbs: riesgo medio en mi caso, pues el enlace ya apuntaba al volumen; reubicarlos y probar persistencia.
4. Puerto 8181 sin servicio dentro del contenedor: riesgo bajo; quitar su publicación.
5. Revisar nombres de migraciones y APP_USER_PWD: riesgo medio de ejecutar una preparación incorrecta; comprobarlos antes de reutilizar scripts.

Fuente: A.4, C y D; contraste con [diagnóstico][diag] y [persistencia][persistencia].

### Evitar nuevas rutas no deseadas

Como medida usaría OMF con un destino dentro del volumen:

```sql
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SYSTEM SET db_create_file_dest =
  '/opt/oracle/oradata/FREE/FREEPDB1' SCOPE = BOTH;
```

Después, un `CREATE TABLESPACE tbs_x;` sin nombre explícito de datafile dejaría que Oracle eligiera el nombre y lo ubicara en ese destino. **Es una propuesta de mejora, no una configuración aplicada en esta entrega.**

### Parte del reinicio

La parada de la Parte E se pidió a las 21:24:21 UTC del 29/11/2026, es decir, a las 22:24:21 en mi horario. La marca posterior a la apertura completa es 21:24:35, aproximadamente 14,4 segundos después.

El log indica cierre limpio de las PDB y su exclusión de Crash Recovery; esa frase no demuestra por sí sola que se aplicara recuperación de instancia. Aparecieron ORA-00800 de prioridad para VKTM y LGWR, avisos conocidos en la guía. Los ORA-07427 y ORA-27300/1/2/3 del extracto amplio son de julio; los investigaría si reaparecen, pero no los atribuyo a este reinicio.

**Evidencia:** [alert log completo][alerta].

### Petición de cambio de open_cursors

El valor actual es 300, en memoria y SPFILE. Antes de subirlo a 1000 revisaría si la aplicación deja cursores abiertos. Probaría el aumento con SCOPE=MEMORY en la PDB afectada y mediría el consumo y si desaparece ORA-01000.

Si estuviera justificado mantenerlo, usaría BOTH en esa PDB. Para deshacerlo restauraría el valor efectivo anterior y quitaría la sobreescritura persistente si antes se heredaba del CDB. Guardaría las consultas de valores, el resultado de la carga y el PFILE. **Es un diseño, no un cambio ejecutado a 1000.**

### Detectar SQL con literales y observar una sesión

El reto de G detectó 1.000 textos distintos con la firma `1863221789280198928`, asociados a `lab4_literal`. La consulta está en `scripts/lab4/08-reto-literales.sql`.

En H observé una sesión activa con SID 55, SERIAL# 20021 y SPID 2848. En ese instante usaba 3,57 MB de PGA y tenía 3,99 MB asignados. En Linux era `oracleFREE`, con conexión local `beq`. No son máximos de consumo, sino la foto de ese momento.

**Evidencia:** [reto de literales][retoG] y [observación de sesión][retoH].

### Acceso de una auditora a Clínica (solo diseño)

Crearía una cuenta local en FREEPDB1, porque solo necesita esa PDB:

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

Le doy lectura de Clínica, no de todos los esquemas ni acceso de administración. Al terminar también revisaría y cerraría sus sesiones abiertas, porque bloquear la cuenta no expulsa automáticamente a quien ya está conectado. **No he ejecutado este diseño**, tal como pide el reto.

## Fuentes y evidencias

La fuente del temario y de los enunciados es **P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante**, incluido en `Labs 4-5 v3.zip`: Partes A–N, sección 8 (preguntas de comprobación, página 158 según el índice) y sección 9 (preguntas adicionales, página 160 según el índice). Se citan los apartados para evitar confundir la numeración con la otra versión del PDF.

Los enlaces siguientes funcionan en la copia entregable situada en `docs/bitacora/lab4-respuestas.md`. La copia de “Material de estudio” conserva el mismo contenido. Cada respuesta señala el apartado o valor concreto que la respalda.

[backup]: lab4/evidencia/script/20261129T192836Z_00-backup-lab3.script.log
[diag]: lab4/evidencia/script/20261129T200710Z_01-diagnostico.script.log
[reubicar]: lab4/evidencia/script/20261129T203217Z_03-reubicar-datafiles.script.log
[persistencia]: lab4/evidencia/script/20261129T210954Z_03-prueba-persistencia.script.log
[v003]: lab4/evidencia/spool/20261129T204209Z_04-V003__cuentas_esquema_sin_password.spool.log
[login]: lab4/evidencia/spool/20261129T212120Z_04-login-revocado.spool.log
[instancia]: lab4/evidencia/spool/20261129T212531Z_05-instancia-y-base.spool.log
[arranque]: lab4/evidencia/script/20261129T212419Z_06-arranque-por-etapas.script.log
[parametros]: lab4/evidencia/script/20261129T212814Z_07-parametros-cambios.script.log
[memoria]: lab4/evidencia/spool/20261129T213111Z_08-memoria.spool.log
[cache]: lab4/evidencia/script/20261129T213105Z_08-experimento-cache.script.log
[parse]: lab4/evidencia/script/20261129T213105Z_08-parse-y-pga.script.log
[procesos]: lab4/evidencia/spool/20261129T213521Z_09-procesos.spool.log
[procesosso]: lab4/evidencia/script/20261129T213516Z_09-procesos-so.script.log
[usuarios]: lab4/evidencia/script/20261129T213815Z_10-que-ve-cada-usuario.script.log
[pdb]: lab4/evidencia/script/20261129T213815Z_10-ciclo-vida-pdb.script.log
[diccionario]: lab4/evidencia/spool/20261129T213825Z_10-diccionario.spool.log
[ops]: lab4/evidencia/script/20261129T212402Z_02-cuenta-observabilidad.script.log
[alerta]: lab4/evidencia/script/20261129T212448Z_06-alert-log-completo.script.log
[retoG]: lab4/evidencia/script/20261129T213132Z_08-reto-literales.script.log
[retoH]: lab4/evidencia/script/20261129T213549Z_09-reto-observar.script.log

[archivosJ]: lab4/evidencia/spool/20261130T153439Z_11-archivos.spool.log
[linuxJ]: lab4/evidencia/script/20261130T153433Z_11-archivos-so.script.log
[planJ]: lab4/evidencia/script/20261130T153508Z_11-plan-copia.script.log

[bloqueK]: lab4/evidencia/script/20261130T153725Z_12-bloque.script.log
[retoK]: lab4/evidencia/script/20261130T153745Z_12-reto-bloque.script.log

[capacidadL]: lab4/evidencia/script/20261130T154332Z_13-capacidad.script.log

[migracionM]: lab4/evidencia/script/20261130T160405Z_14-filas-migradas.script.log
[limpiezaM]: lab4/evidencia/script/20261130T160405Z_14-verificar-limpieza.script.log

[autopsiaN]: lab4/evidencia/spool/20261130T192808Z_15-autopsia-instancia.spool.log
