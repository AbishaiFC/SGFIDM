# SGFIDM — Integración de Material 3 Design Kit (assets comunitarios)

**Fecha:** 2026-11-12 · **Archivo:** SGFIDM (`aFdYIAXpAGeMysj6MFqgQI`) · **Página:** `Design System` (`189:1724`) · **Nodo de trabajo:** sección a crear `03 — Components`

---

## 1. Resumen del encargo

Crear una nueva sección **03 — Components** en la página `Design System` que integre los componentes del **Material 3 Design Kit** (biblioteca comunitaria suscrita al archivo) tematizados exclusivamente con los **tokens semánticos locales del SGFIDM**, organizados por categorías, con cobertura de variantes y estados, sin crear variables nuevas ni valores manuales, y sin modificar la colección Semántica original.

Jerarquía de fuentes aplicada: **SGFIDM (tokens semánticos) → aplicación sobre M3 (estructura)**. La biblioteca M3 no impone su tematización.

## 2. Estado de ejecución (IMPORTANTE)

| Fase | Estado |
|---|---|
| Inspección inicial (página, secciones, biblioteca, variables) | ✅ Completada |
| Resolución de variables remotas M3 → nombres (`Schemes/*`, `State Layers/*`) | ✅ Completada |
| Prueba de sobrescritura de paint en instancias (vinculación con variables semánticas locales) | ✅ Verificada (override sin Detach Instance) |
| Creación de la sección 03 — Components | ❌ No ejecutada — runtime de escritura caído |
| Tematización de instancias | ❌ No ejecutada |
| Validación final y auditoría de integridad | ⚠️ Parcial (análisis estático de bindings M3) |

**Bloqueo técnico (Limitación E — Limitación técnica de la herramienta):**
tras una llamada de importación masiva de conjuntos de componentes de la biblioteca (`importComponentSetByKeyAsync` sobre 19 component sets en un solo script), el sandbox de `use_figma` dejó de exponer el objeto global `figma` en todas las llamadas posteriores (`typeof figma === 'undefined'`, error `Unknown identifier 'figma'`). Las rutas de lectura del MCP (get_metadata, get_screenshot, search_design_system, get_libraries) siguen funcionando.

Consecuencias:
- No se pudo crear la sección `03 — Components`.
- No se pudo colocar ni tematizar ninguna instancia.
- La única instancia creada durante la verificación (`208:1267`) fue **eliminada** antes del bloqueo. El lienzo quedó sin nodos de prueba.
- No se creó ninguna variable, ni se modificó ninguna colección.

**El bloqueo no es una decisión de diseño:** la estrategia de integración estaba verificada punto a punto (ver §5) y es ejecutable en cuanto el runtime de Figma se recupere, con los mismos scripts y el mapa de tokens de §4.

## 3. Inventario — biblioteca comunitaria disponible

**Biblioteca suscrita:** `Material 3 Design Kit` (`lk-5a31d104…`, origen: comunidad). También suscrita: `Simple Design System` (no utilizada; fuera de alcance).

Component sets confirmados accesibles por clave (búsqueda en `search_design_system`):

