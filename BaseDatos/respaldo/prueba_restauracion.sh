#!/bin/bash
# Prueba de respaldo y restauración de SIRDEPA con pgBackRest (laboratorio, PostgreSQL 16)
set -e
PG=${PGBIN:-/usr/lib/postgresql/16/bin}
DATA=${PGDATA:-/var/lib/postgresql/16/sirdepa}
SQL="psql -h /var/run/postgresql -p 5433 -d sirdepa -X -A -t"
CHK="SELECT 'desembarque=' || (SELECT count(*) FROM sirdepa.desembarque)
      || ' detalle=' || (SELECT count(*) FROM sirdepa.detalle_desembarque)
      || ' lote=' || (SELECT count(*) FROM sirdepa.lote_destino)
      || ' constancia=' || (SELECT count(*) FROM sirdepa.constancia)
      || ' auditoria=' || (SELECT count(*) FROM sirdepa.auditoria)
      || ' kg_total=' || (SELECT sum(peso_kg) FROM sirdepa.detalle_desembarque)
      || ' md5_lotes=' || (SELECT md5(string_agg(codigo_lote || hash_qr, ',' ORDER BY id_lote)) FROM sirdepa.lote_destino)"
t() { date '+%H:%M:%S'; }
echo "== $(t) 1. Crear el repositorio (stanza) y comprobar el archivado del WAL"
pgbackrest --stanza=sirdepa stanza-create
pgbackrest --stanza=sirdepa check
echo "== $(t) 2. Copia completa (full) cifrada con AES-256"
S=$(date +%s); pgbackrest --stanza=sirdepa --type=full backup; echo "   duración: $(( $(date +%s) - S )) s"
echo "== $(t) 3. Actividad posterior a la copia: un desembarque nuevo"
$SQL -c "SET search_path=sirdepa,public; SELECT 'creado=' || creado FROM fn_registrar_desembarque('{\"id\":\"0d1e2f3a-4b5c-4d6e-8f70-81a2b3c4d5e6\",\"idEmbarcacion\":321,\"idLugar\":17,\"idZona\":42,\"idArte\":1,\"fechaZarpe\":\"2026-11-29T02:00:00-05\",\"fechaHoraArribo\":\"2026-11-29T08:00:00-05\",\"tripulantes\":3,\"registradoEn\":\"2026-11-29T08:12:00-05\",\"detalles\":[{\"idEspecie\":5,\"pesoKg\":432.75}]}'::jsonb, (SELECT id_usuario FROM usuario WHERE dni='40000017'))"
$SQL -c "SELECT pg_switch_wal() IS NOT NULL AS wal_cerrado" > /dev/null   # lo que archive_timeout hace cada 60 s
sleep 3
echo "   estado antes de la falla: $($SQL -c "$CHK")"
$SQL -c "$CHK" > conteos_antes.txt
echo "== $(t) 4. Falla simulada: se detiene el servidor de golpe y se pierde el directorio de datos"
$PG/pg_ctl -D $DATA -m immediate stop
mv $DATA ${PERDIDO:-/tmp/pgdata_perdido}
echo "   directorio de datos: $(ls -d $DATA 2>/dev/null || echo 'no existe')"
echo "== $(t) 5. Restauración: copia completa + WAL archivado hasta el último registro"
S=$(date +%s); pgbackrest --stanza=sirdepa --type=default restore
$PG/pg_ctl -D $DATA -o '-p 5433 -k /var/run/postgresql' -l ${PGLOG:-/tmp/sirdepa_pg.log} start -w > /dev/null
until $SQL -c "SELECT NOT pg_is_in_recovery()" 2>/dev/null | grep -q t; do sleep 1; done
D=$(( $(date +%s) - S )); echo "   tiempo de restauración hasta aceptar conexiones: ${D} s (RTO objetivo: 7200 s)"
echo "== $(t) 6. Verificación"
echo "   estado después:            $($SQL -c "$CHK")"
$SQL -c "$CHK" > conteos_despues.txt
if cmp -s conteos_antes.txt conteos_despues.txt; then echo "   RESULTADO: conteos, kilos y huella MD5 idénticos"; else echo "   RESULTADO: hay diferencias"; fi
echo "   desembarque posterior a la copia completa: $($SQL -c "SELECT count(*) FROM sirdepa.desembarque WHERE id_desembarque='0d1e2f3a-4b5c-4d6e-8f70-81a2b3c4d5e6'") fila(s)"
pgbackrest --stanza=sirdepa info
