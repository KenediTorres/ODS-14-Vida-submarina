-- =====================================================================
-- SIRDEPA · 06_pruebas.sql · Pruebas de procedimientos, vistas y triggers (P1–P15)
-- Ejecutar sobre la base con datos de prueba (05_datos_prueba.sql).
-- =====================================================================
SET search_path = sirdepa, public;
\set ON_ERROR_STOP 0
\set VERBOSITY terse
\set ON_ERROR_ROLLBACK on
BEGIN;   -- todas las pruebas se deshacen al final
SELECT set_config('sirdepa.id_usuario', (SELECT id_usuario::text FROM usuario WHERE dni = '40000017'), false);

\echo '--- P1. Registro idempotente: el mismo UUID enviado dos veces'
SELECT * FROM fn_registrar_desembarque('{
  "id":"9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-10T02:00:00-05","fechaHoraArribo":"2026-11-10T09:30:00-05","tripulantes":4,
  "validacionPreliminar":"CONFORME","registradoEn":"2026-11-10T09:41:00-05",
  "detalles":[{"idEspecie":5,"pesoKg":320.5,"precioPlayaKg":6.5},{"idEspecie":12,"pesoKg":80}]}'::jsonb,
  (SELECT id_usuario FROM usuario WHERE dni = '40000017'));
SELECT * FROM fn_registrar_desembarque('{
  "id":"9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-10T02:00:00-05","fechaHoraArribo":"2026-11-10T09:30:00-05","tripulantes":4,
  "validacionPreliminar":"CONFORME","registradoEn":"2026-11-10T09:41:00-05",
  "detalles":[{"idEspecie":5,"pesoKg":320.5,"precioPlayaKg":6.5},{"idEspecie":12,"pesoKg":80}],
  "enviadoEn":"2026-11-10T11:02:00-05"}'::jsonb,
  (SELECT id_usuario FROM usuario WHERE dni = '40000017'));       -- reintento idéntico tras un corte
SELECT count(*) AS detalles_guardados FROM detalle_desembarque
 WHERE id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';

\echo '--- P2. Validación: un resultado Observado clasifica el desembarque y crea alerta MEDIA'
CALL sp_guardar_validacion('9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81', '[
  {"regla":"PERMISO_VIGENTE","nivel":"CONFORME","mensaje":"Permiso vigente hasta 31/12/2027"},
  {"regla":"ESPECIE_ARTE","nivel":"CONFORME","mensaje":"Especie y arte autorizados"},
  {"regla":"VEDA","nivel":"CONFORME","mensaje":"Sin veda vigente"},
  {"regla":"TALLA_MINIMA","nivel":"OBSERVADO","mensaje":"14 % bajo talla; tolerancia 10 %","norma":"R.M. 209-2001-PE"},
  {"regla":"ZONA_ARTE","nivel":"CONFORME","mensaje":"Combinación permitida"}]');
SELECT estado_validacion FROM desembarque WHERE id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';
SELECT tipo, prioridad, estado FROM alerta WHERE id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';

\echo '--- P3. Constancia y lotes con control de saldo'
SELECT fn_emitir_constancia('9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81', 'https://sirdepa.pe') AS constancia;
SELECT id_detalle AS det FROM detalle_desembarque
 WHERE id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81' AND id_especie = 5 \gset
CALL sp_asignar_lote(:det, 25, 300, 'ABC-123', '45678912');   -- 300 de 320,5 kg: se acepta
CALL sp_asignar_lote(:det, 26, 50, 'ABC-124', '45678913');    -- 50 kg más: se rechaza

\echo '--- P4. Verificación pública: hash correcto y hash alterado'
SELECT fn_verificar(l.codigo_lote, l.hash_qr)->>'validez' AS hash_correcto,
       fn_verificar(l.codigo_lote, repeat('0', 64))->>'validez' AS hash_alterado,
       fn_verificar(l.codigo_lote, l.hash_qr) ? 'dni' AS expone_dni
  FROM lote_destino l JOIN detalle_desembarque dd USING (id_detalle)
 WHERE dd.id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';

\echo '--- P5. Anulación: la constancia y el lote pasan a NO VÁLIDA'
UPDATE desembarque SET estado_registro = 'ANULADO', motivo_anulacion = 'Error de digitación de especie'
 WHERE id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';
SELECT c.estado AS constancia, l.estado AS lote, fn_verificar(l.codigo_lote, l.hash_qr)->>'validez' AS verificacion
  FROM constancia c JOIN detalle_desembarque dd USING (id_desembarque) JOIN lote_destino l USING (id_detalle)
 WHERE c.id_desembarque = '9b2e6a51-8c3d-4f7e-b1a2-0c4d5e6f7a81';

\echo '--- P6. Auditoría: eventos registrados e intento de borrado'
SELECT tabla, operacion, count(*) FROM auditoria
 WHERE id_usuario = (SELECT id_usuario FROM usuario WHERE dni = '40000017') GROUP BY 1, 2 ORDER BY 1, 2;