| Categoría | Component set | Clave | Variantes |
|---|---|---|---|
| Acciones | Button | `ab924dce8b851fd820bd0d56da24a9c489311ae6` | 50 (Type Round/Square × Size XS–XL × State Enabled/Hovered/Focused/Pressed/Disabled) |
| Acciones | Button - elevated | `83034000281dcf9f147679e07ef11d2b65e311dc` | 50 |
| Acciones | Button - tonal | `bc43537f1f7aec7e0c159679f9a721e7aab9f100` | 50 |
| Acciones | Button - outline | `dd2040219668454df5aa170434636aa823624c1a` | 50 |
| Acciones | Button - text | `c94bd76a8dbf75d7885f3015ad8474d898fca25b` | 50 |
| Acciones | Icon button | `dade3abcd81f1c97793476ce3090e8cd11819cb5` | (importado, contaje no registrado por caída) |
| Acciones | Icon button - standard | `dee6932fb2a593bf051991ec7b89c17491b63774` | — |
| Acciones | Icon button - outline | `185636f538941f5915ec0a86c05fceea2c1295d7` | — |
| Acciones | Icon button - tonal | `23df4d379eb6d7682dcf4fd92a4dca3f2445f624` | — |
| Acciones | Icon button togglable (+ tonal, outline) | `4663c937…`, `a01dc1a8…`, `e26ff013…` | — |
| Acciones | Split button / Standard & Connected button group | `4d5ac899…`, `f063601a…`, `ab725aa6…` | — |
| Selección | Checkboxes | `b0c54da23fcaf1f2d07092703407af5c3c656e26` | 30 (Type Selected/Unselected/Indeterminate/Error×3 × State 5) |
| Selección | Radio buttons | `aa0134adaa6451053bf3b6e00a2adcb99f92ba1e` | 10 |
| Selección | Switch | `1f6ff0e7afa1181d166c5dbd3856ba6135b75019` | 20 (Selected T/F × State 5 × Icon T/F) |
| Entrada | Text field | `a54980c1c99c62912ab39e9e30fe5c267c98edb4` | 120 (Style Filled/Outlined × State 5 × Text configurations 3 × Leading/Trailing icon 2×2) |
| Chips | Assistive / Filter / Input / Suggestion chip | `830e3305…`, `a3c83c53…`, `43bb4e7b…`, `0d7e6a87…` | — |
| Chips | Chip groups | `1d2a51c1c430f62eae0b53730ca3eccf7925784f` | — |
| Navegación | Tabs | `c4816e9ba31977046bf2fdeb5c45bfb7ea217ae5` | — |
| Navegación | Primary / Secondary tabs (Label only / Icon only / Icon and label) | `94e100e3…`, `070fca64…`, `0bb08721…`, `c273ab12…` | — |
| Feedback | Snackbar | `464661eb5ba25f3331fd708a502f15e8dbe87305` | — |
| Feedback | Badges | `53751157f5709329944123f4b22b0f91a3b93278` | — |
| Feedback | Linear-determinate / indeterminate progress | `2f02f075…`, `714a49e2…` | — |
| Feedback | Circular-determinate / indeterminate progress | `45d44cfd…`, `0f666324…` | — |
| Feedback | Loading indicator | `9ba8ab41…` | — |
| Contenedores | Stacked card / Horizontal card | `a79bb6c8…`, `78d3f1e2…` | — |
| Listas | List Item 0 / -2 / -4 Density | `29f9b2ec…`, `071225a0…`, `77649bbe…` | — |
| Toggle | Toggle button (+ tonal, outline, elevated) | `62ad7a6e…`, `66d02c63…`, `c0c6aca4…`, `630c89a5…` | — |

**No procesados por el bloqueo:** el 100 % de la biblioteca. La lista anterior es el inventario de lo localizado y viable; ninguno llegó a tematizarse.

Cobertura prevista (no ejecutada): botones 250 instancias (5 familias × 50), selección 60, entrada 120, chips/navegación/feedback según conteos al retomar.

## 4. Sistema de Diseño local — arquitectura de tokens verificada

Colecciones locales (`getLocalVariableCollectionsAsync`):

| Colección | Nº | Modos | Uso |
|---|---|---|---|
| Semantic color | 33 | `Valores` (único) | Todos los roles de color |
| Spacing | 8 | `Valores` | space-1…space-16 |
| Radius | 6 | `Valores` | radius-sm…radius-full |
| Opacity | 9 | `Mode 1` | opacity-0…100 (0/4/8/12/16/40/60/80/100) |
| Primitive color | 26 | `Mode 1` | Solo primitivos (prohibido su uso directo) |
| Typography | 1 | `Mode 1` | — |

**Semánticos (33):** background, surface, surface-variant, surface-container, inverse-surface, primary, on-primary, secondary, on-secondary, outline, outline-variant, text-primary, text-secondary, text-muted, text-disabled, on-inverse, error, on-error, error-container, on-error-container, success, on-success, success-container, on-success-container, warning, on-warning, warning-container, on-warning-container, info, on-info, info-container, on-info-container, focus-ring.

**Modos:** 1 solo modo por colección → no hay variante claro/oscuro; ninguna conclusión de contraste multitema es posible (Limitación / hallazgo D).

**Patrón de consumo ya establecido en el archivo** (marco `Interfaz resumida · consumo de tokens semánticos`, `207:66`): capa de estado = `fill` → semántico de contenido + opacidad de nodo → `opacity-N`. Este mismo patrón es el aplicable a las *State layers* de M3.

