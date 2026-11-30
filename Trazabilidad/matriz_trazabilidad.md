# Matriz de trazabilidad - SIRDEPA

Relaciona cada requerimiento funcional con la necesidad que lo origina, el caso de uso que lo realiza, la historia de usuario que lo implementa, su épica y el Sprint en que se planificó. Es la Tabla 13 del informe (capítulo 2) y se mantiene igual en el informe, en Jira y en este repositorio.

## Necesidad – requerimiento – caso de uso – historia de usuario – Sprint

| RF | Necesidad | Caso de uso | Historia de usuario | Épica | Sprint |
|---|---|---|---|---|---|
| RF01 | N03, N11 | CU01, CU19 | HU01, HU02 | E1 | 1 |
| RF02 | N02, N06 | CU02 | HU03 | E1 | 1 |
| RF03 | N06, N07 | CU02 | HU04 | E1 | 1 |
| RF04 | N11 | CU03 | HU05 | E1 | 1 |
| RF05 | N01 | CU04 | HU20 | E2 | 1 |
| RF06 | N01, N04 | CU05 | HU06 | E2 | 1 |
| RF07 | N01, N09 | CU05 | HU07 | E2 | 1 |
| RF08 | N01 | CU05 | HU22 | E2 | 3* |
| RF09 | N09 | CU05 (ext. muestreo) | HU10 | E3 | 2 |
| RF10 | N07 | CU06 | HU09 | E3 | 2 |
| RF11 | N07 | CU05 (ext. fotos) | HU23 | E2 | 1 |
| RF12 | N01 | CU15 | HU08 | E2 | 2 |
| RF13 | N03, N08 | CU07 | HU11 | E4 | 2 |
| RF14 | N02, N08 | CU08 | HU12 | E4 | 2 |
| RF15 | N08 | CU09 | HU14 | E4 | 3 |
| RF16 | N07, N08 | CU10 | HU13 | E4 | 2 |
| RF17 | N07 | CU11 | HU15 | E5 | 3 |
| RF18 | N06 | CU13 | HU16 | E6 | 3 |
| RF19 | N09 | CU14 | HU17 | E6 | 3 |
| RF20 | N10 | CU17 | HU18 | E6 | 3 |
| RF21 | N05 | CU12 | HU19 | E6 | 3 |
| RF22 | N07 | CU11 y aviso automático diario | HU15, HU04 | E5, E1 | 3, 1 |
| RF23 | N07 | CU16 | HU21 | E5 | 2 |
| RF24 | N06 | CU18 | HU24 | E6 | 3 |
| RF25 | N09 | CU03, CU14 | HU25 | E6 | 3 |

(\*) HU22 es «C» en MoSCoW: entra al Sprint 3 solo si la velocidad del equipo lo permite.

**Resultado de la verificación.** Los 25 RF tienen al menos una necesidad, un caso de uso y una historia de usuario; los 19 casos de uso realizan al menos un RF, y las 25 historias están planificadas en un Sprint. Ninguna historia del backlog queda sin RF: las historias que figuraban en Jira sin requerimiento (posición GPS y mapa de embarcaciones en faena) se retiraron del proyecto, y el panel de cuotas se formalizó como RF25.

## Pantallas del prototipo – requerimientos

Cada pantalla del prototipo de Figma (capítulo 9, Tabla 53 del informe) y los requerimientos que demuestra.

