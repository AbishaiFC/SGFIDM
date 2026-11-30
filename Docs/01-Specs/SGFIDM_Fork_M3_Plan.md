# SGFIDM — Fork de Material 3 UI Kit · Auditoría y estrategia

**Fecha:** 2026-11-12 · **Archivo:** SGFIDM (`aFdYIAXpAGeMysj6MFqgQI`) · **Página:** `Design System` (`189:1724`)
**Estado:** Fase 1–4 (auditoría · preparación · adaptación · normalización) **completadas en todo el inventario M3 principal** — 68 sets locales, 3 831 variantes, **0 variables/estilos remotos** tras reparación final. Ver `Docs/04-Quality/informe-fork-m3-inventario-completo.md` para evidencia. Pendiente Fase 1 de Fase 5 (validación en PWA) y Fase 6 (publicación/Code Connect e iconografía propia).

> Documento de trabajo del fork. Complementa a `SGFIDM_DesignSystem_Specification_v1.0.md` (que describe el sistema tal como existía) y al informe `informe-validacion-tokens-m3-components.md` (intento previo por instancias, bloqueado y superado por este enfoque).

---

## 1. Decisiones tomadas (con el responsable del producto)

| # | Decisión |
|---|---|
| 1 | **Estrategia:** reconstruir componentes **100 % locales** sobre la referencia M3 (importación como referencia estructural + recreación como componentes propios). Sin dependencia permanente del kit M3. |
| 2 | **Ubicación:** mismo archivo `SGFIDM`, sección nueva `04 — Fork M3 · SGFIDM` en la página `Design System`. `03 — Components` queda intacto (presets sobre M3 previos, conservados sin tocar). |
| 3 | **Alcance del piloto:** Button (familia completa: 5 component sets × 50 variantes) y Text Field (120 variantes). El resto del inventario M3 se decide tras validar el piloto. |
| 4 | **Identidad:** la documentada en `02 — Tokens` (monocromo ink, Inter, feedback desaturado, foco tinta 1.5 px, bordes 1 px, radios ≤ 16, elevación funcional). |

## 2. Estado real del archivo al iniciar (verificado 2026-11-12)

- Página `Design System`: `01 — Overview`, `02 — Tokens`, `03 — Components` (presets sobre instancias M3 + 7 componentes locales previos: `SGFIDM/Text Field · Default`, `SGFIDM/Text Field · Password`, `SGFIDM/Button · Primary`, `SGFIDM/Button - text · Inline`, `icon/info`, `icon/visibility`, `Aviso · IMPORTANTE` — **conservados, no modificados**).
- Colecciones locales existentes: `Semantic color` (37: 33 + `primary-container`, `on-primary-container`, `on-surface`, `on-surface-variant`; las 4 nuevas con alias a primitivas), `Primitive color` (26, `neutral/ink-*` + hues de feedback), `SGFIDM · Material 3` (30 variables **remotas** del kit M3 importadas, 32 modos — solo referencia; el fork no la consume).
- Colecciones **recreadas** en Fase 2 según valores documentados: `Spacing` (8), `Radius` (6), `Opacity` (10: escala 0/4/8/**10**/12/16/40/60/80/100 — añadido `opacity-10` para el estado *Focused* de M3, que usa alpha 0.10).
- Estilos locales verificados: 12 de texto (`SGFIDM/*`), 3 de efecto (`SGFIDM/elevation/*`). Familia **Inter** disponible (400/500/600).
- Los componentes SGFIDM generados a mano (auditoría v1.0: Button 36 variantes, etc.) ya no están en la página; el enfoque vigente hasta ahora era "presets sobre instancias M3", descartado por incumplir el requisito de independencia.

## 3. Anatomía verificada del kit M3 (referencia)

`Button` del kit (`ab924dce…`, 50 variantes): ejes `Type=Round|Square` × `Size=XSmall|Small|Medium|Large|XLarge` × `State=Enabled|Hovered|Focused|Pressed|Disabled`. Propiedades: `Label text` (TEXT), `Show icon` (BOOLEAN), `Icon` (INSTANCE_SWAP), `Show focus indicator` (BOOLEAN). Estructura: `COMPONENT → Content (fill bind Schemes/Primary) → State-layer → Icon instance + TEXT Label (fill bind Schemes/On Primary)`. Hover/Pressed = `State-layer` con fill bind `State Layers/*/Opacity-08`; Focused = alpha 0.10; Disabled = opacidad de nodo 0.38. Label: Roboto Medium 16 px.

## 4. Mapa de tokens M3 → SGFIDM (aplicado a bindings)