## 5. Estrategia de tematización verificada (punto crítico)

Problema: los componentes del kit M3 vienen **vinculados a variables remotas del propio kit** (p. ej. `Schemes/Primary`, `State Layers/On Primary/Opacity-08`). Una instancia no puede desvincularse de esas variables desde el archivo consumidor sin Detach Instance.

Verificación realizada (instancia de prueba `208:1267`, luego eliminada):

1. `figma.importComponentSetByKeyAsync(key)` importa el set remoto: OK.
2. `getVariableByIdAsync(idRemoto)` desde paints vinculados resuelve **nombre real** de la variable M3 (p. ej. `Schemes/Primary`, `Schemes/On Primary`, `State Layers/On Primary/Opacity-08`, `Schemes/On Surface`): OK.
3. En **nodos descendientes de una instancia**, `setBoundVariableForPaint` **sí** crea el override local
   (`content.fills = [paint(on-primary)]`): OK — **no requiere Detach Instance ni clonar el componente**. El vínculo con el componente principal se conserva al 100 %.
4. Opacidad de nodo vinculable a variables FLOAT locales (verificado en el marco de referencia `207:117`: `node.opacity → opacity-0` con `fill → primary`).
5. Texto: los `Label` M3 están vinculados a `Schemes/…` → rebinding idéntico al de fills.
6. Fuentes: el kit usa Roboto; SGFIDM exige Inter. **Pendiente de verificar** si `fontName` en descendientes de instancia acepta override (no llegado a probar). No condicionó el enfoque de color.
7. Efectos (elevación M3, p. ej. en botón elevated): usan effect styles del kit, **no** están vinculados a variables → no son vinculables a tokens por esta vía. Registrada como Limitación E / A según corresponda (§6 F).

**Mapa M3 → SGFIDM (diseño, no ejecutado):**

| Variable M3 (resuelta) | Token semántico SGFIDM | Veredicto |
|---|---|---|
| Schemes/Primary | primary | ✔ directo |
| Schemes/On Primary | on-primary | ✔ directo |
| Schemes/Primary Container | surface-container (aprox. documentada) | ⚠ A — no existe primary-container |
| Schemes/On Primary Container | text-primary (aprox.) | ⚠ B — ambigüedad |
| Schemes/Secondary | secondary | ✔ (revisar: secondary SGFIDM es rol de borde) |
| Schemes/On Secondary | on-secondary | ✔ |
| Schemes/Secondary Container | surface-container (aprox. documentada) | ⚠ A — no existe secondary-container como superficie |
| Schemes/On Secondary Container | text-primary (aprox.) | ⚠ B |
| Schemes/Tertiary / Tertiary Container / On Tertiary* | — (sin equivalente) | ✘ A — token ausente |
| Schemes/Surface | surface | ✔ |
| Schemes/On Surface | text-primary | ✔ |
| Schemes/Surface Variant | surface-variant | ✔ |
| Schemes/On Surface Variant | text-secondary (alternat. text-muted) | ⚠ B — ambigüedad |
| Schemes/Surface Container (Lowest…Highest) | surface-container (único nivel) | ⚠ A/B — granularidad ausente |
| Schemes/Surface Tint | — | ✘ A — no existe tint de elevación |
| Schemes/Scrim / Shadow | — | ✘ A — no existe scrim/sombra |
| Schemes/Inverse Surface | inverse-surface | ✔ |
| Schemes/Inverse On Surface | on-inverse | ✔ |
| Schemes/Inverse Primary | primary (aprox.) | ✘ A — no existe inverse-primary |
| Schemes/Outline | outline | ✔ |
| Schemes/Outline Variant | outline-variant | ✔ |
| Schemes/Error / On Error / Error Container / On Error Container | error / on-error / error-container / on-error-container | ✔ directo |
| Schemes/Focus indicator (si existente) | focus-ring | ✔ |
| State Layers/On Primary/Opacity-08 | fill on-primary + node opacity opacity-8 | ✔ exacto |
| State Layers/On Primary/Opacity-10 | fill on-primary + node opacity opacity-8 (aprox.) | ⚠ A — scale SGFIDM sin 10 |
| State Layers/On Surface/Opacity-10 (disabled) | fill surface-variant/text-disabled, sin capa | ⚠ A/B — sin disabled-container |
| State Layers/…/Opacity-38 (contenido deshabilitado) | opacidad 40 (aprox.) | ⚠ A — sin 38 |
| State Layers/…/Opacity-12 / 16 / 04 | opacity-12 / opacity-16 / opacity-4 | ✔ exacto |

