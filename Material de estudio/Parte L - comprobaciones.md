# Parte L — Capacidad y coste

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, L.1–L.4 y reto de ACA_MATRICULAS.

## Predicción frente a medida

ACA_ESTUDIANTES tiene 20000 filas y AVG_ROW_LEN=76. La fórmula de la Unidad 3 da 95 filas/bloque y 211 bloques. La versión Oracle da 93 filas/bloque y 216 bloques.

Medí 231 bloques con filas (entre 68 y 95 filas por bloque, media 86,6), 244 bajo la HWM y 256 asignados. No hay que confundir bloques con filas, bloques bajo la HWM y espacio reservado por extensiones.

## Lecturas

| Medida | Resultado |
|---|---:|
| CPU por lectura lógica | 3,03 µs |
| Tiempo por lectura física aleatoria | 46,9 µs |
| Recorrido completo de 4597 bloques | 96,6 ms |
| Coste secuencial por bloque | aproximadamente 21 µs |
| Caudal del recorrido | 372 MiB/s |
| Predicción aleatoria para esos bloques | 215,6 ms |
| Umbral simplificado del índice | 0,52 % |

Son medidas de esta ejecución. La prueba aleatoria incluye CPU; FLUSH BUFFER_CACHE no vacía la caché de Linux. No equivalen a una medida aislada del disco. Las medias de v$system_event abarcan toda la instancia desde el arranque y no solo este experimento.

Con 8000 filas dispersas (2 % del banco), el modelo estima 8000 × 46,9 µs = 375,2 ms para accesos aleatorios. Para los 4676 bloques de estadísticas, el recorrido secuencial se estima en unos 98,3 ms usando el coste medido por bloque. Con estos supuestos gana el recorrido completo. El cálculo simplifica el coste del índice y la reutilización de bloques.

Para el HDD hipotético de 150 MiB/s y 5 ms, el umbral resulta 0,0121 %. No es una medición del hardware de este equipo.

## Reto: ACA_MATRICULAS

Antes de consultar sus estadísticas estimé 36 bytes por fila: 4+4+2 para los identificadores, 7 para periodo, 11 para fecha y 8 para cabecera y longitudes. Son supuestos sobre el tamaño almacenado, no los máximos declarados de las columnas.

Con 60000 filas:

    bfr = floor((8192-96) × 0,9 / 36) = 202
    b = ceil(60000 / 202) = 298 bloques

Después consulté las estadísticas y conté los bloques:

| Dato | Resultado |
|---|---:|
| Filas | 60000 |
| AVG_ROW_LEN | 30 bytes |
| Predicción U3 usando AVG_ROW_LEN | 248 bloques (bfr=242) |
| Bloques con filas | 301 |
| Filas por bloque | media 199,34; mínimo 159; máximo 210 |
| Bloques bajo HWM | 370 |
| Bloques asignados | 384 |
| Extensiones | 18 |

Mi estimación inicial de 298 se acercó a los 301 con filas, pero eso no convierte los 36 bytes supuestos en el AVG_ROW_LEN real. La fórmula con la media de estadísticas tampoco incluye todo el espacio interno ni la ocupación desigual. Hay 69 bloques bajo la HWM que no aparecen en el conteo de bloques con filas; no afirmo que todos tengan el mismo uso sin inspeccionarlos.

Recorrido completo hipotético usando los 370 bloques:

    T = 370 × 8192 / (150 × 1048576) = 0,019271 s ≈ 19,3 ms

Con 150 MB/s decimales serían unos 20,2 ms. Es una aproximación de transferencia secuencial, no un tiempo medido de consulta.

## Examen y estado final

P20: B. floor(8096 × 0,9 / 180)=40; ceil(2000000/40)=50000 bloques.
P21: B. db file scattered read indica lecturas multibloque a la buffer cache.

TBS_LAB4 y LAB4_PRUEBAS se conservan para la parte M, cuyo script los elimina al terminar. Los datos de negocio no se han cambiado; se han actualizado sus estadísticas.

Los logs originales conservan algunos caracteres mostrados como signos de interrogación por SQL*Plus; los valores numéricos son legibles.

Evidencias:

- docs/bitacora/lab4/evidencia/script/20261130T154332Z_13-capacidad.script.log
- docs/bitacora/lab4/evidencia/script/20261130T154332Z_13-reto-matriculas.script.log
