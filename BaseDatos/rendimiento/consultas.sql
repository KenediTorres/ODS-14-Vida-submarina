-- Consultas medidas en la sección 7.2.2 del informe (Tabla 35), con la numeración del informe.
-- Entre corchetes, la clave interna con que medir_indices.py y resultados.json identifican cada consulta.
-- Q1 usa el código del lote con id_lote = 777777 del volumen sintético de 05_datos_prueba.sql.
-- medir_indices.py ejecuta cada una 9 veces con EXPLAIN (ANALYZE, BUFFERS), descarta 2 de calentamiento
-- y guarda la mediana de 7.
SET search_path = sirdepa, public;
SET max_parallel_workers_per_gather = 0;

-- Q1 [Q1]. Verificación pública de un lote por su código (RF16)
SELECT * FROM v_verificacion_publica WHERE codigo = 'SIR-324158-L02';

-- Q2 [Q2]. Tablero del DPA: kilos por especie de un mes (RF18)
SELECT dd.id_especie, sum(dd.peso_kg) kg, count(DISTINCT d.id_desembarque) n
  FROM desembarque d JOIN detalle_desembarque dd ON dd.id_desembarque = d.id_desembarque
  WHERE d.id_lugar = 17 AND d.fecha_hora_arribo >= '2026-10-01' AND d.fecha_hora_arribo < '2026-11-01'
  GROUP BY dd.id_especie;

-- Q3 [Q7]. Registros de un DPA en un mes, sin detalle (cierre y listado, RF24)
SELECT id_desembarque, id_embarcacion, fecha_hora_arribo, estado_validacion FROM desembarque
  WHERE id_lugar = 17 AND fecha_hora_arribo >= '2026-10-01' AND fecha_hora_arribo < '2026-11-01';

-- Q4 [Q3]. Historial de una embarcación: últimas 20 faenas (RF21)
SELECT id_desembarque, fecha_hora_arribo, estado_validacion FROM desembarque
  WHERE id_embarcacion = 12345 ORDER BY fecha_hora_arribo DESC LIMIT 20;

-- Q5 [Q4]. Bandeja del fiscalizador: 50 alertas abiertas (RF22)
SELECT a.id_alerta, a.prioridad, a.creada_en FROM alerta a
  WHERE a.estado <> 'ATENDIDA' ORDER BY a.prioridad, a.creada_en LIMIT 50;

-- Q6 [Q5]. Avance de capturas de una especie en 2026 (RF25)
SELECT * FROM v_avance_cuotas WHERE id_limite = 5;

-- Q7 [Q6]. Auditoría: eventos de un día (RF23)
SELECT count(*) FROM auditoria
  WHERE fecha >= '2026-10-01' AND fecha < '2026-10-02';
