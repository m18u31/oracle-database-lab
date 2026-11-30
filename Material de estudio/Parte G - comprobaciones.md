# Parte G — memoria, cache, parse y PGA

Fuente: P1_Lab 4 Oracle DBA Workflow I v3 - Estudiante, G.1–G.4 y reto.
Resultados medidos el 29/11/2026; los tiempos son observaciones de esta ejecucion, no garantias.

- ASMM: SGA_TARGET=1536M, MEMORY_TARGET=0, MEMORY_SIZE=0. Objetivo PGA=512M; limite PGA=2G.
- Tabla ACA_ESTUDIANTES: 20000 filas, 244 bloques segun estadisticas y 245 buffers observados.
- Cache fria: 357 lecturas logicas y 262 fisicas. Cache caliente: 247 logicas y 0 fisicas, con 17600 estudiantes ACTIVO en ambas.
- La primera ronda incluye trabajo adicional de analisis/diccionario: los contadores miden toda la sesion durante la ronda, no exclusivamente los bloques de la tabla. Por eso aqui no coinciden las lecturas logicas entre rondas. La tasa calculada para la segunda ronda es 1 - 0/247 = 100 %.
- Literales: 1000 analisis duros, 1000 cursores y 38845 KB compartidos. Variable de enlace: 1 analisis duro, 1 cursor y 39 KB.
- Tiempos registrados: literales 700 ms; bind 10 ms. El contador de CPU de analisis dio 740 ms para literales: estas mediciones de distinta instrumentacion y granularidad no deben interpretarse como una descomposicion exacta del tiempo total.
- Ordenacion automatica: 60000 filas, OPTIMAL, 2377 KB usados, 0 KB TEMP, 50 ms.
- Ordenacion manual de 64 KB: 60000 filas, 6 PASSES, 3072 KB TEMP, 260 ms.
- El histograma acumulado mostro 2 ejecuciones multipass: no es un contador de las seis pasadas internas de una sola ejecucion.
- El reto agrupo V$SQL por FORCE_MATCHING_SIGNATURE y detecto la firma 1863221789280198928 con 1000 SQL_ID distintos de lab4_literal. Se cuenta DISTINCT SQL_ID para no confundir textos diferentes con cursores hijos del mismo texto.
- Al cerrar la sesion del experimento desaparecen sus cambios de parametros. En una conexion nueva se verifico WORKAREA_SIZE_POLICY=AUTO.
- Estado final: 20000 estudiantes, 40 asignaturas y 60000 matriculas; Docker healthy y CDB/PDB READ WRITE.

Las salidas originales se conservan sin corregir. Algunas cadenas PL/SQL muestran problemas de codificacion de acentos; los valores numericos y las comprobaciones se obtuvieron correctamente.
