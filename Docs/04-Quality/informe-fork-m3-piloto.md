# SGFIDM — Informe del piloto de fork M3 (Fase 3)

**Fecha:** 2026-11-12 · **Archivo:** SGFIDM (`aFdYIAXpAGeMysj6MFqgQI`) · **Página:** `Design System` (`189:1724`) · **Sección nueva:** `04 — Fork M3 · SGFIDM` (`274:687`)
**Alcance del piloto:** Button (5 familias × 50 = 250 variantes) + Text Field (120 variantes).

---

## 1. Resultado

| Set local | ID | Variantes | Estructura |
|---|---|---|---|
| `SGFIDM/Button` | `274:4306` | 50 | Type=round\|square × Size=xsmall…xlarge × State=enabled…disabled |
| `SGFIDM/Button - elevated` | `274:5318` | 50 | ídem |
| `SGFIDM/Button - tonal` | `274:6330` | 50 | ídem |
| `SGFIDM/Button - outline` | `274:7071` | 50 | ídem |
| `SGFIDM/Button - text` | `274:7807` | 50 | ídem |
| `SGFIDM/Text Field` | `274:12275` | 120 | Style=filled\|outlined × State=enabled\|hovered\|focused\|error\|disabled × Text configurations=input text\|label text\|placeholder text × Leading/Trailing icon |

Todo el grid está organizado en rejilla (Button: 5 columnas-estado × 10 filas Type×Size; Text Field: 10 columnas (State×Trailing) × 12 filas (Style×Text config×Leading)) bajo un panel de encabezado con atribución a **Material 3 Design Kit © Google**.

## 2. Auditoría de independencia (verificada nodo a nodo, 2026-11-12)

| Métrica | Resultado |
|---|---|
| Bindings a variables remotas (`Schemes/*`, `State Layers/*` M3) | **0 / 0** |
| Bindings a variables locales SGFIDM | **3.347** (fill, stroke, opacity, radii) |
| Texto con estilo local `SGFIDM/label/large` o `SGFIDM/body/*` | **528** (50+50+50+50+50 + 328) |
| Texto con estilo remoto M3 | **0** |
| Estilos de efecto remotos | **0** (40 × `SGFIDM/elevation/raised` aplicados en elevated) |
| Instancias remotas restantes | Iconos `Icon`/`Leading icon`/`Trailing icon`/`trailing-icon-error` y `Focus indicator` — **única dependencia externa**, iconografía provisional (ver §4) |
| Fills/strokes con color crudo manual | 125 (5 Button + 120 máscaras de notch `#FFFFFF` de Text Field) — colores neutros sin implicación de token; notch mapeable en Fase 4 si se desea |
| Nombres de variante | Todos `Prop=valor` en minúsculas (`Type=round, State=enabled…`) |

## 3. Cambios de infraestructura realizados (Fase 2 + hallazgos)

1. **Colecciones recreadas** según la documentación (`Spacing`, `Radius`, `Opacity`): habían desaparecido del archivo. `Opacity` recreado con **escala percentual 0–100** (Figma interpreta `OPACITY`-scoped FLOAT como porcentaje; 0.08 → 0.08 %, invisible — corregido de 0..1 a 0..100).
2. **Añadido `opacity-10`** a Opacity (M3 Focused usa alpha 0.10; la escala SGFIDM no tenía 10).
3. **Nueva colección `State Layers`** (30 variables COLOR con alpha baked, patrón idéntico al de M3): roles `on-primary`, `on-secondary`, `on-primary-container`, `on-surface`, `on-surface-variant`, `on-error` × pasos `4/8/10/12/16`. Necesaria porque el alfa de la capa de estado debe vivir en el color, no como opacidad de nodo (los iconos/label son hijos del State-layer).
4. **Alias introducidos con anterioridad** en `Semantic color` (`primary-container`→ink-10, `on-surface*`→ink-800/ink-500, `focus-ring`→ink-700) se conservan y se consumen tal cual.
5. **Iconos**: Roboto→Inter aplicado y `SGFIDM/label/large` ligados a labels (528 nodos).

## 4. Excepciones y decisiones documentadas

- **Iconos y Focus indicator**: instancias remotas del kit M3 (`stars_filled` por defecto, indicador de foco convertido a anillo `focus-ring` 1.5 px por override). **Dependencia externa residual** — sustitución prevista en la fase de iconografía propia (`ICONOS PROPIOS DEL SGFIDM`, Material Symbols Outlined).
- **State Layers**: valores de alfa baked (como en M3); no son alias vivos de los tokens de rol. Si se recalibran roles, hay que ajustar las capas. Mitigación: recálculo mecánico en Fase 4.
- **Tonal**: `secondary-container` de M3 → `primary-container` (tonal monocromo; SGFIDM no tiene rol secondary-container).
- **Focus**: anillo de foco ligado a `focus-ring` a **1.5 px** (antes 3 px M3) — cumple la regla "anillo tinta, nunca solo tono".
- **Label de botones**: un único estilo `SGFIDM/label/large` en todos los tamaños (identidad densa).
- **Disabled**: opacidad de nodo ligada a `opacity-40` (M3 usa 0.38; aproximación documentada).
- **`03 — Components`** (presets sobre instancias M3) intacta; convivencia temporal hasta Fase 4/6.
- **Runtime `use_figma` es transaccional**: cualquier error revierte la llamada completa (verificado en 4 intentos fallidos: 0 restos). Las importaciones masivas siguen tumbando el runtime de forma intermitente (`Unknown identifier 'figma'`); mitigado con 1 component set por llamada.
- **Licencia**: Material 3 Design Kit © Google (Figma Community). Se reutiliza anatomía/estructura (permitido por su publicación abierta) con atribución explícita en el panel del encabezado y en este documento.

## 5. Pendiente / siguiente

- Resto del inventario M3 (selección, chips, navegación, feedback, contenedores, listas, toggle, fab): mismo pipeline validado.
- Fase de **iconografía** (sustituir instancias remotas) y **producción** (borrar presets `03`, publicar librería, Code Connect).
- Validación visual en pantallas reales (PWA) antes de declarar Fase 5 completa.
- Decisión pendiente del equipo: ¿fusionar `04 — Fork M3 · SGFIDM` dentro de `03 — Components` en la fase de producción, o promoción directa a librería propia?
