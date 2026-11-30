# Parte M — Filas migradas y encadenadas

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante.docx, Parte M, incluida en el ZIP del kit. Seguimos esta versión ampliada, de acuerdo con la aclaración del usuario, porque el PDF del Lab 5 presupone sus apartados adicionales.

## Resultados

| Estado de MIGRA | Filas | Bloques | PCTFREE | CHAIN_CNT |
|---|---:|---:|---:|---:|
| Inserción de filas cortas | 5000 | 13 | 0 | 0 |
| Tras ampliar 1000 filas | 5000 | 58 | 0 | 1000 |
| Tras MOVE y REBUILD | 5000 | 63 | 20 | 0 |

La fila 2200 tenía ROWID AAAT2OAAAAAABYLAAA. Su cabeza permaneció en archivo 24, bloque 5643, ranura 0. La traza muestra tl: 9, fb: --H-----, cc: 0 y nrid: 0x00001625.0, que en este BIGFILE apunta al bloque 5669, ranura 0.

En 1000 búsquedas medí 3200 lecturas lógicas y 200 continuaciones de fila. El modelo es (800 × 3 + 200 × 4) / 1000 = 3,2. Supone un 6,7 % más que las 3 lecturas por búsqueda sin migración; no todas esas lecturas tienen que llegar al disco.

ANCHA tiene dos filas, una de unos 12000 bytes de texto y otra corta. CHAIN_CNT=1. Esa fila grande necesita varias piezas porque supera los 8 KiB del bloque. Reorganizarla en bloques del mismo tamaño no elimina esa causa.

PK_MIGRA pasó a UNUSABLE tras MOVE y volvió a VALID tras REBUILD. La migración quedó resuelta con CHAIN_CNT=0. No se probó MOVE ONLINE.

## Limpieza y alcance

La comprobación posterior devuelve cero usuarios LAB4_PRUEBAS, cero tablespaces TBS_LAB4 y cero datafiles asociados en el diccionario. Los recuentos de negocio permanecen en 20000 estudiantes y 60000 matrículas. El script borró el banco de pruebas de las partes L–M, como indica la guía.

Se conserva la traza completa además del extracto del log. Algunos acentos del log aparecen como signos de interrogación por la salida de SQL*Plus; se mantiene la evidencia original.

## Examen

P22: A y C según la guía: identificar las filas con LIST CHAINED ROWS y reorganizar con PCTFREE adecuado si el problema es migración. La disponibilidad de MOVE ONLINE debe comprobarse en la edición que se utilice.
P23: B. Una fila de 12000 bytes está encadenada en bloques de 8 KiB y MOVE no resuelve su tamaño.

## Evidencias

- docs/bitacora/lab4/evidencia/script/20261130T160405Z_14-filas-migradas.script.log
- docs/bitacora/lab4/evidencia/script/20261130T160405Z_14-verificar-limpieza.script.log
- docs/bitacora/lab4/evidencia/config/20261130T160405Z_14-migracion.trc.txt
