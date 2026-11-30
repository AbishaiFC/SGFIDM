# SGFIDM — Fork de Material 3 · Informe de inventario completo

**Fecha:** 2026-11-12 · **Archivo:** SGFIDM (`aFdYIAXpAGeMysj6MFqgQI`) · **Página:** `Design System` (`189:1724`)
**Alcance ejecutado:** reconstrucción **100 % local** de los component sets principales del Material 3 Design Kit (Google, Figma Community) con la identidad SGFIDM (`02 — Tokens`).

---

## 1. Inventario entregado (8 secciones nuevas, `04`–`12 — Fork M3 …`)

| Sección | Sets | Variantes | Notas |
|---|---|---|---|
| `04 — Fork M3 · SGFIDM` | 6 (Button ×5 familias · Text Field) | 370 | Piloto validado visualmente |
| `05 — Fork M3 · Acciones` | 18 (Icon button ×3 · Icon togglable ×4 · Toggle ×4 · Segmented · Standard/Connected group ×2 · Split · FAB · Extended FAB) | 2 610 | Densidad de industria (150–300 variantes/set) |
| `06 — Fork M3 · Selección` | 3 (Checkboxes · Radio buttons · Switch) | 60 | — |
| `07 — Fork M3 · Chips` | 5 (Assistive · Filter · Input · Suggestion · Chip groups) | 248 | Chip groups localiza las 72 instancias anidadas |
| `08 — Fork M3 · Navegación` | 11 (App/Bottom app bars · Search bar ×2 · FAB menu · Nav bars ×2 · Nav rails ×2 · Tabs) | 70 | Contiene building blocks M3 anidados (documentado) |
| `09 — Fork M3 · Feedback` | 8 (Snackbar · Badges · Progress lineal/circular ×4 · Loading indicator · Plain tooltip) | 96 | — |
| `10 — Fork M3 · Contenedores` | 8 (Stacked/Horizontal card · Basic/List/Scrollable list dialogs · Menu ×2 · List) | 39 | Los 96 list-items anidados en `List` quedaron localizados |
| `11 — Fork M3 · Entrada` | 6 (Standard/Range/Centered sliders · Modal/Input/Docked date pickers) | 308 | — |
| `12 — Fork M3 · Listas` | 3 (List item · List item - Swipe · List item - Accordion) | 30 | List-items anidados en Contenedores quedaron localizados |
| **Total** | **68** | **3 831** | ~20 000 nodos |

Convenciones conservadas: anatomía M3, estructura de capas, propiedad `Prop=valor` en minúsculas, component properties re-creadas por set (TEXT/BOOLEAN/INSTANCE_SWAP), registro de instancias por variantes (no por copias).

## 2. Auditoría de independencia (verificada nodo a nodo)

| Métrica | Valor |
|---|---|
| Bindings a variables **remotas** (`Schemes/*`, `State Layers/*` M3, `Corner/*` M3) | **0** (tras reparación final sobre 2 011 nodos: 1 784 radios + 227 capas de interacción) |
| Estilos de texto **remotos** | **0** (todos mapeados a `SGFIDM/label|body|title|headline/*`) |
| Estilos de efecto **remotos** | **0** (elevaciones elevadas → `SGFIDM/elevation/raised`) |
| Colecciones de variables locales | `Semantic color` 37 · `Primitive color` 26 · `State Layers` 30 (nueva) · `Spacing` 8 · `Radius` 6 · `Opacity` 10 (recreadas) |
| Reglas de geometría | Todos los cornerRadius ≥ 13 ligados a `radius-xl` (12) o `radius-2xl` (16); `radius-md`/`sm` en resto — respeta "máx 16 px en sistema" |
| Foco | Nívea `focus-ring` a **1.5 px** en todos los sets (M3 usa 2–3 px) |
| Disabled | Opacidad de nodo → `opacity-40` (M3 usa 0.38 crudo) |

## 3. Dependencias externas residuales (decisión documentada)