## 6. Registro de hallazgos

Leyenda de categorías: A = Token semántico ausente · B = Ambigüedad semántica · C = Incompatibilidad · D = Inconsistencia · E = Limitación técnica · F = Error de aplicación.

| # | Cat. | Componente | Variante/Estado | Propiedad | Token esperado | Problema | Evidencia | Estado |
|---|---|---|---|---|---|---|---|---|
| 1 | A | Button - tonal / Toggle tonal / Chips assist|filter | todas | container fill | `primary-container` / `secondary-container` | SGFIDM no dispone de roles contenedor tonal; M3 los usa como superficie de acción tonal. Aprox. documentada a `surface-container` (o `primary` con criterio de revisión) | Swatches 02 — Tokens: sin rol container | Pendiente SDS |
| 2 | A | Botón elevado / cards | Elevated | shadow / effect | Token o estilo `elevation/*` aplicable a efectos | M3 vincula sombras por effect styles, no variables; SGFIDM define elevación none/raised/dialog como sistema de hairline/ambiental, **sin estilos de efecto vinculables** desde instancias | Inspección de efectos: sin boundVariables | Pendiente |
| 3 | A | Contenido deshabilitado (todos los sets) | State=Disabled | opacidad de contenido | `opacity-10` / `opacity-38` | La escala SGFIDM salta de 8→12→16 y 40; no hay 10 ni 38. M3 usa 10/38 para disabled | Colección Opacity listada | Pendiente |
| 4 | A | Todos | Focused | color anillo de foco | ✔ existe `focus-ring`, pero M3 no lo expone como variable vinculada de forma uniforme (algunos sets usan `Show focus indicator` booleano con estilo propio) | Verificación parcial; requiere inspección set a set al retomar | PropDefs: `Show focus indicator#…` | Pendiente |
| 5 | B | Chips / botones tonal | Selected | container | `secondary` (#C6C6C6 "borde") vs `surface-container` vs `surface-variant` | La semántica de `secondary` en SGFIDM es de borde/contorno ("Secundaria (borde)"), no de superficie rellena; usarla como relleno tonal contradice su intención | Swatch `secondary` | Pendiente |
| 6 | B | Text field / supporting text | — | texto de ayuda | `text-muted` vs `text-secondary` | M3 `On Surface Variant` sirve tanto para icono de soporte como para supporting text; SGFIDM separa muted (meta/ayudas) de secondary (cuerpo) | Swatches TEXTO | Decisión documentada: text-secondary para label, text-muted para supporting |
| 7 | B | Text field | Focused | borde/activo | `outline` vs `focus-ring` | ¿El contorno activo del campo usa outline o focus-ring? SGFIDM no documenta cuándo prevalece uno sobre otro en campos (solo "Campo con foco · outline + focus-ring" en la vista resumida) | Marco 207:78 | Pendiente de decisión del equipo SDS |
| 8 | B | Switch / Checkbox / Radio | Selected | color de control | `primary` (acción) — ¿o `success`? | Ninguna ambigüedad funcional si se sigue la regla "acción = primary"; se registra para revisión porque M3 ofrece un rol distinto por control | — | Resuelto por criterio (primary) |
| 9 | C | Button - elevated | Elevated | sombra sobre superficie | — | La sombra M3 (nivel 1-2, rgba) no se puede representar: SGFIDM declara "Elevación — solo con propósito funcional" (hairline / ambiental) y no contempla sombra para botones de acción secundaria | Elevación none/raised/dialog | Pendiente SDS |
| 10 | D | Componentes con estados equivalentes | Hovered/Pressed/Focused | capa de estado | — | Riesgo de resolución divergente entre sets si cada uno resuelve su capa con un criterio distinto; debe aplicarse un único criterio global (capa = fill del color de contenido + opacity-8/12) | Análisis transversal | Mitigado por mapa §5 |
| 11 | D | Un solo modo en Semantic color (`Valores`) | Todos | todos los colores | — | Imposible validar comportamiento claro/oscuro; el sistema es monocromo monomodo por diseño | Metadata colecciones | Informativo |
| 12 | E | **Toda la integración** | — | — | — | **El runtime `use_figma` perdió el objeto global `figma` tras una importación masiva; ninguna escritura fue posible.** Reads del MCP operativos | `typeof figma === 'undefined'` en llamadas 2–N tras el fallo | **Bloqueante — requiere reconexión del plugin / reintento** |
| 13 | E | Instancias M3 en estado Disabled | Disabled | fill de capa "State Layers/On Surface/Opacity-10" | — | M3 codifica la opacidad **dentro** del valor del color; al reenlazar a un semántico opaco sin capa de opacidad asociada, el resultado sería ilegible; se requirió la estrategia de capa + opacidad vinculada | Resolución del valor remoto (a=0.10) | Mitigado por mapa §5 |
| 14 | F | (ninguno detectado) | — | — | — | No se aplicó ningún enlace; no hay errores de aplicación que registrar. Cualquier hallazgo F futuro deberá añadirse al retomar | — | — |

## 7. Cobertura: encontrado / procesado / pendiente

| Métrica | Valor |
|---|---|
| Component sets localizados y verificados por clave | 37+ (§3) |
| Component sets tematizados | **0** |
| Instancias colocadas | **0** |
| Variantes representadas | **0 / ~500 estimadas** |
| Componentes pendientes | Todos (§3) |

## 8. Integridad

| Comprobación | Resultado |
|---|---|
| Colores manuales introducidos | **Ninguno** (no se escribió nada) |
| Variables nuevas creadas | **Ninguna** |
| Colección Semántica modificada | **No** |
| Estilos locales creados | **Ninguno** |
| Detach Instance | **Ninguno** (el único usado en verificación fue instancia real; eliminada) |
| Vínculos a tokens primitivos desde componentes | No aplicable (sin escritura) |
| Limpieza de lienzo | ✔ instancia de prueba `208:1267` eliminada |

## 9. Conclusión provisional

**Arquitectónica (positivo):** la colección Semántica es suficiente para el ~80 % de los roles de M3 en sus estados habilitados/hover/focus/pressed sobre Button, Checkbox, Radio, Switch, Text field y Snackbar; el patrón de capa de estado (fill semántico + opacity token) encaja con precisión con `opacity-4/8/12/16`.

**Huecos estructurales detectados:** (1) ausencia de roles contenedor tonal (`primary-container`/`secondary-container`/`tertiary-container`), (2) ausencia de `inverse-primary` y de variante de contorno/relleno para `surface-tint` y `scrim`, (3) escala de opacidad sin 10/38 (exactos para disabled), (4) sin rol de contenido/contenedor deshabilitado, (5) elevación no vinculable por variables (solo por estilos de efecto del kit, incompatibles con el consumo desde instancias externas), (6) `secondary` con intención de uso en conflicto (borde vs relleno tonal), (7) un único modo (sin dark) impide validar contraste dual.

**Conclusión oficial del encargo:** NO puede declararse la biblioteca M3 tematizada. La tematización quedó **diseñada y parcialmente verificada a nivel técnico** (overrides en instancias sin Detach Instance) pero **no ejecutada ni validada visualmente**, por el bloqueo del runtime descrito en §6 #12. Toda afirmación de "componente tematizado" está pendiente de ejecución real y de auditoría sobre el lienzo.

## 10. Pasos para retomar (cuando el runtime responda)

1. Verificar `typeof figma !== 'undefined'` con una llamada trivial.
2. Crear sección `03 — Components` en `189:1724` (x ≈ 5230, y = -2108), ancho 2700.
3. Encabezado + categorías (Acciones / Selección / Entrada / Chips / Navegación / Feedback / Contenedores / Listas).
4. Por cada component set de §3 (empezar por Button): importar → crear instancia por variante → aplicar overrides del mapa §5 → colocar en rejilla con etiqueta de variante.
5. Registrar log de variables no mapeadas por set (salida del script) y volcarlas a este documento.
6. Auditoría: contar paints vinculados a remotas restantes en instancias (`boundVariables` con `VariableID:76bf…`/`43e2…` y similares) → deben ser 0; colores manuales → 0.
7. Screenshot por categoría; ajustes; `placeholder=false`.
8. Actualizar §2, §6, §7, §8, §9 de este documento con datos reales.