DELETE FROM auditoria WHERE id_auditoria = 1;

\echo '--- P7. Restricciones de dominio'
INSERT INTO embarcacion (matricula, nombre, eslora_m, bodega_m3, categoria, id_armador)
VALUES ('PT-99999-BM', 'Prueba', 12, 40, 'ARTESANAL', 1);
INSERT INTO talla_minima (id_especie, talla_min_cm, tolerancia_pct, norma, vigente_desde)
VALUES (5, 22, 10, 'R.M. prueba', DATE '2026-01-01');

SET CONSTRAINTS ALL IMMEDIATE;   -- verifica las restricciones diferidas pendientes antes de 04_seguridad.sql
SET CONSTRAINTS ALL DEFERRED;
\echo '--- P8. Seguridad: rol de la API con RLS y rol de verificación'
\i 04_seguridad.sql
SET ROLE sirdepa_app;
SET sirdepa.rol = 'REGISTRADOR'; SET sirdepa.id_lugar = '17';
SELECT count(DISTINCT id_lugar) AS lugares_visibles, count(*) AS desembarques_visibles FROM desembarque;
RESET ROLE;
SET ROLE sirdepa_verificacion;
SELECT count(*) FROM desembarque;
SELECT fn_verificar('SIR-000010', 'x')->>'validez' AS verificacion_publica;
RESET ROLE;

\echo '--- P9. Mismo UUID con datos distintos: no sobrescribe y queda como conflicto (8.3.3)'
SELECT * FROM fn_registrar_desembarque('{
  "id":"7c1d2e3f-4a5b-4c6d-8e7f-901a2b3c4d5e","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-11T02:00:00-05","fechaHoraArribo":"2026-11-11T09:00:00-05","tripulantes":3,
  "registradoEn":"2026-11-11T09:12:00-05","detalles":[{"idEspecie":5,"pesoKg":150}]}'::jsonb, (SELECT id_usuario FROM usuario WHERE dni = '40000017'));
SELECT * FROM fn_registrar_desembarque('{
  "id":"7c1d2e3f-4a5b-4c6d-8e7f-901a2b3c4d5e","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-11T02:00:00-05","fechaHoraArribo":"2026-11-11T09:00:00-05","tripulantes":3,
  "registradoEn":"2026-11-11T09:12:00-05","detalles":[{"idEspecie":5,"pesoKg":510}]}'::jsonb, (SELECT id_usuario FROM usuario WHERE dni = '40000017'));
SELECT sum(peso_kg) AS kg_guardados FROM detalle_desembarque
 WHERE id_desembarque = '7c1d2e3f-4a5b-4c6d-8e7f-901a2b3c4d5e';
SELECT operacion, (datos_antes_despues->>'hash_guardado') <> (datos_antes_despues->>'hash_recibido') AS hashes_distintos,
       datos_antes_despues->'recibido'->'detalles'->0->>'pesoKg' AS kg_recibidos
  FROM auditoria WHERE id_registro = '7c1d2e3f-4a5b-4c6d-8e7f-901a2b3c4d5e' AND operacion = 'C';

\echo '--- P10. Cardinalidad 1..N: un desembarque sin detalle se rechaza al confirmar'
SAVEPOINT p10;
INSERT INTO desembarque (id_desembarque, id_embarcacion, id_lugar, id_registrador, id_zona, id_arte,
                         fecha_zarpe, fecha_hora_arribo, tripulantes, registrado_en)
VALUES ('1a2b3c4d-0000-4000-8000-000000000010', 12345, 17, (SELECT id_usuario FROM usuario WHERE dni = '40000017'), 42, 1,
        '2026-11-12 02:00-05', '2026-11-12 09:00-05', 3, '2026-11-12 09:10-05');
SET CONSTRAINTS trg_desembarque_con_detalle IMMEDIATE;      -- adelanta la verificación del COMMIT
ROLLBACK TO SAVEPOINT p10;
SET CONSTRAINTS ALL DEFERRED;

\echo '--- P11. Un permiso sin especies ni artes autorizados se rechaza al confirmar'
SAVEPOINT p11;
INSERT INTO permiso_pesca (id_embarcacion, num_resolucion, entidad_emisora, fecha_emision, fecha_vencimiento)
VALUES (12345, 'R.D. PRUEBA-11', 'DIREPRO Piura', '2026-01-10', '2028-01-10');
SET CONSTRAINTS trg_permiso_con_especie_arte IMMEDIATE;
ROLLBACK TO SAVEPOINT p11;
SET CONSTRAINTS ALL DEFERRED;

\echo '--- P12. Constancia insertada directamente para un No conforme: se rechaza'
SELECT creado FROM fn_registrar_desembarque('{
  "id":"5e6f7a8b-1111-4c2d-9e3f-4a5b6c7d8e9f","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-13T02:00:00-05","fechaHoraArribo":"2026-11-13T08:40:00-05","tripulantes":4,
  "registradoEn":"2026-11-13T08:55:00-05","detalles":[{"idEspecie":5,"pesoKg":200}]}'::jsonb, (SELECT id_usuario FROM usuario WHERE dni = '40000017'));
