"""Mide consultas representativas de SIRDEPA en tres estados de indexación (sección 7.2.2 del informe).
S0: solo claves primarias · S1: índices non-clustered · S2: S1 + CLUSTER.
Uso: ver README.md. La conexión se toma de las variables PGHOST, PGPORT, PGUSER y PGDATABASE.
Resultado: resultados.json en esta misma carpeta.
"""
import json, os, statistics, psycopg2, re, time
from pathlib import Path

AQUI = Path(__file__).resolve().parent
conn = psycopg2.connect(dbname=os.environ.get('PGDATABASE', 'sirdepa'))
conn.autocommit = True
cur = conn.cursor()
cur.execute("SET search_path = sirdepa, public")
cur.execute("SET max_parallel_workers_per_gather = 0")   # mediciones comparables

cur.execute("SELECT codigo_lote, hash_qr FROM lote_destino WHERE id_lote = 777777")
LOTE, HASH = cur.fetchone()

Q = {
 'Q1': ("Verificación pública de un lote por su código (RF16)",
        "SELECT * FROM v_verificacion_publica WHERE codigo = %s", (LOTE,)),
 'Q2': ("Tablero del DPA: kilos por especie de un mes (RF18)",
        """SELECT dd.id_especie, sum(dd.peso_kg) kg, count(DISTINCT d.id_desembarque) n
           FROM desembarque d JOIN detalle_desembarque dd ON dd.id_desembarque = d.id_desembarque
           WHERE d.id_lugar = 17 AND d.fecha_hora_arribo >= '2026-10-01' AND d.fecha_hora_arribo < '2026-11-01'
           GROUP BY dd.id_especie""", None),
 'Q7': ("Registros de un DPA en un mes, sin detalle (cierre y listado, RF24)",
        """SELECT id_desembarque, id_embarcacion, fecha_hora_arribo, estado_validacion FROM desembarque
           WHERE id_lugar = 17 AND fecha_hora_arribo >= '2026-10-01' AND fecha_hora_arribo < '2026-11-01'""", None),
 'Q3': ("Historial de una embarcación: últimas 20 faenas (RF21)",
        """SELECT id_desembarque, fecha_hora_arribo, estado_validacion FROM desembarque
           WHERE id_embarcacion = 12345 ORDER BY fecha_hora_arribo DESC LIMIT 20""", None),
 'Q4': ("Bandeja del fiscalizador: 50 alertas abiertas (RF22)",
        """SELECT a.id_alerta, a.prioridad, a.creada_en FROM alerta a
           WHERE a.estado <> 'ATENDIDA' ORDER BY a.prioridad, a.creada_en LIMIT 50""", None),
 'Q5': ("Avance de capturas de una especie en 2026 (RF25)",
        "SELECT * FROM v_avance_cuotas WHERE id_limite = 5", None),
 'Q6': ("Auditoría: eventos de un día (RF23)",
        """SELECT count(*) FROM auditoria
           WHERE fecha >= '2026-10-01' AND fecha < '2026-10-02'""", None),
}

def run(qid, runs=9):
    _, sql, params = Q[qid]
    times, last = [], None
    for i in range(runs):
        cur.execute("EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) " + sql, params)
        plan = cur.fetchone()[0][0]
        if i >= 2:                      # descarta 2 corridas de calentamiento
            times.append(plan['Execution Time'])
        last = plan
    p = last['Plan']
    def nodes(n):
        yield n
        for c in n.get('Plans', []):
            yield from nodes(c)
    node_types = []
    for n in nodes(p):
        t = n['Node Type']
        if 'Index Name' in n:
            t += f" ({n['Index Name']})"
        node_types.append(t)
    blocks = p.get('Shared Hit Blocks', 0) + p.get('Shared Read Blocks', 0)
    return {'ms': round(statistics.median(times), 3), 'blocks': blocks,
            'mb': round(blocks * 8 / 1024, 2), 'nodes': node_types, 'rows': p.get('Actual Rows')}

