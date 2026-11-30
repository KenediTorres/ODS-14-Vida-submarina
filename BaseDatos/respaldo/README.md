# Evidencia de restauración (sección 7.4.3 del informe)

Prueba de laboratorio del procedimiento de respaldo y recuperación de la Tabla 40: copia completa
cifrada con pgBackRest, archivado continuo del WAL, falla simulada con pérdida del directorio de datos
y restauración hasta el último registro.

| Archivo | Contenido |
|---|---|
| `prueba_restauracion.sh` | Script de la prueba (crear stanza, copia completa, registro posterior, falla, restauración y verificación). |
| `pgbackrest.conf.ejemplo` | Configuración usada, con la clave de cifrado reemplazada por un marcador. |
| `salida_prueba_restauracion_2026-11-29.txt` | Salida completa de la corrida del 29/11/2026. Las rutas del laboratorio se abreviaron como `$LAB`. |
| `conteos_antes.txt`, `conteos_despues.txt` | Conteos, kilos totales y huella MD5 de los lotes antes de la falla y después de restaurar. |

## Resultado

* Base de 2,3 GB (600 002 desembarques, 3 000 006 eventos de auditoría): copia completa en 14 s, 832,4 MB en el repositorio cifrado (AES-256-CBC, compresión lz4).
* Restauración de la copia más el WAL archivado: 4,2 s; el servidor aceptó conexiones a los 6 s (RTO objetivo: 2 h).
* Conteos, kilos y huella MD5 **idénticos** antes y después; el desembarque registrado **después** de la copia completa se recuperó desde el WAL, lo que comprueba el RPO dado por `archive_timeout = 60 s`.

## Cómo repetirla

Requiere PostgreSQL 16 con `archive_mode = on`,
`archive_command = 'pgbackrest --stanza=sirdepa archive-push %p'` y `archive_timeout = 60`.

```bash
sudo cp pgbackrest.conf.ejemplo /etc/pgbackrest/pgbackrest.conf   # y poner una clave real
sudo -u postgres PGDATA=/ruta/al/cluster ./prueba_restauracion.sh | tee salida.txt
```

El script **detiene el servidor y mueve su directorio de datos**: ejecútelo solo en un clúster de prueba.
