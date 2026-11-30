# Resultado de las pruebas funcionales (Tabla 38 del informe)

`resultado_06_pruebas_2026-11-29.log` es la salida de `../scripts/06_pruebas.sql` (P1–P15) ejecutado sobre la
base con el volumen sintético de `05_datos_prueba.sql`. Las líneas `ERROR` son **esperadas**: cada una es una
regla de negocio que la base de datos rechaza (saldo de lotes, anulación sin motivo, desembarque sin detalle,
permiso sin especie ni arte, constancia para un No conforme, lote sin constancia, menos de cinco resultados…).
El script corre dentro de una transacción que termina en `ROLLBACK`, así que no deja cambios.

```bash
psql -d sirdepa -f ../scripts/06_pruebas.sql > resultado.log 2>&1
```