def size(name):
    cur.execute("SELECT pg_relation_size(%s::regclass)", ('sirdepa.' + name,))
    return cur.fetchone()[0]

res = {'lote': LOTE}
# ---------- S0: solo PK ----------
for stmt in ["ALTER TABLE lote_destino DROP CONSTRAINT IF EXISTS uq_lote_codigo",
             "ALTER TABLE constancia DROP CONSTRAINT IF EXISTS uq_constancia_codigo",
             "ANALYZE"]:
    cur.execute(stmt)
cur.execute("REFRESH MATERIALIZED VIEW mv_tablero_diario")
cur.execute("ANALYZE mv_tablero_diario")
res['S0'] = {q: run(q) for q in Q}
print('S0', {q: (v['ms'], v['blocks']) for q, v in res['S0'].items()})

# ---------- S1: índices non-clustered ----------
idx_sql = (AQUI.parent / 'scripts' / '03_indices.sql').read_text(encoding='utf-8')
idx_sql = re.sub(r'^CLUSTER .*$', '', idx_sql, flags=re.M)
t0 = time.time()
cur.execute("ALTER TABLE lote_destino ADD CONSTRAINT uq_lote_codigo UNIQUE (codigo_lote)")
cur.execute("ALTER TABLE constancia ADD CONSTRAINT uq_constancia_codigo UNIQUE (codigo)")
cur.execute(idx_sql)
res['index_build_s'] = round(time.time() - t0, 1)
cur.execute("ANALYZE")
res['S1'] = {q: run(q) for q in Q}
print('S1', {q: (v['ms'], v['blocks']) for q, v in res['S1'].items()})

# correlación física antes de agrupar
cur.execute("""SELECT attname, round(correlation::numeric, 3) FROM pg_stats
               WHERE schemaname='sirdepa' AND tablename='desembarque' AND attname IN ('id_lugar','fecha_hora_arribo')""")
res['corr_before'] = dict(cur.fetchall())

# ---------- S2: + CLUSTER ----------
t0 = time.time()
cur.execute("CLUSTER desembarque USING ix_desembarque_lugar_arribo")
cur.execute("CLUSTER detalle_desembarque USING ix_detalle_desembarque")
res['cluster_s'] = round(time.time() - t0, 1)
cur.execute("ANALYZE")
cur.execute("""SELECT attname, round(correlation::numeric, 3) FROM pg_stats
               WHERE schemaname='sirdepa' AND tablename='desembarque' AND attname IN ('id_lugar','fecha_hora_arribo')""")
res['corr_after'] = dict(cur.fetchall())
res['S2'] = {q: run(q) for q in Q}
print('S2', {q: (v['ms'], v['blocks']) for q, v in res['S2'].items()})

# ---------- tamaños ----------
names = ['uq_lote_codigo', 'uq_constancia_codigo', 'ix_desembarque_lugar_arribo', 'ix_detalle_desembarque',
         'ix_desembarque_embarcacion_arribo', 'ix_detalle_especie_cobertura', 'ix_alerta_pendiente',
         'brin_auditoria_fecha', 'pk_desembarque', 'pk_auditoria', 'ix_mv_tablero_especie_fecha', 'mv_tablero_diario']
res['sizes'] = {n: size(n) for n in names}
cur.execute("CREATE INDEX tmp_btree_auditoria_fecha ON auditoria (fecha)")
res['sizes']['btree_auditoria_fecha_comparacion'] = size('tmp_btree_auditoria_fecha')
cur.execute("DROP INDEX tmp_btree_auditoria_fecha")
for t in ['desembarque', 'detalle_desembarque', 'lote_destino', 'constancia', 'alerta', 'auditoria']:
    res['sizes']['tabla_' + t] = size(t)
res['Q'] = {k: v[0] for k, v in Q.items()}