| Pantalla | Usuario | Requerimientos | Evidencia en la pantalla |
|---|---|---|---|
| A01 · Ingreso | Registrador | RF01, RNF08 | DNI y PIN con código SMS; aviso de ingreso con PIN sin señal. |
| A02 · Inicio | Registrador | RF05, RF12, RF22 | Avisos de arribo del día; barra de pendientes sin conexión; chip «Sin permiso». |
| A03 · Paso 1 | Registrador | RF02, RF03, RF06 | Búsqueda por matrícula; permiso vigente y especies autorizadas; aviso vinculado. |
| A04 · Paso 2 | Registrador | RF06, RNF09, RD08 | Zarpe y arribo; cuadrícula C-0412 sin coordenadas; «Dentro de 5 millas»; arte de pesca. |
| A05 · Paso 3 | Registrador | RF07, RF08, RF09 | Kilos por especie, botón de balanza Bluetooth, chip de 30 tallas y total automático. |
| A06 · Paso 4 | Registrador | RF06, RF10, RF11 | Resumen para revisar, hasta tres fotos y validación preliminar. |
| A07 · Resultado | Registrador | RF10, RF13, RF22 | Resultado por regla con norma; constancia SIR-000123 con QR; SMS al armador. |
| A08 · Guardado sin conexión | Registrador | RF12, RNF07 | Código interno UUID; constancia pendiente hasta sincronizar. |
| A09 · Asignar lotes | Registrador | RF14 | Saldo por especie; lote con comprador, placa y conductor; error al superar el saldo. |
| A10 · Sincronización | Registrador | RF04, RF12, RNF07 | Progreso de envío, registro que requiere corrección y catálogo actualizado. |
| W01 · Tablero del DPA | Administrador del DPA | RF18, RF22, RF24, RF03 | Indicadores, kilos por especie, resultados, cierre del día y permisos por vencer. |
| W02 · Bandeja de alertas | Fiscalizador | RF16, RF17, RF22 | Alertas por prioridad, verificación rápida de QR y registro de actuación. |
| W03 · Reportes y cuotas | Analista | RF19, RF20, RF25 | Avance frente al límite con alerta al 80 %; reporte IMARPE y archivo SITRAPESCA. |
| W04 · Ingreso web | Armador, comprador | RF01, RNF08 | DNI y código SMS de 6 dígitos, sin correo. |
| W05 · Aviso de arribo | Armador | RF05 | Lugar, hora estimada y captura aproximada. |
| W06 · Historial | Armador | RF21, RF13 | Desembarques con su resultado y descarga de constancias. |
| W07 · Verificación válida | Cualquier persona | RF16, RNF09, RNF10 | VÁLIDA, datos del lote sin datos personales y huella (hash). |
| W08 · Confirmar recepción | Comprador | RF15 | Lote asignado a su RUC y confirmación explícita. |
| W09 · Verificación no válida | Cualquier persona | RF16, RF23 | NO VÁLIDA por anulación, con motivo y fecha. |
| W10 · Embarcaciones | Administrador del DPA | RF02, RD01 | Alta con armador y cuenta; bodega > 32,6 m³ rechazada; baja sin borrar; guía rápida. |
| W11 · Permisos de pesca | Administrador del DPA | RF03, RF22 | Historial; resolución con especies, artes y PDF; avisos de vencimiento. |
| W12 · Usuarios y roles | Administrador del DPA | RF01, RNF08 | Cuentas por rol; desbloquear, restablecer PIN y desactivar; sin correo. |
| W13 · Catálogo normativo | Administrador del sistema | RF04, RD03, RD04 | Vedas, tallas, artes, cuadrículas y límites con su norma y vigencia. |

Los requerimientos completos (RF, RNF y RD) están en [Documentacion/requerimientos.md](../Documentacion/requerimientos.md), y el backlog en [backlog.md](backlog.md).

## Matriz consolidada: requerimiento – diseño – base de datos – API – interfaz

Amplía la matriz anterior hasta el diseño detallado (Tabla 15 del informe corregido). Consolida las Tablas 3, 27, 28, 29, 37, 41 y 53 del informe observado.