Sí existen y están deliberadamente circunscritas: **instancias anidadas del M3 Design Kit** (solo como piezas internas de los componentes del fork):

- **Iconos del kit** (~8 800 instancias): glifos standalone Material Symbols; substituibles por `INSTANCE_SWAP` con un set propio.
- **Building blocks del kit** (~2 400 instancias): celdas de calendario, nav items, tabs, segmentos de progress/segmented/button-group, chips de snackbar, affordances, slots de card/dialog.
- El fork **no usa** ninguno como componente exportable — están contenidos dentro de nuestros Component Sets.

**Impacto operativo:** un archivo consumidor **necesita suscripción al M3 Design Kit** para resolver instancias anidadas hoy. Resolución en Fase 6: iconografía propia + sustitución de building blocks (ver Decisiones pendientes, conviene priorizar).

## 4. Hallazgos y reparaciones

| # | Hallazgo | Reparación |
|---|---|---|
| 1 | `Opacity` creada con fracciones (0–1) en scope OPACITY: visible como 0.4–0.1 % | Recreado en escala **percentual 0–100**; `opacity-10` añadido para el estado Focused de M3 |
| 2 | M3 `State Layers` con alpha embebido ausente en SGFIDM | Nueva colección `State Layers` (30 variables COLOR con alfa) — misma composición que el kit |
| 3 | Bindings `Corner/*` remotos del kit | Re-ligados en masa a `radius-*` locales según valor (Extra-small 4 → `radius-sm`; Large 16 → `radius-2xl`, cap 16) |
| 4 | Estados Hovered/Pressed/Focused: la librería atenuaba todo el control (alpha aplicada al nodo) | Alpha movido **al color** (`State Layers/*/Opacity-*`); el nodo mantiene opacidad 1 |
| 5 | Caso "Presssed" heredado de un typo del kit | Normalizado en el fork (`Pressed` → `pressed`) |
| 6 | Naming `SGFIDM/` estrictamente en minúsculas, consistente con `02 — Tokens` ✓ | aplicado en 68 sets |
| 7 | El runtime `use_figma` pierde el objeto `figma` esporádicamente | 1 component set por lote, transacciones con rollback completo; 0 restos tras 4 caídas |
| 8 | `Show supporting text#…` sin nodo (subcapa de instancia) | prop conservada, referencia sin nodo (igual que el kit) |

## 5. Decisiones pendientes (del equipo)

1. **`03 — Components`** (presets sobre instancias M3, 7 locales previos): ¿deprecada/renombrada a `Legacy`? Hoy conviven.
2. **Publicación** (Fase 6): ¿se publica como librería de equipo independiente (`SGFIDM — Design System`) o primero Code Connect? Hoy no publicada; los cruces `04`–`12` son organizativos, no de consumo.
3. **Iconografía propia** (prioridad sugerida): sustituir los ~8 800 iconos M3 por instancias equivalentes de Material Symbols Outlined ligadas a `SGFIDM/icon/*`, y/o reemplazar por un set propio. Es el único camino para levantar la dependencia residual del M3 kit.
4. **Building blocks M3** anidados (~2 400): ¿fork propio (calendar cell, nav item, tab segment) o se mantiene suscripción al M3 kit en consumidores?
5. **Fase 5 validación**: consumir el fork en 2–3 vistas reales de PWA/POS y auditoría de propagación de tokens (cambio de `primary` → verificación masiva en render).
6. **Sin estilos de color/cuadrícula por diseño de sistema**: los swatches de `02 — Tokens` son documentales; los tokens viven en variables. No se crearán Paint/Grid styles.

## 6. Confirmación de no modificación del producto

- Ninguna pantalla PWA/Boceto/Wireframe/Docs fue tocada.
- `03 — Components` intacto (por si se consulta).
- Ninguna variable o colección remota fue borrada; 1 784 radios y 227 capas de interacción fueron re-ligadas a locales; `SGFIDM · Material 3` (colección remota) queda intacta como referencia histórica.

*Fin del informe.*