# ---------- carga de trabajo simulada y estadísticas de uso ----------
import random
random.seed(14)
cur.execute("SELECT pg_stat_reset()")
time.sleep(1)
cur.execute("SELECT codigo_lote FROM lote_destino TABLESAMPLE SYSTEM (0.2)")
lotes = [r[0] for r in cur.fetchall()][:2000]
cur.execute("SELECT codigo FROM constancia TABLESAMPLE SYSTEM (0.3)")
consts = [r[0] for r in cur.fetchall()][:1000]
t0 = time.time()
for c in lotes:   cur.execute("SELECT * FROM v_verificacion_publica WHERE codigo = %s", (c,)); cur.fetchall()
for c in consts:  cur.execute("SELECT * FROM v_verificacion_publica WHERE codigo = %s", (c,)); cur.fetchall()
for i in range(500):
    l = random.randint(1, 60); d = random.randint(1, 28)
    cur.execute("""SELECT dd.id_especie, sum(dd.peso_kg) FROM desembarque d JOIN detalle_desembarque dd
                   ON dd.id_desembarque = d.id_desembarque WHERE d.id_lugar = %s
                   AND d.fecha_hora_arribo >= %s::date AND d.fecha_hora_arribo < %s::date + 1
                   GROUP BY 1""", (l, f'2026-10-{d:02d}', f'2026-10-{d:02d}')); cur.fetchall()
for i in range(800):
    cur.execute("""SELECT id_desembarque, fecha_hora_arribo FROM desembarque WHERE id_embarcacion = %s
                   ORDER BY fecha_hora_arribo DESC LIMIT 20""", (random.randint(1, 25000),)); cur.fetchall()
for i in range(300):
    cur.execute("""SELECT id_alerta FROM alerta WHERE estado <> 'ATENDIDA'
                   ORDER BY prioridad, creada_en LIMIT 50"""); cur.fetchall()
for i in range(100):
    cur.execute("SELECT * FROM v_avance_cuotas WHERE id_limite = %s", (random.randint(1, 40),)); cur.fetchall()
for i in range(50):
    d = random.randint(1, 28)
    cur.execute("SELECT count(*) FROM auditoria WHERE fecha >= %s::date AND fecha < %s::date + 1",
                (f'2026-09-{d:02d}', f'2026-09-{d:02d}')); cur.fetchall()
res['workload_s'] = round(time.time() - t0, 2)
res['workload_n'] = {'verificaciones': len(lotes) + len(consts), 'tablero': 500, 'historial': 800,
                     'bandeja': 300, 'cuotas': 100, 'auditoria': 50}
time.sleep(1.5)
cur.execute("""SELECT indexrelname, idx_scan, idx_tup_read, pg_relation_size(indexrelid)
               FROM pg_stat_user_indexes WHERE schemaname = 'sirdepa' ORDER BY idx_scan DESC""")
res['idx_stats'] = [list(r) for r in cur.fetchall()]
cur.execute("""SELECT relname, seq_scan, idx_scan FROM pg_stat_user_tables WHERE schemaname='sirdepa'
               AND relname IN ('desembarque','detalle_desembarque','lote_destino','constancia','alerta','auditoria')""")
res['tbl_stats'] = [list(r) for r in cur.fetchall()]
cur.execute("""SELECT round(100.0 * sum(heap_blks_hit) / NULLIF(sum(heap_blks_hit + heap_blks_read), 0), 2),
                      round(100.0 * sum(idx_blks_hit) / NULLIF(sum(idx_blks_hit + idx_blks_read), 0), 2)
               FROM pg_statio_user_tables WHERE schemaname = 'sirdepa'""")
res['cache_hit'] = list(cur.fetchone())
json.dump(res, open(AQUI / 'resultados.json', 'w', encoding='utf-8'), indent=1, ensure_ascii=False, default=float)
print(json.dumps({k: res[k] for k in ['index_build_s', 'cluster_s', 'corr_before', 'corr_after']}, default=str))
