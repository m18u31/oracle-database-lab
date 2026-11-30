# Parte K — Comprobaciones

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, K.3–K.4 y reto.

TBS_ACADEMIA es BIGFILE, con bloques de 8192 bytes, extensiones locales AUTOALLOCATE y espacio ASSM. ACA_ESTUDIANTES tiene 17 extensiones y 256 bloques (2048 KiB): 16 extensiones de 64 KiB y una de 1 MiB.

El estudiante 101 está en el bloque 779 del archivo 16, slot 5, dentro de la extensión 0 (776–783). El objeto es 73141. He usado el estudiante 19501 para el reto.

| Dato | Estudiante 101 | Estudiante 19501 |
|---|---:|---:|
| Bloque | 779 | 1169 |
| Slot | 5 | 78 |
| nrow | 90 | 85 |
| fsbo | 198 (0xc6) | 188 (0xbc) |
| fseo | 1063 (0x427) | 1014 (0x3f6) |
| avsp | 865 (0x361) | 826 (0x33a) |
| Datos de la fila | 68 bytes | 73 bytes |
| tl | 78 bytes | 83 bytes |
| ITL 1: Flag / Lck | --U- / 90 | --U- / 85 |

Los ROWID son AAAR21AAAAAAAMLAAF y AAAR21AAAAAAASRABO. Ambos apuntan al archivo 16 y al objeto 73141. Las filas del final ocupan más y en ese bloque hay menos filas.

### 25. Descomponer el ROWID del estudiante 101

Mi ROWID es **AAAR21AAAAAAAMLAAF**. DBMS_ROWID devuelve el objeto **73141**, el archivo **16**, el bloque **779** y la posición **5** (se cuenta desde 0).

El objeto es ADMIN_ACADEMIA.ACA_ESTUDIANTES y el archivo es /opt/oracle/oradata/FREE/FREEPDB1/academia01.dbf. Como TBS_ACADEMIA es BIGFILE, uso ROWID_BLOCK_NUMBER(rowid, 'BIGFILE') y ROWID_TO_ABSOLUTE_FNO para obtener el archivo.

**Evidencia:** [consulta del bloque](véase evidencia del bloque 779), apartado 4.


### 26. nrow, fsbo, fseo y avsp

En mi bloque, nrow=90: hay 90 entradas de filas. fsbo marca el comienzo del hueco libre y fseo su final. avsp es el espacio disponible.

La comprobación es **0x427 - 0xc6 = 0x361**, o en decimal, **1063 - 198 = 865 bytes**. Coincide con avsp.

En el reto, el bloque 1169 tiene 85 filas y quedan 826 bytes: 0x3f6 - 0xbc = 0x33a, es decir, 1014 - 188 = 826.

**Evidencias:** [estudiante 101](véase evidencia del bloque 779) y [estudiante 19501](véase evidencia del bloque 1169).


### 27. ITL, Lck=90 y Flag --U-

La entrada 1 de mi ITL tiene --U- y Lck=90. La fila 101 lleva lb: 0x1, por lo que está asociada a esa entrada.

Según K.4, la transacción está confirmada, pero quedan marcas pendientes de limpieza. **No significa que haya 90 filas bloqueadas por una transacción activa.** Oracle deja parte de esa limpieza para un acceso posterior.

Si hago un UPDATE, Oracle tendrá que gestionar esas marcas y asociar la fila a la transacción nueva. No puedo asegurar solo con este volcado qué entrada elegirá: puede usar una disponible o reutilizar una que ya no esté activa. La entrada 2 aparece vacía.

En el reto también aparece --U-, pero con Lck=85.

**Evidencias:** [ITL del bloque 779](véase evidencia del bloque 779) y [ITL del bloque 1169](véase evidencia del bloque 1169). Fuente: guía v3, K.4.


### 28. ¿De dónde salen los 78 bytes?

Mis siete columnas ocupan 3 + 9 + 9 + 11 + 19 + 6 + 11 = 68 bytes de datos. Añado 3 bytes de cabecera y 7 para las longitudes: **3 + 7 + 68 = 78 bytes**, igual que tl: 78. Con los 2 bytes de su entrada en el directorio, consume **80 bytes**.

Los primeros siete bytes de FECHA_REGISTRO son 78 7e 0b 1d 16 16 25. Al quitar los desplazamientos de año y hora obtengo **29/11/2026 a las 21:21:36**. Los cuatro bytes restantes guardan la fracción de segundo.

Quedan 865 bytes. Otra fila de 80 dejaría 785, por debajo de los aproximadamente 809 que reserva PCTFREE 10 sobre 8088. Esto explica que Oracle pase a otro bloque aunque todavía quede espacio.

En el reto, la fila 19501 tiene 73 bytes de datos: con cabecera y longitudes son **83 bytes**, y con el directorio, 85.

**Evidencias:** [fila 101](véase evidencia del bloque 779) y [fila 19501](véase evidencia del bloque 1169). Fuente: guía v3, K.3–K.4.


## Evidencias completas

- docs/bitacora/lab4/evidencia/script/20261130T153725Z_12-bloque.script.log
- docs/bitacora/lab4/evidencia/config/20261130T153725Z_12-volcado-bloque.trc.txt
- docs/bitacora/lab4/evidencia/script/20261130T153745Z_12-reto-bloque.script.log
- docs/bitacora/lab4/evidencia/config/20261130T153745Z_12-reto-volcado.trc.txt

La traza completa contiene todas las columnas aunque el extracto del reto corte la última. No se han modificado datos de negocio.

Examen: P18, B (interpretación BIGFILE); P19, A y B (umbral de inserción y reserva para UPDATE).
