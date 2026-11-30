# Pruebas de rendimiento de los índices (sección 7.2.2 del informe)

Esta carpeta conserva los scripts y los resultados originales de la comparación de consultas
**antes y después de los índices** (Tablas 35 y 36 y Figura 18 del informe), para que la prueba
pueda repetirse durante la sustentación.

| Archivo | Contenido |
|---|---|
| `medir_indices.py` | Script que mide siete consultas en tres estados: **S0** solo claves primarias, **S1** índices *non-clustered* de `03_indices.sql`, **S2** S1 + `CLUSTER`. Cada consulta se ejecuta 9 veces con `EXPLAIN (ANALYZE, BUFFERS)`; se descartan 2 de calentamiento y se guarda la mediana de 7. Luego simula una carga de trabajo y lee `pg_stat_user_indexes`. |
| `consultas.sql` | Las siete consultas medidas (Q1–Q7), para ejecutarlas a mano con `EXPLAIN ANALYZE`. |
| `resultados.json` | Resultado **original** de la corrida usada en el informe (14/11/2026): tiempos, páginas leídas, planes, tamaños de índices, correlación física antes y después del `CLUSTER` y estadísticas de uso. |
| `resultados.csv` | Resumen de la Tabla 35 (ms y páginas por consulta en S0, S1 y S2), con la numeración Q1–Q7 del informe y la clave interna del script. |
| `uso_indices.csv` | Datos de la Tabla 36 (`idx_scan`, `idx_tup_read` y tamaño de cada índice). |

## Entorno de la corrida original

PostgreSQL 16 con PostGIS 3, `max_parallel_workers_per_gather = 0` para que las mediciones sean
comparables, y el volumen sintético de `../scripts/05_datos_prueba.sql`: 60 lugares de desembarque,
25 000 embarcaciones, 600 000 desembarques, unos 1,5 millones de detalles y 3 millones de eventos de
auditoría (escala del RNF13). Los datos son **sintéticos**, no reales.

## Cómo reproducir la prueba

```bash
createdb sirdepa
psql -d sirdepa -v ON_ERROR_STOP=1 -f ../scripts/01_esquema.sql
psql -d sirdepa -v ON_ERROR_STOP=1 -f ../scripts/02_programacion.sql
psql -d sirdepa -v ON_ERROR_STOP=1 -f ../scripts/05_datos_prueba.sql   # carga masiva (varios minutos)
pip install psycopg2-binary
PGDATABASE=sirdepa python3 medir_indices.py      # crea 03_indices.sql por sí mismo en el estado S1
psql -d sirdepa -v ON_ERROR_STOP=1 -f ../scripts/04_seguridad.sql
```

`03_indices.sql` **no** se ejecuta antes de la medición, porque el estado S0 debe tener solo las claves
primarias. El script reescribe `resultados.json`; los milisegundos cambian según el equipo, pero la
relación entre S0, S1 y S2 (páginas leídas y tipo de plan) se mantiene.