CALL sp_guardar_validacion('5e6f7a8b-1111-4c2d-9e3f-4a5b6c7d8e9f', '[
  {"regla":"PERMISO_VIGENTE","nivel":"NO_CONFORME","mensaje":"Permiso vencido el 30/10/2026"},
  {"regla":"ESPECIE_ARTE","nivel":"CONFORME","mensaje":"Especie y arte autorizados"},
  {"regla":"VEDA","nivel":"CONFORME","mensaje":"Sin veda vigente"},
  {"regla":"TALLA_MINIMA","nivel":"CONFORME","mensaje":"Dentro de la tolerancia"},
  {"regla":"ZONA_ARTE","nivel":"CONFORME","mensaje":"Combinación permitida"}]');
INSERT INTO constancia (id_desembarque, codigo, hash_sha256, url_qr)
VALUES ('5e6f7a8b-1111-4c2d-9e3f-4a5b6c7d8e9f', 'SIR-PRUEBA', repeat('a', 64), 'https://sirdepa.pe/v/SIR-PRUEBA');

\echo '--- P13. Lote insertado directamente sin constancia vigente: se rechaza'
INSERT INTO lote_destino (id_detalle, id_comprador, codigo_lote, hash_qr, peso_kg)
SELECT id_detalle, 25, 'SIR-PRUEBA-L01', repeat('b', 64), 50 FROM detalle_desembarque
 WHERE id_desembarque = '5e6f7a8b-1111-4c2d-9e3f-4a5b6c7d8e9f';

\echo '--- P14. Catálogo desactualizado: el definitivo difiere del preliminar y se explica (8.3.4)'
SELECT creado FROM fn_registrar_desembarque('{
  "id":"3f4e5d6c-2222-4b3a-8c9d-0e1f2a3b4c5d","idEmbarcacion":12345,"idLugar":17,"idZona":42,"idArte":1,
  "fechaZarpe":"2026-11-21T02:00:00-05","fechaHoraArribo":"2026-11-21T08:30:00-05","tripulantes":4,
  "validacionPreliminar":"CONFORME","catalogoAl":"2026-11-18T06:00:00-05",
  "registradoEn":"2026-11-21T08:44:00-05","detalles":[{"idEspecie":5,"pesoKg":260}]}'::jsonb, (SELECT id_usuario FROM usuario WHERE dni = '40000017'));
CALL sp_guardar_validacion('3f4e5d6c-2222-4b3a-8c9d-0e1f2a3b4c5d', '[
  {"regla":"PERMISO_VIGENTE","nivel":"CONFORME","mensaje":"Permiso vigente hasta 31/12/2027"},
  {"regla":"ESPECIE_ARTE","nivel":"CONFORME","mensaje":"Especie y arte autorizados"},
  {"regla":"VEDA","nivel":"NO_CONFORME","mensaje":"Especie en veda desde el 20/11/2026","norma":"Veda registrada el 20/11/2026"},
  {"regla":"TALLA_MINIMA","nivel":"CONFORME","mensaje":"Dentro de la tolerancia"},
  {"regla":"ZONA_ARTE","nivel":"CONFORME","mensaje":"Combinación permitida"}]');
SELECT validacion_preliminar, estado_validacion, motivo_cambio_resultado FROM desembarque
 WHERE id_desembarque = '3f4e5d6c-2222-4b3a-8c9d-0e1f2a3b4c5d';
SELECT datos_antes_despues->'antes'->>'validacion_preliminar' AS preliminar,
       datos_antes_despues->'despues'->>'estado_validacion' AS definitivo,
       datos_antes_despues->'despues'->>'motivo_cambio_resultado' IS NOT NULL AS motivo_en_bitacora
  FROM auditoria WHERE id_registro = '3f4e5d6c-2222-4b3a-8c9d-0e1f2a3b4c5d' AND operacion = 'U';

\echo '--- P15. Validación incompleta (cuatro reglas): se rechaza al confirmar'
SAVEPOINT p15;
CALL sp_guardar_validacion('3f4e5d6c-2222-4b3a-8c9d-0e1f2a3b4c5d', '[
  {"regla":"PERMISO_VIGENTE","nivel":"CONFORME","mensaje":"Permiso vigente"},
  {"regla":"ESPECIE_ARTE","nivel":"CONFORME","mensaje":"Especie y arte autorizados"},
  {"regla":"VEDA","nivel":"CONFORME","mensaje":"Sin veda vigente"},
  {"regla":"TALLA_MINIMA","nivel":"CONFORME","mensaje":"Dentro de la tolerancia"}]');
SET CONSTRAINTS trg_cinco_resultados IMMEDIATE;
ROLLBACK TO SAVEPOINT p15;
SET CONSTRAINTS ALL DEFERRED;

ROLLBACK;