| RF | Nec. | Caso de uso | HU · sprint | Módulo y componente | Decisión de diseño o patrón | Objetos de la base de datos | Endpoint de la API | Pantallas |
|---|---|---|---|---|---|---|---|---|
| RF01 | N03, N11 | CU01, CU19 | HU01, HU02 · S1 | M1 · Filtro de seguridad (JWT y roles) y servicio de cuentas | DNI + PIN + SMS sin correo; PIN con Argon2; bloqueo tras 5 intentos; RLS (8.4) | usuario, rol, codigo_otp, sesion; trg_aud_usuario | POST /auth/otp, /auth/token; GET, POST, PATCH /usuarios | A01, W04, W12 |
| RF02 | N02, N06 | CU02 | HU03 · S1 | M2 · Servicio de maestros; repositorio JPA | Bloqueo optimista por versión (Tabla 45); baja lógica | embarcacion (ck_embarcacion_bodega), armador; trg_upd_emb | GET, POST, PATCH /embarcaciones; PATCH …/baja | W10, A03 |
| RF03 | N06, N07 | CU02 | HU04 · S1 | M2 · Servicio de maestros; tarea de avisos de vencimiento | Se registra, no se emite (Tabla 5); mínimo una especie y un arte | permiso_pesca, permiso_especie, permiso_arte; trg_permiso_con_especie_arte, trg_aud_permiso | GET, POST /embarcaciones/{id}/permisos; PATCH /permisos/{id} | W11, A03 |
| RF04 | N11 | CU03 | HU05 · S1 | M3 · Servicio de catálogo; sincronización por diferencias | Reglas parametrizadas con norma y vigencia (Tabla 29) | especie, talla_minima (ex_talla_solapada), veda, arte_pesca, zona_pesca, limite_captura; trg_upd_* | GET, POST, PATCH /catalogo/{tipo}; GET /catalogo?desde= | W13, A10 |
| RF05 | N01 | CU04 | HU20 · S1 | M4 · Servicio de registro (avisos) | Web móvil sin instalar (Tabla 29) | aviso_arribo; uq_desembarque_aviso | POST /avisos-arribo | W05, A02 |
| RF06 | N01, N04 | CU05 | HU06 · S1 | M4 · App (MVVM + Room); controlador de sincronización | Offline-first; UUID del celular; Repositorio (Tabla 28) | desembarque; fn_registrar_desembarque; trg_desembarque_con_detalle | POST /sync/desembarques | A03, A04, A06 |
| RF07 | N01, N09 | CU05 | HU07 · S1 | M4 · App (registro) | Total automático; selección múltiple de especies | detalle_desembarque (uq_detalle_especie); trg_detalle_minimo | POST /sync/desembarques | A05 |
| RF08 | N01 | CU05 | HU22 · S3* | M4 · Adaptador de balanza Bluetooth | Adaptador (Tabla 28) | detalle_desembarque.peso_kg | — (se lee en el celular) | A05 |
| RF09 | N09 | CU05 | HU10 · S2 | M4 · App (muestreo) | % bajo talla calculado en el celular | muestreo_talla (uq_muestreo_detalle) | POST /sync/desembarques | A05 |
| RF10 | N07 | CU06 | HU09 · S2 | M5 · Motor de validación (dominio) | Strategy: una clase por regla; validación en dos niveles | resultado_validacion (uq_resultado_regla); sp_guardar_validacion; trg_cinco_resultados | Dentro de POST /sync/desembarques | A06, A07 |
| RF11 | N07 | CU05 | HU23 · S1 | M4 · Almacenamiento de objetos | Fotos fuera de la base de datos | evidencia_foto; trg_max_fotos | POST /desembarques/{id}/fotos | A06 |
| RF12 | N01 | CU15 | HU08 · S2 | App: Room cifrado y WorkManager; receptor idempotente | UUID + hash del contenido; catálogo con versión (8.3.3 y 8.3.4) | desembarque.hash_contenido, catalogo_celular, motivo_cambio_resultado | POST /sync/desembarques; GET /catalogo?desde= | A08, A10 |
| RF13 | N03, N08 | CU07 | HU11 · S2 | M6 · Servicio de trazabilidad; generador de PDF y QR | Solo con el resultado del servidor; Observador + bandeja de salida | constancia; fn_emitir_constancia; trg_constancia_requiere_resultado; notificacion | Se emite al validar; GET /verificacion/{codigo} | A07, W06 |
| RF14 | N02, N08 | CU08 | HU12 · S2 | M6 · Servicio de trazabilidad | Transacción ACID y bloqueo pesimista (Tabla 45) | lote_destino; sp_asignar_lote; trg_control_saldo_lote; trg_lote_requiere_constancia | POST /desembarques/{id}/lotes; GET, POST /compradores | A09 |
| RF15 | N08 | CU09 | HU14 · S3 | M6 · Servicio de trazabilidad | DNI + código SMS; solo sus lotes | lote_destino (estado, recibido_en) | POST /lotes/{codigo}/recepcion | W08 |
| RF16 | N07, N08 | CU10 | HU13 · S2 | M6 · Verificación pública | Función de solo lectura sin datos personales; DTO | v_verificacion_publica, fn_verificar; uq_lote_codigo, uq_constancia_codigo | GET /verificacion/{codigo}?h= | W07, W09, W02 |
| RF17 | N07 | CU11 | HU15 · S3 | M7 · Servicio de fiscalización | Acta vinculada a la alerta | inspeccion | POST /alertas/{id}/actuaciones | W02 |
| RF18 | N06 | CU13 | HU16 · S3 | M8 · Servicio de información | Vista materializada y CLUSTER (7.2) | mv_tablero_diario; ix_desembarque_lugar_arribo | GET /tablero | W01 |
| RF19 | N09 | CU14 | HU17 · S3 | M8 · Servicio de información | Reportes desde la réplica (Tabla 29) | mv_tablero_diario y consultas de reporte | GET /reportes/imarpe | W03 |
| RF20 | N10 | CU17 | HU18 · S3 | M8 · Adaptador de archivo del SITRAPESCA | Integración por archivo (Tabla 5) | v_exportacion_sitrapesca | GET /exportaciones/sitrapesca | W03 |
| RF21 | N05 | CU12 | HU19 · S3 | M6 · Web móvil del armador | RLS: solo sus embarcaciones | desembarque (ix_desembarque_embarcacion_arribo), constancia | GET /mis-desembarques | W06 |
| RF22 | N07 | CU11 y aviso diario | HU15, HU04 · S3, S1 | M7 · Canal SSE; tarea de avisos; bandeja de salida | SMS asíncrono con reintentos; Observador | alerta (ix_alerta_pendiente); trg_alerta_validacion; notificacion | GET /alertas, /alertas/stream | W02, W01, A02 |
| RF23 | N07 | CU16 | HU21 · S2 | M7 · Servicio de registro (anulación) y auditoría | Motivo obligatorio; bitácora inmutable | auditoria (brin_auditoria_fecha); trg_aud_*, trg_auditoria_inmutable, trg_anular_derivados | PATCH /desembarques/{id}/anulacion | W09, W02 |
| RF24 | N06 | CU18 | HU24 · S3 | M8 · Servicio de información (cierre) | Transacción ACID | cierre_diario (ck_cierre_cuadre); sp_cerrar_dia | POST /cierres | W01 |
| RF25 | N09 | CU03, CU14 | HU25 · S3 | M8 · Servicio de información | Informa el avance; no controla cuotas | limite_captura; v_avance_cuotas; ix_mv_tablero_especie_fecha | GET /cuotas | W03 |

(*) HU22 es «C» en MoSCoW.