| Variable M3 | Token SGFIDM | Nota |
|---|---|---|
| `Schemes/Primary` · `On Primary` | `primary` · `on-primary` | directo |
| `Schemes/Primary Container` · `On Primary Container` | `primary-container` · `on-primary-container` | alias ink-10 / ink-800 |
| `Schemes/Secondary Container` · `On Secondary Container` | `primary-container` · `on-primary-container` | tonal monocromo; SGFIDM no tiene rol secondary-container |
| `Schemes/Secondary` · `On Secondary` | `secondary` · `on-secondary` | roles de borde; se conserva por fidelidad |
| `Schemes/Surface` / `On Surface` | `surface` · `on-surface` | alias ink-800 |
| `Schemes/Surface Variant` / `On Surface Variant` | `surface-variant` · `on-surface-variant` | alias ink-10 / ink-500 |
| `Schemes/Surface Container` y rampas Lowest/Low/High/Highest | `surface-container` | único nivel en SGFIDM |
| `Schemes/Surface Tint` | `surface-container` | sin tint de elevación en SGFIDM (log) |
| `Schemes/Outline` · `Outline Variant` | `outline` · `outline-variant` | 1 px |
| `Schemes/Error` · `On Error` · `Error Container` · `On Error Container` | `error` · `on-error` · `error-container` · `on-error-container` | directo |
| `Schemes/Inverse Surface` · `Inverse On Surface` · `Inverse Primary` | `inverse-surface` · `on-inverse` · `primary` | inverse-primary aproximado (log) |
| `Schemes/Scrim` | `inverse-surface` | aproximación (log) |
| `Schemes/Tertiary*` | `primary*` equivalentes (log) | kit sin variantes tertiary salvo notas |
| `State Layers/X/Opacity-NN` | fill → token opaco equivalente de X; opacidad de nodo → `opacity-NN` | 8/10/12/16; 10 creado; scrims fuera de escala → 40 (log) |
| Disabled (alpha 0.38 cruda) | opacidad de nodo → `opacity-40` | aproximación documentada |

**Texto:** Roboto → **Inter** (mapeo wght 400/500/600); `Label` → estilo local **`SGFIDM/label/large`** (12.5/18, +0.15, Medium) en todas las tallas del eje Size (identidad tipográfica densa; decisión documentada, revisable).

**Geometría:** `Type=Round` → radio `radius-full` (píldora, permitido por la regla de pills en icon buttons/pills; el botón Round de M3 *es* una píldora). `Type=Square` → radio `radius-md` (6 px, botón SGFIDM). Nada supera 16 px en elementos de sistema.

**Focus:** indicador de foco M3 → bind a `focus-ring`, peso **1.5 px** (antes 2 px), nunca solo cambio de tono.

**Elevación:** estilos de efecto M3 remotos → estilo local `SGFIDM/elevation/raised` (botón elevated). Botones tonal/outline/text/filled: sin elevación.

## 5. Criterios de aceptación del piloto (por set)

- 0 bindings a variables remotas (`remote: true`) en nodos descendientes; 0 bindings a estilos remotos.
- Variantes completas (×50 por set Button; grid completa de Text Field) nombradas `Type=…, Size=…, State=…` en minúsculas de valor según convención SGFIDM.
- `Label` en Inter + `SGFIDM/label/large`; focus ring 1.5 px `focus-ring`.
- Nombres de componentes locales: `SGFIDM/Button` (filled), `SGFIDM/Button - elevated|tonal|outline|text`; Text Field: `SGFIDM/Text Field` con ejes Style/State/Text/Icons verbatim M3 en minúsculas.
- Screenshot de la rejilla por set; auditoría: conteo de nodos con boundVariables remotas = 0.

## 6. Limitaciones conocidas / fuera del piloto

- **Iconos**: el `INSTANCE_SWAP` `Icon` referencia instancias remotas del kit (Material Symbols). Se conservan como contenido swappable; migrarlos a instancias Material Symbols propias (o librería de iconos SGFIDM) es una fase posterior de iconografía. Logged.
- **`03 — Components`** (presets sobre M3) se conserva intacto; su convivencia con `04 — Fork M3 · SGFIDM` es temporal hasta la fase de producción.
- **Runtime `use_figma` inestable**: pérdida intermitente del objeto global `figma` (reintento funciona). Mitigación: lotes pequeños (1 component set por llamada), retorno de IDs, reintentos.
- **Licencia**: Material 3 Design Kit © Google, publicado en Figma Community con licencia abierta; anatomía y estructura (no recursos de marca Google) reutilizadas; atribución documentada en este fork.
