# Prototipos

Prototipos navegables de SIRDEPA (Anexo B del informe) usados para validar los requerimientos con el personal del DPA.

**Prototipo en Figma:** https://www.figma.com/design/YPmckpjhiQCBb0yUMqnayR

El archivo tiene tres páginas:

- **Sistema de diseño**: colores, tipografía, botones, campos, chips de estado y componentes.
- **Baja fidelidad**: ocho bocetos (L01–L08) del flujo de registro.
- **Alta fidelidad**: 10 pantallas de la app móvil (A01–A10), 3 del portal de gestión (W01–W03: tablero, alertas y reportes) y 6 de la web para el patrón, el comprador y la verificación pública (W04–W09), enlazadas como prototipo navegable.

Para recorrerlo, abrir el archivo y pulsar *Present* en la página de alta fidelidad; los flujos empiezan en A01, W01, W04 y W07.

## Pantallas prototipadas

| Plataforma | Pantalla | Historias |
|---|---|---|
| App móvil | Ingreso con DNI, PIN y código SMS | HU02 |
| App móvil | Nuevo desembarque: búsqueda de embarcación por matrícula | HU06 |
| App móvil | Detalle por especie con total automático | HU07 |
| App móvil | Muestreo de tallas | HU10 |
| App móvil | Resultado de validación (Conforme / Observado / No conforme) | HU09 |
| App móvil | Constancia con QR y envío por SMS | HU11 |
| App móvil | Asignación de lotes con saldo pendiente | HU12 |
| App móvil | Indicador de registros pendientes de sincronizar | HU08 |
| App móvil | Aviso de arribo del patrón | HU20 |
| Web pública | Verificación de constancia por QR | HU13 |
| Portal web | Usuarios, embarcaciones y permisos | HU01, HU03, HU04 |
| Portal web | Catálogo normativo: especies, tallas, artes, cuadrículas y vedas | HU05 |
| Portal web | Bandeja de alertas del fiscalizador | HU15 |
| Portal web | Tablero de indicadores y cierre diario | HU16, HU24 |
| Portal web | Reportes para IMARPE y exportación SITRAPESCA | HU17, HU18 |

Criterios de diseño que deben respetar (RNF01–RNF03): registro en ≤ 5 pantallas, botones de al menos 48 × 48 dp, contraste ≥ 4,5:1 y etiquetas en el lenguaje del sector.

## Interfaces administrativas (W10–W13)

`Alta_fidelidad_portal_administracion_W10_W13.png` reúne las pantallas de mantenimiento del portal: embarcaciones (W10, RF02),
permisos de pesca (W11, RF03), usuarios y roles (W12, RF01) y catálogo normativo (W13, RF04). Siguen el mismo patrón de lista
con filtros y formulario con validación en línea; W10 muestra abierta la guía rápida del botón de ayuda.

## Evaluación heurística entre grupos

El Grupo 5 evaluó el prototipo con las diez heurísticas de Nielsen (`Evaluacion_heuristica_Grupo5_1.png` y `_2.png`).
Las mejoras aplicadas (sección 9.3.4 del informe) se ven en `Mejoras_heuristica_app_A05_A09.png` y `Mejoras_heuristica_portal_W01.png`:

| Heurística | Sev. | Mejora |
|---|---|---|
| 3. Control y libertad | 1 | A09: «Editar» y «Anular lote» mientras el comprador no confirme. |
| 4. Consistencia | 2 | Portal: ítem activo del menú con texto e ícono oscuros sobre fondo blanco. |
| 7. Flexibilidad | 2 | A05: selección múltiple de las especies del permiso. |
| 8. Diseño minimalista | 1 | W01: bloques inferiores agrupados en pestañas. |
| 10. Ayuda | 2 | Botón «?» con guía rápida en la barra superior de todas las pantallas. |
