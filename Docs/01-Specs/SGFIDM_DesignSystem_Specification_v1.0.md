             # SGFIDM — Especificación del Sistema de Diseño
## Auditoría e ingeniería inversa del Sistema de Diseño (nodo `195:630` · "02 — Foundations")

**Versión del documento:** 1.0 · **Fecha:** 2026-11-12 · **Estado:** Especificación formal
**Fuente:** Archivo Figma `SGFIDM` (`fileKey: aFdYIAXpAGeMysj6MFqgQI`) · Página `Design System` (`189:1724`) · Sección `02 — Foundations` (`195:630`)
**Clasificación de la información:** Verificado (extraído de Figma) · Derivado (relación comprobable) · Inferido (evidencia estructural) · No determinado (información insuficiente)

> Este documento documenta el sistema **tal como existe** en Figma. No rediseña, no normaliza y no corrige. Las inconsistencias detectadas se registran en el §07 como observaciones para auditoría futura. Ningún elemento de Figma fue modificado durante la extracción (todas las operaciones fueron de lectura).

---

## 00. Introducción

### 00.1 Propósito

Reconstruir y formalizar la arquitectura completa del Sistema de Diseño SGFIDM: sus tokens (primitivos, semánticos y de componente), sus relaciones, sus convenciones y las particularidades de su lenguaje visual, de modo que una persona que no participó en la construcción del sistema pueda:

1. Comprender su arquitectura y su relación con Material Design 3 (M3).
2. Identificar cada token, su propósito y su origen.
3. Rastrear dependencias entre niveles (primitivo → semántico → componente).
4. Entender cómo se materializa en las primitivas (`03 — Primitives`) y componentes compuestos (`04 — Components`).

### 00.2 Alcance

| Ámbito | Estado |
|---|---|
| Nodo objetivo de la auditoría: sección `02 — Foundations` (`195:630`) | **Auditado en profundidad** (fuente principal de verdad) |
| Secciones hermanas de la página `Design System`: `01 — Overview` (`195:629`), `03 — Primitives` (`195:631`), `04 — Components` (`195:632`), `05 — Patterns` (`195:633`), `06 — Guidelines` (`195:634`) | **Inspeccionadas como contexto** (necesarias para el nivel "Tokens de componente"); citadas explícitamente como fuera del nodo auditado |
| Colecciones locales de variables (`Semantic color`, `Spacing`, `Radius`) | Auditadas completamente |
| Colección de biblioteca `Primitives` (variables `ink-*`) | Inspeccionada vía binding de los swatches (origen exacto de la librería: **No determinado**, ver §07 y §09) |
| Estilos locales (12 de texto, 3 de efecto, 0 de color, 0 de cuadrícula) | Auditados completamente |
| Páginas `PWA/Boceto` (`2:2`) y `Consolidación — SGFIDM v2.3` (`190:629`) | **Fuera de alcance**; identificadas, no auditadas |
| Librerías comunitarias suscritas (`Material 3 Design Kit`, `Simple Design System`) | Identificadas; su contenido interno no se auditó (no necesario para la especificación; ningún nodo auditado las referencia) |

### 00.3 Fuente de información y metodología

La extracción se realizó mediante las herramientas del servidor Figma MCP (`get_metadata`, `get_screenshot`, `use_figma` con código de **solo lectura** vía Plugin API) y la API de variables/estilos de Figma:

1. Inventario estructural del nodo (`get_metadata` sobre `195:630`): 111 hijos directos, 229 nodos de texto.
2. Extracción completa de colecciones, modos y variables locales con `figma.variables.getLocalVariableCollectionsAsync()` / `getLocalVariablesAsync()`.
3. Resolución de variables de biblioteca ligadas a los swatches ink (`figma.variables.getVariableByIdAsync()` / `getVariableCollectionByIdAsync()`).
4. Extracción de estilos de texto, efecto, color y cuadrícula (`getLocalTextStylesAsync()`, `getLocalEffectStylesAsync()`, `getLocalPaintStylesAsync()`, `getLocalGridStylesAsync()`).
5. Inspección de *bound variables* y referencias a estilos en todas las secciones (`boundVariables`, `textStyleId`, `effectStyleId`, `fillStyleId`, `strokeStyleId`, `gridStyleId`).
6. Volcado visual y estructural de los 96 nodos `COMPONENT` y 15 `COMPONENT_SET` de `03 — Primitives` y `04 — Components` (dimensiones, radios, fills, strokes, tipografías, colores de texto).
7. Verificación cruzada: hex de swatches vs. valores de variables vs. etiquetas.
8. Captura visual de referencia del nodo (1600 px) para el análisis de lenguaje visual.

### 00.4 Limitaciones de extracción

- **No existen aliases entre variables.** Las variables semánticas contienen valores crudos (RGB), no referencias a primitivos; la derivación primitivo→semántico se establece por **igualdad exacta de valor** y se marca como *Derivada*.
- **Los swatches de la sección auditada no están ligados a las variables semánticas** (usan fills crudos); solo los swatches *ink* están ligados a la colección de biblioteca `Primitives`.
- **Los componentes del sistema no consumen variables ni estilos** (salvo una única excepción: `itemSpacing` de `Tabs active` ligado a `space-1`). Consumen valores crudos que coinciden con la paleta.
- El **origen de la colección de biblioteca `Primitives`** (qué archivo/librería la publica) no pudo determinarse con las herramientas disponibles (ver §07-F).
- Los valores de color se convierten de floats 0–1 a hex redondeando a 8 bits (`round(v × 255)`); las diferencias son ≤ 0.5/255 e invisibles.
- Las páginas `PWA/Boceto` y `Consolidación — SGFIDM v2.3` (las pantallas del producto) no fueron auditadas; su contenido no se utiliza para afirmar propiedades del sistema.
- No se inspeccionaron preferencias de prototipo ni variables de Motion (no existen en el archivo).

### 00.5 Precisión y trazabilidad

Cada dato lleva su fuente: ID de nodo (`195:xxxx`), ID de variable (`VariableID:195:xxxx`), ID de estilo (`S:…`), o la marca *Inferido*. Los valores hex de swatches impresos en el propio nodo fueron verificados contra los valores de variables. Donde el nodo imprime un hex y la variable resuelve otro distinto, se reporta **ambos** y se marca como inconsistencia (§07).

---

## 01. Arquitectura del Sistema de Diseño

### 01.1 Descripción general

SGFIDM es el sistema de diseño de un **ERP transaccional de alta densidad** (inventario, POS, cajas, reportes) para cuatro perfiles: Administrador, Cajero, Almacenista y Supervisor. Su arquitectura de abstracción sigue tres niveles:

```mermaid
flowchart TD
    A["NIVEL 1 · Tokens primitivos<br/>(valores fundamentales: ink-*, espacio-*, radius-*, escala Inter)"]
    B["NIVEL 2 · Tokens semánticos<br/>(colección local «Semantic color»: background, surface, primary, error…)"]
    C["NIVEL 3 · Tokens de componente<br/>(NO formalizados como variables; los componentes consumen valores crudos)"]
    D["Interfaz<br/>(PWA / POS / ERP)"]
    A --> B --> C --> D
```

Particularidades estructurales verificadas:

1. **Los primitivos cromáticos viven fuera del archivo auditado**, como variables de biblioteca (colección `Primitives`, modo `Mode 1`, variables `ink-10…ink-900`). En el archivo local solo existen variables **semánticas**, **de espaciado** y **de radio**.
2. **No hay aliases**: la capa semántica declara valores finales (RGB). La relación con los primitivos es por valor, no por referencia.
3. **La capa de componente es virtual**: los componentes están dibujados con valores crudos (no ligados), por lo que el "token de componente" existe como *decisión visual documentada*, no como variable.
4. **Un único modo** (`Valores`) por colección; no existe modo oscuro ni tema alternativo (declarado como evolución futura en `06 — Guidelines`).

### 01.2 Relación con Material Design 3

M3 es la **referencia arquitectónica**, no una plantilla. Inventario de lo heredado vs. lo propio (fuentes: sección `06 — Guidelines` §"Decisiones de adaptación — y por qué", contrastado con la estructura real del archivo):

**Heredado de M3 (verificado en estructura):**
- Roles por función en color: `primary` / `on-primary` / `secondary` / `on-secondary` / `outline` / `outline-variant` / `surface*` / `on-*-container` / `focus-ring` (nomenclatura M3 canónica).
- Pares `X` / `on-X` / `X-container` / `on-X-container` para feedback (`error`, `success`, `warning`, `info`) — patrón "color role" de M3.
- Estados de interacción como grid de variantes (`Default / Disabled / Loading`; `Default / Selected`; `Default / Focus / Error …`) — patrón componente-como-variante.
- Objetivo táctil mínimo **40 × 40 px** (declarado en Foundations §"Objetivo táctil mínimo": "40 × 40 px en toda superficie interactiva (MD3/HIG)").
- Foco visible independiente del color (anillo oscuro 1.5 px — ver desviación propia abajo).
- Componentes universales M3 presentes: Button, Icon Button, Checkbox, Radio, Switch, Chip, Tabs, Divider, Tooltip, Progress, Badge, Text Field, Select Field, Top app bar, Side navigation.
- Naming canónico de componentes (`SGFIDM/Nombre`, variantes `Prop=valor` separadas por comas).

**Adaptado / desviado de M3:**
- **Monocromatismo radical**: `primary` es un gris (`#2A2A2A`), no un hue expresivo. No existe secondary-colorful ni tertiary colorido.
- **Error desaturado** (`#A9442E` terracota) en lugar del rojo M3 (`#B3261E` en M3 baseline). Container error `#F3E2DB` en lugar de `#F9DEDC`.
- **Éxito/advertencia/info propios** (`success #3E6B4F`, `warning #8A6414`, `info #33566E`) en vez de los roles M3 estándar.
- **Target táctil 40 px** (M3 usa 48; el sistema declara 40 "MD3/HIG" y reserva 48 para POS).
- **Tipografía Inter** con densidad negativa (máx. 28 px; sin Display/Headline M3).
- **Elevación casi eliminada** (3 niveles; solo con propósito funcional; "sin sombras decorativas").

**Decisiones propias (sin equivalente M3):**
- Escala **ink** de 12 grises como única base cromática, expuesta como swatches pero **no** como variables semánticas (los semánticos fijan valores finales).
- **Índice de densidad por contexto** (formularios / tablas / POS / modales) documentado en Foundations.
- **Feedback siempre con texto o icono** ("UN COLOR, UN SIGNIFICADO · SIEMPRE CON TEXTO O ICONO") — regla dura, no convención.
- **Cards de feedback con acento lateral de 4 px** en lugar de containers M3 (ver §04.7 Notification).
- **Escala tipográfica propia** `SGFIDM/*` con `SGFIDM/data/medium` para datos tabulares (códigos EMP/VTA/CAJ y montos) y `SGFIDM/table/header` 8.5 px CAPS.
- **Sin Display**: "la pantalla no es un anuncio; el tamaño máximo es 28 px".
- **Máximo corner radius 16 px** en elementos de sistema (los `radius-full` solo para pills/icon buttons).
- **Iconos propios SGFIDM** derivados de la familia (escáner, caja, ticket 80 mm, PIN) sobre grid 24 px.

**No determinable:** si el nombre `surface-container` (un único nivel, no la rampa `container-low/…/highest` de M3) fue decisión deliberada o simplificación; la biblioteca de publicación de `Primitives`.

### 01.3 Estructura de abstracción y flujo de decisión

| Nivel | Artefacto Figma | Cardinalidad | Ejemplo |
|---|---|---|---|
| 1 · Primitivo | Swatches en Foundations → variables de biblioteca `Primitives` (`ink-*`); variables locales `Spacing`, `Radius`; estilos `SGFIDM/*` (texto/efecto) | 12 ink + 8 spacing + 6 radius + 12 text styles + 3 effect styles | `ink-700` → `#2A2A2A` |
| 2 · Semántico | Colección local `Semantic color` (33 variables, modo `Valores`) | 33 | `primary` → `#2A2A2A` |
| 3 · Componente | `COMPONENT`/`COMPONENT_SET` en `03 — Primitives` y `04 — Components` con fills crudos | 96 variantes (15 sets) | Button primary md: fill `#2A2A2A` |
| Interfaz | Pantallas PWA/POS (fuera de alcance) | — | — |

### 01.4 Convenciones de nomenclatura (verificadas)

- **Componentes:** `SGFIDM/Nombre` en PascalCase con barra (`SGFIDM/Button`, `SGFIDM/Text Field`, `SGFIDM/Ticket 80 mm`). Fuente: sección `03 — Primitives`, frame `SGFIDM/Button`, y Guidelines §"Consistencia de nomenclatura": "Componentes SGFIDM/Nombre en PascalCase; variantes 'Prop=valor' separadas por comas; estados en minúscula".
- **Variantes:** `Prop=valor` separadas por comas, en minúscula (`Type=primary, Size=md, State=default`; `Variant=filter, State=selected`). Los Component Sets agrupan variantes (11 sets en Primitives, 4 en Components).
- **Estados:** `default · disabled · loading` (Button), `default · selected · disabled` (Checkbox/Radio/Switch), `default · error · disabled · filled · focus` (Text Field), `active · inactive` (Tabs/Sidebar), `exito` (Badge/Notification, sin tilde — ver §07-E).
- **TOKENS semánticos:** kebab-case con roles M3 (`surface-container`, `on-error-container`, `text-muted`).
- **Estilos de texto/efecto:** `SGFIDM/categoría/tamaño` (`SGFIDM/label/large`, `SGFIDM/elevation/dialog`).
- **Ejes de la escala ink:** `ink-10 … ink-900` (pasos irregulares: 10·25·50·100·200·300·400·500·600·700·800·900).
- **Etiquetas CAPS con tracking** para eyebrows y encabezados de tabla (Foundations: "Las etiquetas de sección son CAPS con tracking (SGFIDM/label/small)").

### 01.5 Organización de colecciones y modos

| Colección | ID | Modo(s) (ID) | N.º variables | Tipo(s) | Alcance (scopes) | Visibilidad |
|---|---|---|---|---|---|---|
| `Semantic color` (local) | `VariableCollectionId:195:635` | `Valores` (`195:0`, default) | 33 | COLOR | `FRAME_FILL`/`SHAPE_FILL` (33), `TEXT_FILL` (17), `STROKE_COLOR` (7) — ver tabla por variable §03 | `hiddenFromPublishing: false` |
| `Spacing` (local) | `VariableCollectionId:195:669` | `Valores` (`195:1`, default) | 8 | FLOAT | `WIDTH_HEIGHT`, `GAP` | pública |
| `Radius` (local) | `VariableCollectionId:195:678` | `Valores` (`195:2`, default) | 6 | FLOAT | `CORNER_RADIUS` | pública |
| `Primitives` (biblioteca, no local) | `VariableCollectionId:200:730` | `Mode 1` (`200:0`) | ≥ 12 (`ink-10…900`; el conjunto completo no es enumerable con las herramientas disponibles — `variableIds` devuelve vacío para colecciones de biblioteca) | COLOR | `ALL_SCOPES` | pública |

**Observaciones estructurales:**
- Las tres colecciones locales usan un **modo único denominado `Valores`**: el sistema no parametriza por tema.
- Ninguna variable local ni de biblioteca tiene `description` ni `codeSyntax` (anotación técnica ausente).
- Ningún estilo de color ni de cuadrícula existe (la sección Foundations documenta color/espaciado como swatches + variables, no como Paint Styles).

---

## 02. Tokens primitivos

> Clasificación: los primitivos son **valores fundamentales**, sin propósito semántico. En este sistema conviven (a) variables de biblioteca `ink-*`, (b) variables locales `space-*` y `radius-*`, (c) estilos tipográficos y de efecto. La escala tipográfica se documenta en 02.4 como primitivos compuestos (familia/peso/tamaño/interlínea/tracking).

### 02.1 Color · Escala base ink (grises) — biblioteca `Primitives`

Fuente: swatches en Foundations (`195:1855…195:1913`), ligados a variables de biblioteca. Valor verificado vía `getVariableByIdAsync` (floats → hex, redondeo 8-bit).

| Token | Variable ID | Valor | Rol impreso en Foundations | Alimenta a (Derivado) |
|---|---|---|---|---|
| `ink-10` | `VariableID:200:731` | `#F5F5F5` | FONDO | `surface-variant` |
| `ink-25` | `VariableID:200:734` | `#EDEDED` | FONDO | `background` |
| `ink-50` | `VariableID:200:735` | `#DBDBDB` | BORDE | `outline-variant` |
| `ink-100` | `VariableID:200:736` | `#C6C6C6` | BORDE | `secondary` · `outline` |
| `ink-200` | `VariableID:200:737` | `#A3A3A3` | TEXTO 2º | `text-disabled` |
| `ink-300` | `VariableID:200:738` | `#8B8B8B` | TEXTO 2º | `text-muted` |
| `ink-400` | `VariableID:200:739` | `#6E6E6E` | TEXTO 2º | (sin consumidor semántico local) |
| `ink-500` | `VariableID:200:740` | `#575757` | TEXTO 2º | `text-secondary` |
| `ink-600` | `VariableID:200:741` | `#3D3D3D` | ACCIÓN | (sin consumidor semántico local) |
| `ink-700` | `VariableID:200:742` | `#2A2A2A` | ACCIÓN | `primary` · `focus-ring` |
| `ink-800` | `VariableID:200:743` | `#1C1C1C` | TEXTO 1º | `inverse-surface` · `text-primary` · `on-secondary` |
| `ink-900` | `VariableID:200:744` | `#121212` | TEXTO 1º | (sin consumidor semántico local) |

Notas:
- Los IDs `200:732` y `200:733` no existen (la numeración de la biblioteca salta de `200:731` a `200:734`); el paso 10→25 ya no es lineal.
- El "rol impreso" (FONDO/BORDE/TEXTO 2º/ACCIÓN/TEXTO 1º) es la anotación original del nodo; no es un token semántico, es documentación impresa.
- `ink-600` e `ink-700` se anotan como "ACCIÓN", `ink-400`…`ink-500` como "TEXTO 2º", etc. La asignación real de uso la fija la capa semántica, no esta anotación.

### 02.2 Espaciado · Escala 4 pt — colección local `Spacing` (modo `Valores`, `195:1`)

| Token | Variable ID | Valor (px) | Alcance | Uso impreso en Foundations |
|---|---|---|---|---|
| `space-1` | `VariableID:195:670` | 4 | `WIDTH_HEIGHT`, `GAP` | Micro-separaciones (p. ej. gap icono↔texto ligado en `Tabs active`) |
| `space-2` | `VariableID:195:671` | 8 | idem | Icono 20 px + texto a 8 px; padding vertical de filas densas |
| `space-3` | `VariableID:195:672` | 12 | idem | Celdas de tabla (horizontal) |
| `space-4` | `VariableID:195:673` | 16 | idem | Separación en formularios; etiqueta arriba 16 px |
| `space-6` | `VariableID:195:674` | 24 | idem | — |
| `space-8` | `VariableID:195:675` | 32 | idem | — |
| `space-12` | `VariableID:195:676` | 48 | idem | Altura mínima de acción en POS |
| `space-16` | `VariableID:195:677` | 64 | idem | Teclado numérico POS (64 px) |

**Observaciones de la escala:** los pasos `5 (20)`, `7 (28)`, `9 (36)`, `10 (40)`, `11 (44)`, `13 (52)`, `14 (56)`, `15 (60)` **no existen** como variables. Los valores 40/44/48 px aparecen en el sistema como **dimensiones de componente** (objetivo táctil 40; campo 44; POS 48), no como tokens de espaciado. La escala es un subconjunto de 4 pt (4·8·12·16·24·32·48·64), no una progresión puramente aritmética.

### 02.3 Radios — colección local `Radius` (modo `Valores`, `195:2`)

| Token | Variable ID | Valor (px) | Alcance |
|---|---|---|---|
| `radius-sm` | `VariableID:195:679` | 4 | `CORNER_RADIUS` |
| `radius-md` | `VariableID:195:680` | 6 | idem |
| `radius-lg` | `VariableID:195:681` | 10 | idem |
| `radius-xl` | `VariableID:195:682` | 12 | idem |
| `radius-2xl` | `VariableID:195:683` | 16 | idem |
| `radius-full` | `VariableID:195:684` | 999 | idem |

Regla documentada en Foundations (`195:2173`): *"Borde estándar: 1 px outline #C6C6C6 · Separador: 1 px outline-variant #DBDBDB · Sin degradados · Sin bordes dobles."* Y en Guidelines: *"Corner radius > 16 en elementos de sistema (solo modales, máx. 16)"*.

### 02.4 Escala tipográfica — estilos locales `SGFIDM/*` (12 estilos, familia Inter)

Inter es una **variable font**; el archivo usa `variationSettings` (`wght`, `slnt`). Familia única: **Inter** (400/500/600). No se mezclan familias (regla impresa en Foundations §REGLAS TIPOGRÁFICAS). "Sin Display… el tamaño máximo es 28 px".

| Estilo | ID de estilo | Peso (wght) | Tamaño/Interlínea (px) | Tracking (px) | Caso | Uso impreso / inferido |
|---|---|---|---|---|---|---|
| `SGFIDM/headline/large` | `S:e0957a5d…` | Semi Bold (600) | 28 / 36 | −0.25 | Original | Título de pantalla |
| `SGFIDM/headline/small` | `S:d6c042c1…` | Semi Bold (600) | 19 / 26 | −0.1 | Original | Sección principal |
| `SGFIDM/title/medium` | `S:ce7c6624…` | Semi Bold (600) | 15 / 22 | 0 | Original | Título de tarjeta o panel |
| `SGFIDM/title/small` | `S:ddee3c13…` | Semi Bold (600) | 13 / 19 | +0.05 | Original | Título de tabla / CTA |
| `SGFIDM/body/large` | `S:d7946492…` | Regular (400) | 13.5 / 21 | 0 | Original | Texto base de formularios |
| `SGFIDM/body/medium` | `S:a1bd85b2…` | Regular (400) | 12.5 / 19 | +0.05 | Original | Texto secundario y cuerpo de tabla |
| `SGFIDM/body/small` | `S:63e57211…` | Regular (400) | 11 / 17 | +0.1 | Original | Notas y ayudas contextuales |
| `SGFIDM/data/medium` | `S:335d49f7…` | Medium (500) | 11 / 16 | +0.1 | Original | Datos, códigos y montos (números tabulares "naturales", ver Guidelines) |
| `SGFIDM/label/large` | `S:9f8abcc5…` | Medium (500) | 12.5 / 18 | +0.15 | Original | Etiqueta de botón |
| `SGFIDM/label/medium` | `S:ecf8db86…` | Medium (500) | 10 / 15 | +0.4 | Original | Etiquetas de sección / chips |
| `SGFIDM/label/small` | `S:8998897d…` | Semi Bold (600) | 9 / 13 | +0.8 | Original | Eyebrows y micro-etiquetas (CAPS en uso) |
| `SGFIDM/table/header` | `S:e03085ac…` | Medium (500) | 8.5 / 13 | +0.8 | Original (CAPS en uso) | Encabezado de columna |

**Reglas tipográficas impresas en el nodo (fuente: textos `195:2113…195:2118`, transcripción verificada):**
- — Familia única: Inter (400/500/600). No se mezclan familias.
- — Sin Display: la pantalla no es un anuncio; el tamaño máximo es 28 px.
- — Los datos clave (códigos EMP/VTA/CAJ y montos) usan `SGFIDM/data/medium`.
- — Encabezados de tabla en CAPS con tracking +0.8 (`SGFIDM/table/header`).
- — El texto nunca depende solo del color: el contraste mínimo es 4.5:1 (texto normal) y 3:1 (texto grande/negrita).
- — Las etiquetas de sección son CAPS con tracking (`SGFIDM/label/small`) — nunca versalitas de otra fuente.

**Implementación del canon (2026-11-30):** `sgfidm-table`
(`shared/components/molecules/table/`) materializa `SGFIDM/Table` con columnas
tipadas, orden accesible (`aria-sort`), estado vacío, plantillas de celda y
scroll horizontal interno. Dos densidades: `compact` (44 px) y `comfortable`
(64 px con título 13 px y secundario 10.5 px). El patrón P3 compone este
componente; P2 se eliminó por falta de consumidores.

**Anomalías respecto a la escala documentada (ver §07):** los botones usan tamaños 11.5 / 12.5 / 13 px Medium que **no corresponden a ningún estilo** (`label/large` es 12.5 pero con tracking +0.15 y los sm=11.5 no existe); los estilos `SGFIDM/*` **no están aplicados** a ningún nodo del archivo (`textStyleId` vacío en todas las secciones inspeccionadas); los componentes usan formato crudo.

### 02.5 Elevación — estilos locales `SGFIDM/elevation/*` (3 estilos)

| Estilo | ID | Efecto (valores verificados) | Uso impreso |
|---|---|---|---|
| `SGFIDM/elevation/none` | `S:02720293…` | `[]` (sin efectos) | Plano · fondo y tarjetas |
| `SGFIDM/elevation/raised` | `S:b9a9eb1a…` | `DROP_SHADOW` y=1 · blur=3 · spread=0 · `rgba(26,26,26,0.08)` · `showShadowBehindNode: true` | hairline · hover / sticky |
| `SGFIDM/elevation/dialog` | `S:ac8978c2…` | `DROP_SHADOW` ambiental y=10 · blur=28 · spread=**−6** · `rgba(26,26,26,0.22)` + `DROP_SHADOW` y=2 · blur=6 · spread=0 · `rgba(26,26,26,0.10)` · mismo flag | Ambiental · diálogos y paneles |

Notas: los valores `rgba(26,26,26, α)` (`#1A1A1A`) **no pertenecen a la escala ink** (§07-D). Foundations: "ELEVACIÓN — SOLO CON PROPÓSITO FUNCIONAL". Guidelines: "✕ Sombras para separar contenido lateral: usar outline y espacio, no elevación."

### 02.6 Bordes y opacidades

| Propiedad | Valor verificado | Fuente |
|---|---|---|
| Borde estándar | 1 px `outline` `#C6C6C6` | Texto `195:2173`; componentes (Button secondary stroke, cards, fields) verificados |
| Separador | 1 px `outline-variant` `#DBDBDB` | Texto `195:2173`; `SGFIDM/Divider` = `#DBDBDB` (relleno 240×1) |
| Foco | **1.5 px** `focus-ring` `#2A2A2A` (anillo, no fondo) | Foundations iconografía/foco; Text Field `State=focus` stroke `#2A2A2A` peso 1.5; Guidelines ("anillo 1.5 px dark, nunca solo un cambio de tono") |
| Error (borde y ayuda) | 1.5 px `#A9442E` | Text Field `State=error` |
| Overlay de bloqueo (P4) | `ink-900 @ 40 %` | Patterns §P4: "Fondo atenuado (ink-900 40%)" — *Inferido como práctica de patrón; no existe variable de opacidad* |
| Sin degradados | regla impresa | `195:2173` |
| Sin bordes dobles | regla impresa | `195:2173` |
| Sin estados solo por color | regla impresa | `195:2196`, Guidelines §"Estados distinguidos por más que color" |

**No existen** tokens de opacidad, de blur, de elevación adicional ni de borde de mayor grosor en las colecciones locales.

### 02.7 Movimiento, duración y curvas

**No existen tokens de movimiento** (ninguna variable, estilo ni especificación de duración/easing en el archivo). Únicas referencias temporales impresas (fuera del nodo, en `06 — Guidelines`): "Guardar/enviar → toast (2–3 s)", "primera vez → celebración 5 s", "hover/pressed no se diseñan estáticamente: se especifican como reglas (superficie-container y shift de 1 px respectivamente) y se verifican en prototipo", "FOCUS siempre es anillo visible". → **Sin tokens formales de motion (No determinado / ausente).**

### 02.8 Iconografía (operativa, no variable)

Fuente: Foundations §ICONOGRAFÍA (`195:2184…195:2198`).

| Eje | Valor verificado |
|---|---|
| Familia | **Material Symbols Outlined** · estilo **outlined** · NO mezclar con filled/rounded |
| Grosor | 1.5 px sobre lienzo 24 px — "coherente con bordes de 1 px del sistema" |
| Tamaños | 16 px (inline/tabla) · 20 px (botones y nav) · 24 px (acciones destacadas) |
| Color y estado | Heredan `currentColor`: `text-primary` / `text-secondary` / `text-disabled`; sobre `primary` usan `on-primary` |
| Acción con texto | Icono 20 px + texto a 8 px; "el icono nunca es la única pista de la acción" |
| Estados | "No se usan iconos para estados por sí solos: siempre con etiqueta, badge o patrón repetible" |
| Iconos propios SGFIDM | Escáner por cámara, caja, ticket 80 mm, PIN: derivados de la familia, mismo grid 24 px |

### 02.9 Densidad por contexto (reglas impresas, Foundations §DENSIDAD POR CONTEXTO)

| Contexto | Regla impresa |
|---|---|
| Formularios de registro | Campos con altura 44 px · separación 16 px · etiqueta arriba (no flotante) |
| Tablas administrativas | Fila 44 px · celdas 12 px horizontal · encabezado CAPS 8.5 px |
| POS / terminal | Acciones grandes (mínimo 48 px) · teclado numérico 64 px |
| Modales y confirmaciones | Confirmación destructiva siempre con texto + icono + acción secundaria clara |
| Objetivo táctil mínimo | 40 × 40 px en toda superficie interactiva (MD3/HIG) |

### 02.10 Inventario-resumen de primitivos

| Categoría | Tokens | Origen |
|---|---|---|
| Color (ink) | 12 | Biblioteca `Primitives` (`ink-10…ink-900`) — verificado vía binding |
| Color (espaciado) | 8 | Colección local `Spacing` |
| Radios | 6 | Colección local `Radius` |
| Tipografía (estilos compuestos) | 12 | Estilos locales `SGFIDM/*` |
| Elevación (estilos) | 3 | Estilos locales `SGFIDM/elevation/*` |
| Bordes / foco | 1 px outline · 1 px separador · 1.5 px foco | Reglas impresas + verificado en componentes |
| Movimiento | 0 | Ausente |
| Opacidad | 0 | Ausente (overlay 40 % documentado solo en patrón P4) |
| **Total de primitivos formales** | **41** (26 variables/swatches + 12 estilos texto + 3 estilos efecto) | — |

---

## 03. Tokens semánticos

Colección local **`Semantic color`** (`VariableCollectionId:195:635`) · Modo único **`Valores`** (`195:0`, default) · 33 variables · `hiddenFromPublishing: false` · sin `description` ni `codeSyntax`.

### 03.1 Tabla maestra (valores verificados vía API; hex redondeado a 8 bits)

| Token (nombre original) | Variable ID | Valor | Scopes | Derivación (tipo) | Contexto impreso en Foundations |
|---|---|---|---|---|---|
| `background` | `195:636` | `#EDEDED` | FRAME_FILL · SHAPE_FILL | `= ink-25` (Derivado) | Fondo de la app |
| `surface` | `195:637` | `#FFFFFF` | FRAME_FILL · SHAPE_FILL | fuera de ink (no ink blanco puro) (Verificado) | Tarjetas y paneles |
| `surface-variant` | `195:638` | `#F5F5F5` | FRAME_FILL · SHAPE_FILL | `= ink-10` (Derivado) | Chips y barras |
| `surface-container` | `195:639` | `#FAFAFA` | FRAME_FILL · SHAPE_FILL | fuera de ink (`#FAFAFA` no existe en la escala) (Verificado) | Anidados |
| `inverse-surface` | `195:640` | `#1C1C1C` | FRAME_FILL · SHAPE_FILL | `= ink-800` (Derivado) | Bloques invertidos |
| `primary` | `195:641` | `#2A2A2A` | FRAME_FILL · SHAPE_FILL | `= ink-700` (Derivado) | Acción principal |
| `on-primary` | `195:642` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | Texto sobre primary |
| `secondary` | `195:643` | `#C6C6C6` | FRAME_FILL · STROKE_COLOR | `= ink-100` (Derivado) | Secundaria (borde) |
| `on-secondary` | `195:644` | `#1C1C1C` | TEXT_FILL | `= ink-800` (Derivado) | Texto sobre secondary |
| `outline` | `195:645` | `#C6C6C6` | STROKE_COLOR | `= ink-100` (Derivado) | Bordes/campos |
| `outline-variant` | `195:646` | `#DBDBDB` | STROKE_COLOR | `= ink-50` (Derivado) | Separadores |
| `text-primary` | `195:647` | `#1C1C1C` | TEXT_FILL | `= ink-800` (Derivado) | Título y dato |
| `text-secondary` | `195:648` | `#575757` | TEXT_FILL | `= ink-500` (Derivado) | Secundario |
| `text-muted` | `195:649` | `#8B8B8B` | TEXT_FILL | `= ink-300` (Derivado) | Meta y ayudas |
| `text-disabled` | `195:650` | `#A3A3A3` | TEXT_FILL | `= ink-200` (Derivado) | Deshabilitado |
| `on-inverse` | `195:651` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | Sobre inverse |
| `error` | `195:652` | `#A9442E` | FRAME_FILL · SHAPE_FILL · TEXT_FILL | fuera de ink (hue terracota propio) (Verificado) | Error / destructivo |
| `on-error` | `195:653` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | (sin swatch impreso; variable existe) |
| `error-container` | `195:654` | `#F3E2DB` | FRAME_FILL · SHAPE_FILL | fuera de ink (Derivado de la hue error, atenuada) (Inferido) | Fondo de error |
| `on-error-container` | `195:655` | `#6E2A1C` | TEXT_FILL | fuera de ink (Derivado de la hue error, oscurecida) (Inferido) | Texto sobre error |
| `success` | `195:656` | `#3E6B4F` | FRAME_FILL · SHAPE_FILL · TEXT_FILL | fuera de ink (hue verde propio) (Verificado) | Éxito |
| `on-success` | `195:657` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | (sin swatch impreso) |
| `success-container` | `195:658` | `#E1EDE5` | FRAME_FILL · SHAPE_FILL | fuera de ink (Derivado de la hue success, atenuada) (Inferido) | Fondo de éxito |
| `on-success-container` | `195:659` | `#24402F` | TEXT_FILL | fuera de ink (Derivado de la hue success, oscurecida) (Inferido) | Texto sobre éxito |
| `warning` | `195:660` | `#8A6414` | FRAME_FILL · SHAPE_FILL · TEXT_FILL | fuera de ink (hue ámbar propio) (Verificado) | Advertencia |
| `on-warning` | `195:661` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | (sin swatch impreso) |
| `warning-container` | `195:662` | `#F4ECD8` | FRAME_FILL · SHAPE_FILL | fuera de ink (Derivado de la hue warning, atenuada) (Inferido) | Fondo de aviso |
| `on-warning-container` | `195:663` | `#54400D` | TEXT_FILL | fuera de ink (Derivado de la hue warning, oscurecida) (Inferido) | Texto sobre aviso |
| `info` | `195:664` | `#33566E` | FRAME_FILL · SHAPE_FILL · TEXT_FILL | fuera de ink (hue azul propio) (Verificado) | Información |
| `on-info` | `195:665` | `#FFFFFF` | TEXT_FILL | valor crudo (Verificado) | (sin swatch impreso) |
| `info-container` | `195:666` | `#E3EAF0` | FRAME_FILL · SHAPE_FILL | fuera de ink (Derivado de la hue info, atenuada) (Inferido) | Fondo de info |
| `on-info-container` | `195:667` | `#1F3748` | TEXT_FILL | fuera de ink (Derivado de la hue info, oscurecida) (Inferido) | Texto sobre info |
| `focus-ring` | `195:668` | `#2A2A2A` | STROKE_COLOR | `= ink-700` · `= primary` (Derivado) | Foco |

**Notas de fidelidad:**
- Los swatches de Foundations imprimen hex idénticos a estas variables (verificado uno a uno, 33/33), pero sus fills **no están ligados** a las variables (`boundVariables` vacío) — ver §07-C.
- `on-error`, `on-success`, `on-warning`, `on-info` **no tienen swatch impreso** en Foundations (existen solo como variables). Cobertura del swatch: 29/33.
- Scopes por variable (verificado): FRAME_FILL+SHAPE_FILL → 12; TEXT_FILL → 14; FRAME_FILL+SHAPE_FILL+TEXT_FILL → 5 (error, success, warning, info) ; FRAME_FILL+STROKE_COLOR → 1 (secondary); STROKE_COLOR → 3 (outline, outline-variant, focus-ring); FRAME_FILL+SHAPE_FILL → (background…inverse-surface, primary, secondary(excl.), outline(excl.)…) — el reparto exacto por variable está en la tabla.

### 03.2 Semántica de roles

**Fondo y superficies**
- `background #EDEDED` — lienzo de la app; nunca blanco puro (verificado).
- `surface #FFFFFF` — tarjetas y paneles (contenedores de primer nivel).
- `surface-container #FAFAFA` — "Anidados": contenedores dentro de tarjetas (un paso más claro que background, más oscuro que surface). Es el único neutro del sistema que **no** pertenece a la escala ink.
- `surface-variant #F5F5F5` — chips y barras.
- `inverse-surface #1C1C1C` + `on-inverse #FFFFFF` — bloques invertidos (tooltips; `SGFIDM/Tooltip` = `#1C1C1C` con texto `#EBEBEB` — nótese que el tooltip usa `#EBEBEB`, no `on-inverse` #FFFFFF; §07-D).

**Acción**
- `primary #2A2A2A` + `on-primary #FFFFFF` — acción principal única por vista (regla Guidelines §"Una acción primaria por vista").
- `secondary #C6C6C6` + `on-secondary #1C1C1C` — secundaria "(borde)": acciones alternas; se materializa como contorno sobre `surface` (nunca como relleno de énfasis — verificado en Button secondary).
- `focus-ring #2A2A2A` (1.5 px, solo STROKE_COLOR) — anillo de foco; idéntico en valor a `primary` (misma decisión cromática: el foco es "tinta", no un hue).

**Contornos**
- `outline #C6C6C6` — "Bordes/campos": borde estándar 1 px (campos, cards, secondary).
- `outline-variant #DBDBDB` — "Separadores": divisores y fronteras de menor peso.

**Texto (jerarquía de 4 niveles + inverso)**
- `text-primary #1C1C1C` (= ink-800) — títulos y datos.
- `text-secondary #575757` (= ink-500) — texto secundario/metadata enfatizada. Contraste sobre `#EDEDED` ≈ 6.3:1 (derivado).
- `text-muted #8B8B8B` (= ink-300) — meta y ayudas. Contraste sobre `#EDEDED` ≈ 3.1:1 (derivado) — **por debajo de 4.5:1** (§07-H).
- `text-disabled #A3A3A3` (= ink-200) — deshabilitado.
- `on-inverse #FFFFFF` — sobre bloques invertidos.

**Feedback — un color, un significado** (regla impresa; 4 familias completas × 3 roles + acentos)
- Error: `error #A9442E` / `error-container #F3E2DB` / `on-error-container #6E2A1C` (+ `on-error #FFFFFF` sin swatch).
- Éxito: `success #3E6B4F` / `success-container #E1EDE5` / `on-success-container #24402F` (+ `on-success #FFFFFF`).
- Advertencia: `warning #8A6414` / `warning-container #F4ECD8` / `on-warning-container #54400D` (+ `on-warning #FFFFFF`).
- Información: `info #33566E` / `info-container #E3EAF0` / `on-info-container #1F3748` (+ `on-info #FFFFFF`).

Regla de uso impresa: *"FEEDBACK — UN COLOR, UN SIGNIFICADO · SIEMPRE CON TEXTO O ICONO"* (`195:2002`) y Guidelines: *"Éxito/error llevan icono Y texto; el foco siempre es anillo 1.5 px dark"*.

Uso de containers verificado en componentes: el **Dialog destructive** usa `error-container #F3E2DB` (círculo-icono) con glifo `#A9442E`; las **Notification** usan acentos laterales 4 px en `#A9442E / #8A6414 / #33566E / #3E6B4F` sobre fondo `surface` (no usan los containers como relleno de tarjeta); el **Text Field error** usa borde/ayuda `#A9442E` pero **no** `error-container`.

### 03.3 Variaciones por modo o contexto

**Ninguna.** Un único modo (`Valores`) en las tres colecciones. No hay modo oscuro, alto contraste ni densidad parametrizada. Guidelines declara como evolución futura: "Modo oscuro monocromático (invertir ink scale con conservación de contraste) · densidad 'compacta' · tema de alto contraste opcional". → **Modo: no determinado / ausente (Verificado).**

### 03.4 Un primitivo → varios semánticos (relaciones compartidas)

| Primitivo | Alimenta a | Observación |
|---|---|---|
| `ink-100` `#C6C6C6` | `secondary` · `outline` | "Secundaria (borde)" y "Bordes/campos" son el **mismo valor** con dos propósitos estructurales distintos (relleno/contorno de acción vs. contorno de campo) |
| `ink-700` `#2A2A2A` | `primary` · `focus-ring` | Acción principal y anillo de foco comparten valor deliberadamente (foco = tinta) |
| `ink-800` `#1C1C1C` | `inverse-surface` · `text-primary` · `on-secondary` | Superficie invertida, texto principal y texto sobre secondary comparten tinta |
| `ink-50` `#DBDBDB` | `outline-variant` | Separadores |
| `ink-25` `#EDEDED` | `background` | Fondo |
| `ink-10` `#F5F5F5` | `surface-variant` | Chips y barras |
| `#FFFFFF` | `surface` · `on-primary` · `on-inverse` · `on-error` · `on-success` · `on-warning` · `on-info` | El blanco puro hace simultáneamente de superficie y de contenido-sobre-oscuro |
| `#2A2A2A` ↔ `#1C1C1C` | primary vs text-primary/inverse-surface | Dos tintas casi-negras distintas (`42` vs `28`) conviven sin regla impresa que aclare cuándo usar cuál más allá de "ACCIÓN" vs "TEXTO 1º" |

### 03.5 Un semántico → varios primitivos (no aplica)

Cada semántico resuelve a **un único valor final** (Verificado). No hay semánticos multi-modo ni con fallback.

### 03.6 Inventario semántico por categoría

| Categoría | Tokens | N.º |
|---|---|---|
| Superficies y fondos | `background`, `surface`, `surface-variant`, `surface-container`, `inverse-surface` | 5 |
| Acción | `primary`, `on-primary`, `secondary`, `on-secondary` | 4 |
| Contornos y foco | `outline`, `outline-variant`, `focus-ring` | 3 |
| Texto | `text-primary`, `text-secondary`, `text-muted`, `text-disabled`, `on-inverse` | 5 |
| Feedback · error | `error`, `on-error`, `error-container`, `on-error-container` | 4 |
| Feedback · éxito | `success`, `on-success`, `success-container`, `on-success-container` | 4 |
| Feedback · aviso | `warning`, `on-warning`, `warning-container`, `on-warning-container` | 4 |
| Feedback · info | `info`, `on-info`, `info-container`, `on-info-container` | 4 |
| **Total** | | **33** |


---

## 04. Tokens de componentes

> **Hecho estructural verificado:** el sistema **no define tokens de componente** como variables ni estilos. Los componentes consumen **valores crudos** que *coinciden por valor* con tokens semánticos/primitivos (verificado nodo a nodo: 0 bindings de variables de color/texto/efecto en `03` y `04`, salvo `itemSpacing: space-1` en `Tabs active`). Por tanto, este bloque documenta el **uso efectivo de tokens en componentes** sin inventar alias inexistentes. Cada equivalencia valor→token se marca **Derivada**; las desviaciones, **Verificado**.
>
> Notación: ⛓ = relación de valor verificada (crudo = token) · ∅ = valor sin equivalente en token · ✎ = inferido.

### 04.1 `03 — Primitives` (sección fuera del nodo auditado; inspeccionada como contexto)

Inventario: 17 frames contenedores · **11 `COMPONENT_SET`** · **76 variantes `COMPONENT`** · convención `SGFIDM/Nombre`, variantes `Prop=valor`. Texto de encabezado impreso: *"Componentes básicos con propiedades y variantes (Component Sets). Convención de nombres SGFIDM/Nombre. Las instancias se identifican por variantes, no por copias."*

#### 04.1.1 `SGFIDM/Button` — `COMPONENT_SET` `195:2488` (36 variantes)

Eje: `Type ∈ {primary, secondary, tertiary, destructive} × Size ∈ {sm, md, lg} × State ∈ {default, disabled, loading}`.

| Propiedad | sm | md | lg | Token/valor |
|---|---|---|---|---|
| Altura | 32 px | 40 px | 48 px | dimension de componente (∅; 48 = `space-12`, 32 = `space-8` como valores) |
| Padding horizontal | 13 px | 18 px | 22 px | ∅ (fuera de escala) |
| `itemSpacing` (icono↔texto) | 8 px | 8 px | 8 px | ⛓ `space-2` |
| Radio | 6 px | 6 px | 6 px | ⛓ `radius-md` |
| Tipografía etiqueta | Inter Medium 11.5 px / Medium 12.5 px / Medium 13 px | | | ∅ fuera de `SGFIDM/label/large` (§07-E) |

| Type | Fill default | Stroke default | Texto default | Fill disabled | Texto disabled | Loading |
|---|---|---|---|---|---|---|
| `primary` | `#2A2A2A` ⛓`primary` | — | `#FFFFFF` ⛓`on-primary` | `#DBDBDB` ⛓`outline-variant` | `#A3A3A3` ⛓`text-disabled` | "Cargando…" (mismo fill/texto) |
| `secondary` | `#FFFFFF` ⛓`surface` | `#C6C6C6` 1 px ⛓`outline` | `#1C1C1C` ⛓`text-primary` | `#FFFFFF` | stroke `#E6E6E6` ∅, texto `#A3A3A3` | idem con borde normal |
| `tertiary` | transparente | — | `#1C1C1C` ⛓`text-primary` | transparente | `#A3A3A3` | "Cargando…" |
| `destructive` | `#A9442E` ⛓`error` | — | `#FFFFFF` ⛓`on-error` | `#DBDBDB` ⛓`outline-variant` | `#A3A3A3` | "Cargando…" |

Notas: Icono 20 px + etiqueta con gap 8 px. "loading deshabilita el control (sin doble envío)" (notas impresas). "Secondary para acciones alternas; Tertiary para enlaces." "Icon Button siempre con tooltip." Altura sm 32 / md 40 / lg 48 — los tamaños 40 y 48 duplican las métricas del POS (48) y del hit target mínimo (40).

#### 04.1.2 `SGFIDM/Icon Button` — `COMPONENT_SET` `195:2509` (4 variantes)

`Type ∈ {standard, filled} × State ∈ {default, disabled}` · 40×40 px · radio 20 px (∅ fuera de `radius-full`=999).
- `standard/default`: fill transparente. `standard/disabled`: fill `#EDEDED` ∅ (≠ `surface-variant` #F5F5F5, ≠ ink-25 #EDEDED ⛓ ink-25 valor exacto pero sin binding).
- `filled/default`: fill `#2A2A2A` ⛓`primary`. `filled/disabled`: `#DBDBDB` ⛓`outline-variant`.
- Sin icono visible en las variantes documentadas (slot de icono vacío; glifo no prescrito) — ✎ hueco de spec.

#### 04.1.3 `SGFIDM/Checkbox` — `COMPONENT_SET` `195:2520` (3 variantes)

`State ∈ {default, selected, disabled}` · lienzo 40×40 px (hit target) · sin radio propio en el lienzo.
- `default`/`disabled`: lienzo `#FFFFFF`. `selected`: lienzo `#FFFFFF` + caja interior "Caja" 18×18 px, fill+stroke `#2A2A2A` ⛓`primary`, radio 4 px ⛓`radius-sm`, strokeWeight 1.5 px; glyph "✓" Inter Semi Bold 13 px `#FFFFFF` ⛓`on-primary`.

#### 04.1.4 `SGFIDM/Radio` — `COMPONENT_SET` `195:2531` (3 variantes)

Mismo lienzo 40×40. `selected`: anillo "Anillo" 18×18 px elipse fill `#FFFFFF` stroke `#2A2A2A` 1.5 px; punto "Punto" 10×10 px `#2A2A2A` ⛓`primary`.

#### 04.1.5 `SGFIDM/Switch` — `COMPONENT_SET` `195:2541` (3 variantes)

Lienzo 40×24 px · radio 12 px ⛓`radius-xl` · padding [0,2,0,2] / on: padding-right 20.
- `off`: fill `#DBDBDB` ⛓`outline-variant`. `on`: fill `#2A2A2A` ⛓`primary` + perilla "Perilla" 18×18 `#FFFFFF`. `disabled`: `#DBDBDB` ⛓`outline-variant` (indistinguible de `off` salvo por contexto — §07-H).

#### 04.1.6 `SGFIDM/Chip` — `COMPONENT_SET` `195:2560` (6 variantes)

`Variant ∈ {filter, category, status} × State ∈ {default, selected}` · alto 28 px · radio 14 px ∅ (fuera de escala; `radius-full`=999 sería el pill canónico) · padding 0 12 px · gap 6 px · texto Inter Medium 10.5 px ∅ (más cercano a `label/medium` 10, no igual).
- default: fill `#FFFFFF` ⛓`surface` + stroke 1 px `#C6C6C6` ⛓`outline`, texto `#1C1C1C` ⛓`text-primary`.
- selected: fill `#2A2A2A` ⛓`primary`, texto `#FFFFFF` ⛓`on-primary`.
- Etiquetas de ejemplo: "Filtro", "Categoría", "Estado". Chips ≠ Badges (guidelines unifica su uso: "chip vs badge: unificados para evitar duplicación" — Guidelines §Riesgos).

#### 04.1.7 `SGFIDM/Tabs` — `COMPONENT_SET` `195:2568` (2 variantes)

`State ∈ {inactive, active}` · 90×44 px · indicador "Indicador" 58×2 px fill `#1C1C1C` ⛓`text-primary` (no `primary`/`focus-ring`); etiqueta 15 px: inactive `#8B8B8B` ⛓`text-muted`, active `#1C1C1C` ⛓`text-primary`. **Único binding de variable de todo el sistema:** `itemSpacing = VariableID:195:670 (space-1)` en `State=active` (verificado).

#### 04.1.8 `SGFIDM/Divider` — `COMPONENT` `195:2591`
240×1 px · fill `#DBDBDB` ⛓`outline-variant`. Uso: "Separador: 1 px outline-variant".

#### 04.1.9 `SGFIDM/Tooltip` — `COMPONENT` `195:2594`
97×30 px · radio 6 px ⛓`radius-md` · fill `#1C1C1C` ⛓`inverse-surface` · texto `#EBEBEB` ∅ (≈ `on-inverse` pero **no igual**; §07-D) · tipografía ~10–11 px (no verificada al detalle — ✎).

#### 04.1.10 `SGFIDM/Progress — Linear` (determinada / indeterminada) — `COMPONENT` `195:2597`, `195:2600`
Track 240×4 px · radio 2 px ∅ (fuera de escala) · fill de track `#DBDBDB` ⛓`outline-variant`; relleno determinado "Relleno" 150×4 px `#2A2A2A` ⛓`primary`. La indeterminada no muestra relleno estático (animación implícita, no documentada).

#### 04.1.11 `SGFIDM/Badge` — `COMPONENT_SET` `195:2616` (5 variantes)

Alto 20 px · radio 10 px ⛓`radius-lg` · texto blanco `#FFFFFF` ⛓`on-*` (Inter Medium, CAPS; tamaño no parametrizado por estilo).
- `Variant=neutral`: fill `#1C1C1C` ⛓`inverse-surface`/`text-primary` ("22" conteo).
- `Variant=alta — error`: fill `#A9442E` ⛓`error`. `Variant=media — warning`: `#8A6414` ⛓`warning`. `Variant=baja — info`: `#33566E` ⛓`info`. `Variant=exito`: `#3E6B4F` ⛓`success`.
- Mapeo semántico directo a los roles de feedback (Derivado). Nota: guion largo "—" y tilde en "exito" (sin tilde) en los nombres de variante (§07-E).

#### 04.1.12 `SGFIDM/Avatar` — `COMPONENT_SET` `195:2623` (2 variantes)
`Size ∈ {sm, md}` · 32×32 (radio 16 ⛓`radius-2xl`) / 40×40 (radio 20 ∅) · fill `#2A2A2A` ⛓`primary` · iniciales "CM" `#FFFFFF` ⛓`on-primary` Inter Medium.

#### 04.1.13 `SGFIDM/Text Field` — `COMPONENT_SET` `195:2658` (5 variantes)

`State ∈ {default, filled, focus, error, disabled}` · lienzo 320×78 px · etiqueta arriba 11 px `#8B8B8B` ⛓`text-muted`; campo "Campo" 320×44 px (hit-target de formulario de registro: 44 px), radio 6 px ⛓`radius-md`; valor "Valor" 16 px `#1C1C1C` ⛓`text-primary`; ayuda "Ayuda" 11 px.

| Estado | Campo fill | Campo stroke | Stroke weight | Ayuda | Etiqueta |
|---|---|---|---|---|---|
| default | `#FFFFFF` | `#C6C6C6` | 1 px | `#8B8B8B` | `#8B8B8B` |
| filled | `#FFFFFF` | `#C6C6C6` | 1 px | `#8B8B8B` | `#8B8B8B` |
| focus | `#FFFFFF` | `#2A2A2A` ⛓`focus-ring` | **1.5 px** | `#8B8B8B` | `#8B8B8B` |
| error | `#FFFFFF` | `#A9442E` ⛓`error` | **1.5 px** | `#A9442E` | `#8B8B8B` |
| disabled | `#EDEDED` ∅ (`background` es #EDEDED ⛓ pero aplicado crudo) | `#C6C6C6` | 1 px | `#8B8B8B` | `#8B8B8B`; valor `#A3A3A3` ⛓`text-disabled` |

Tipografía: Inter, etiquetas/ayuda 11 px Medium/Regular (no parametrizadas por estilo `SGFIDM/*` — ✎). "Etiqueta arriba (no flotante)" (Foundations). Mensaje de error de ejemplo impreso: "Este campo es obligatorio."

#### 04.1.14 `SGFIDM/Select Field` — `COMPONENT_SET` `195:2683` (3 variantes)

`State ∈ {default, error, disabled}` · mismo lienzo 320×78 px · placeholder "Selecciona…" `#8B8B8B`; valor "SUC-001 · Centro" `#1C1C1C`; error: ayuda `#A9442E`. Sin estado `focus` documentado (asimetría con Text Field — §07-H).

### 04.2 `04 — Components` (sección fuera del nodo auditado; inspeccionada como contexto)

Inventario: 15 items de primer nivel · **4 `COMPONENT_SET`** (`Dialog`, `Notification`, `Sidebar item`, `Dropdown item`) · **20 variantes `COMPONENT`**. Texto de encabezado impreso: *"Composiciones reutilizables sobre las primitivas. Cada uno existe porque la spec o los bocetos lo necesitan de forma recurrente (ver validación, sección 06)."*

#### 04.2.1 `SGFIDM/Indicator card` — `COMPONENT` `195:2705`
268×120 px · radio 10 px ⛓`radius-lg` · fill `#FFFFFF` ⛓`surface` + stroke 1 px `#C6C6C6` ⛓`outline`. Anatomía: eyebrow "VENTAS DEL DÍA" 10 px `#8B8B8B` ⛓`text-muted` · dato principal "$ 4,820.50" 31 px `#1C1C1C` ⛓`text-primary` (Inter Medium/SemiBold — numérico tabular, ✎ usa rol `data/medium` en espíritu) · delta "▲ 12% vs. ayer · 17 ventas" 12 px `#575757` ⛓`text-secondary`. Sin icono en el lienzo verificado.

#### 04.2.2 `SGFIDM/Panel card` — `COMPONENT` `195:2710`
420×150 px · radio 10 px · fill/stroke ⛓ superficie estándar. Anatomía: "PANEL · TÍTULO" `#8B8B8B` · cuerpo "Contenido del panel / Zona de cuerpo: texto, listas, tablas o acciones. El encabezado permanece fijo." `#1C1C1C` `#575757`. Encabezado fijo declarado en el contenido de ejemplo.

#### 04.2.3 `SGFIDM/Empty state` — `COMPONENT` `195:2715`
420×220 px · radio 12 px ⛓`radius-xl` · fill/stroke estándar. Anatomía: círculo-icono "Icono" 56×56 `#F2F2F2` ∅ (off-palette, §07-D) · título "Sin datos todavía" 19 px `#1C1C1C` ⛓`text-primary` (`title/small`-ish 19 ≈ `headline/small`? no: 19/26 = headline/small — ✎ probable) · mensaje "Cuando registres el primer movimiento aparecerá aquí." 16 px `#575757` ⛓`text-secondary`. Regla asociada (Guidelines/Patterns): "Empty state: icono + mensaje + una acción primaria (T18: nunca un vacío sin salida)."

#### 04.2.4 `SGFIDM/PIN input` — `COMPONENT` `195:2729`
320×160 px · radio 12 px ⛓`radius-xl` · fill/stroke estándar. Contenido impreso: "PIN DE ACCESO RÁPIDO" + "6 dígitos · 5 intentos máximos". Decisiones (notas impresas): "6 dígitos; nunca se pre-rellena; error tras intentos fallidos, nunca se guarda en claro."

#### 04.2.5 `SGFIDM/Ticket 80 mm` — `COMPONENT` `195:2738`
240×320 px · radio 2 px ∅ (off-escala) · fill/stroke estándar. Contenido impreso: comercio "FERRETERÍA EL FARO" · sucursal "Sucursal Centro · SUC-001" · folio "VTA-0282 · Hoy 13:40" · líneas de detalle · "TOTAL······················ $600.00" · leyenda obligatoria `""No válido como factura""`. Decisión: "comprobante no fiscal con leyenda obligatoria (T17)."

#### 04.2.6 `SGFIDM/Dialog` — `COMPONENT_SET` `195:2761` (2 variantes)
`Variant ∈ {confirm, destructive}` · 440×261 px · radio 12 px ⛓`radius-xl` · fill `#FFFFFF` ⛓`surface` · stroke 1 px `#C6C6C6` ⛓`outline`.
- `confirm` (`Variant=confirm` `195:2749`): círculo-icono 44×44 `#F2F2F2` ∅ · glifo "?" 24 px `#1C1C1C` · título "¿Confirmar acción?" 21 px `#1C1C1C` · cuerpo "Esta operación se registrará en el historial…" 34 px `#575757` · acciones: Cancelar (blanco, stroke `#C6C6C6`, r=6, 86×38) + Confirmar (`#2A2A2A` ⛓`primary`, r=6, 90×38, etiqueta `#FFFFFF`).
- `destructive` (`Variant=destructive` `195:2760`): círculo-icono `#F3E2DB` ⛓`error-container` · glifo "!" `#A9442E` ⛓`error` · título "¿Eliminar definitivamente?" · cuerpo "Esta acción no se puede deshacer…" · Cancelar ídem · Eliminar (`#A9442E` ⛓`error`, 78×38, etiqueta `#FFFFFF`).
- Elevación: el componente **no** aplica el estilo `elevation/dialog` ni ningún efecto (fills/strokes planos; Notes: Guidelines "FOCUS siempre es anillo visible", P4 usa atenuado de fondo). ✎ El estilo `elevation/dialog` está pensado para diálogos pero no ligado.
- Decisión impresa: "Dialog: siempre con acción secundaria clara y foco inicial en Cancelar en destructivos." · Pattern P4: "Fondo atenuado (ink-900 40%) · acción primaria destructiva única · Cancelar siempre disponible y enfocado".

#### 04.2.7 `SGFIDM/Notification` — `COMPONENT_SET` `195:2794` (4 variantes)

`Variant ∈ {alta, media, baja, exito}` · 343×72 px · radio 10 px ⛓`radius-lg` · fill `#FFFFFF` ⛓`surface` + stroke 1 px `#C6C6C6` ⛓`outline`. Anatomía común: barra de acento "Acento" 4×46 px a la izquierda (x=0) · bloque "Contenido" 280×39 px · eyebrow CAPS 10 px `#8B8B8B` ⛓`text-muted` · mensaje 13 px `#1C1C1C` ⛓`text-primary` · "Ver detalle →" 12 px `#575757` ⛓`text-secondary` · "Cerrar" (✕) `#8B8B8B`.

| Variante | Acento | Eyebrow impreso | Mensaje de ejemplo |
|---|---|---|---|
| `alta` | `#A9442E` ⛓`error` | "PRIORIDAD ALTA" | "Caja con diferencia en el cierre (-$120)." |
| `media` | `#8A6414` ⛓`warning` | "PRIORIDAD MEDIA" | "Tu invitación de empleado expira en 24 h." |
| `baja` | `#33566E` ⛓`info` | "PRIORIDAD BAJA" | "2 productos sin costo registrado." |
| `exito` | `#3E6B4F` ⛓`success` | "ÉXITO" | "Transferencia TRF-0018 recibida." |

Decisión impresa: "Notification: solo accionable, prioridad Alta/Media/Baja/Éxito (exito = confirmación, no celebra)." **No usa containers de feedback como fondo** — patrón propio: acento lateral de 4 px sobre `surface` (§06).

#### 04.2.8 `SGFIDM/Sidebar item` — `COMPONENT_SET` `195:2808` (3 variantes)

`State ∈ {default, active, disabled}` · 232×42 px · radio 8 px ∅ (fuera de escala) · gap 12 px.
- default: fill transparente, texto `#1C1C1C` ⛓`text-primary`.
- **active: fill `#F2F2F2` ∅ (off-palette, §07-D) + "acento de 3 px"** según decisión impresa: "Sidebar item: activo = superficie-container y acento de 3 px; no se usa color para navegar." (Nota: `#F2F2F2` ≠ `surface-container` #FAFAFA — §07-D.)
- disabled: `#A3A3A3` ⛓`text-disabled`.

#### 04.2.9 `SGFIDM/Dropdown item` — `COMPONENT_SET` `195:2815` (2 variantes)

`State ∈ {default, disabled}` · 220×38 px · radio 6 px ⛓`radius-md`. default: texto `#1C1C1C` ⛓`text-primary`. disabled: "Opción no disponible" `#A3A3A3` ⛓`text-disabled`.

#### 04.2.10 `SGFIDM/Search bar` — `COMPONENT` `195:2821`
320×44 px · radio 22 px ∅ (pill; `radius-full` sería lo canónico) · fill `#F2F2F2` ∅ (off-palette, §07-D) · placeholder "Buscar productos, ventas, empleados…" `#8B8B8B` ⛓`text-muted`.

#### 04.2.11 `SGFIDM/Pagination` — `COMPONENT` `195:2837`
288×40 px · fill `#FFFFFF` ⛓`surface`. Contenido impreso: "‹ 1 2 3 … 24 ›"; página actual "2" con texto `#FFFFFF` (indicador activo fill primary — ✎ el chip de página activa usa fill `#2A2A2A` no verificado al detalle); "24" total. Tipografía CAPS no. Regla Guidelines: "paginación estándar (‹ 1 2 3 … n ›)".

#### 04.2.12 `SGFIDM/Widget` — `COMPONENT` `195:2853`
268×150 px · radio 10 px ⛓`radius-lg` · fill/stroke estándar. Contenido impreso: "NOMBRE DEL WIDGET" + "Contenido del widget / Valor principal y metadatos. Arrastrar para reordenar en modo edición (INICIO-08, solo Administrador)." Uso: dashboard editable para Administrador (Guidelines §Perfiles: Cajero/Almacenista/Supervisor con dashboard fijo; solo Administrador (W6)).

#### 04.2.13 `SGFIDM/Top bar` — `COMPONENT` `195:2863`
1112×64 px · fill `#FFFFFF` ⛓`surface` + stroke inferior 1 px `#DBDBDB` ⛓`outline-variant`. Contenido impreso: migas "SGFIDM  /  Módulo  /  Vista" `#575757`/`#8B8B8B` ⛓`text-secondary`/`text-muted` · campo "Buscar…". Sin sombra (confirmación de "sin elevación decorativa").

### 04.3 Patrones (`05 — Patterns`) — contexto, fuera del nodo auditado

8 patrones codificados P1–P8 (frames de primer nivel, 20 `INSTANCE`): P1 Acceso (login EMP-XXX), P2 Formulario (PROD-02), P3 Tabla administrativa, P4 Confirmación destructiva, P5 Vacío/bloqueante, P6 Terminal POS, P7 Tour (INICIO-07), P8 Encabezado contextual de reporte (T20). No son componentes ni tokens; componen los niveles 1–3. Se documentan por completitud en §09.E.

### 04.4 Matriz componente → token (resumen)

| Componente | fill | stroke | radio | texto | binding real |
|---|---|---|---|---|---|
| Button primary | `primary` ⛓ crudo | — | `radius-md` ⛓ | `on-primary` ⛓ | ninguno |
| Button secondary | `surface` ⛓ | `outline` ⛓ | `radius-md` ⛓ | `text-primary` ⛓ | ninguno |
| Button destructive | `error` ⛓ | — | `radius-md` ⛓ | `on-error` ⛓ | ninguno |
| Button disabled | `outline-variant` ⛓ | (`secondary` `#E6E6E6` ∅) | `radius-md` ⛓ | `text-disabled` ⛓ | ninguno |
| Checkbox/Radio selected | (`primary` ⛓ caja/punto) | `primary` ⛓ | `radius-sm` ⛓ | `on-primary` ⛓ | ninguno |
| Switch on/off | `primary`/`outline-variant` ⛓ | — | `radius-xl` ⛓ | — | ninguno |
| Chip selected/default | `primary`/`surface` ⛓ | `outline` ⛓ | 14 px ∅ | `on-primary`/`text-primary` ⛓ | ninguno |
| Badge (5) | feedback ⛓ | — | `radius-lg` ⛓ | `on-*` ⛓ | ninguno |
| Text Field focus/error | `surface` ⛓ | `focus-ring`/`error` ⛓ | `radius-md` ⛓ | `text-*` ⛓ | ninguno |
| Dialog destructive | `surface` ⛓ (+ `error-container` ⛓ círculo) | `outline` ⛓ | `radius-xl` ⛓ | `text-primary`/`error` ⛓ | ninguno |
| Notification (4) | `surface` ⛓ (+ acento feedback ⛓) | `outline` ⛓ | `radius-lg` ⛓ | `text-muted`/`text-primary`/`text-secondary` ⛓ | ninguno |
| Sidebar active | `#F2F2F2` ∅ | — | 8 px ∅ | `text-primary` ⛓ | ninguno |
| Search bar | `#F2F2F2` ∅ | — | 22 px ∅ | `text-muted` ⛓ | ninguno |
| Top bar | `surface` ⛓ | `outline-variant` ⛓ | 0 | `text-secondary`/`text-muted` ⛓ | ninguno |
| Tabs active | transparente | indicador `text-primary` ⛓ | 0 | `text-primary` ⛓ | **`itemSpacing = space-1`** |

**Conclusión de nivel 3:** no hay tokens de componente formalizados; hay *correspondencias de valor*. Un cambio de `primary` en la colección `Semantic color` **no propagaría** a ningún componente (los fills son crudos). Este es el hallazgo arquitectónico central del sistema (§05 y §07-A).

---

## 05. Relaciones y dependencias

### 05.1 Cadena canónica documentada

```mermaid
flowchart LR
    ink700["ink-700<br/>#2A2A2A"] --> primary["primary<br/>#2A2A2A"]
    ink700 --> focus["focus-ring<br/>#2A2A2A"]
    ink100["ink-100<br/>#C6C6C6"] --> secondary["secondary<br/>#C6C6C6"]
    ink100 --> outline["outline<br/>#C6C6C6"]
    ink800["ink-800<br/>#1C1C1C"] --> inverse["inverse-surface<br/>#1C1C1C"]
    ink800 --> tprimary["text-primary<br/>#1C1C1C"]
    ink800 --> onsecondary["on-secondary<br/>#1C1C1C"]
    primary --> btn["Button primary<br/>fill"]
    primary --> switch["Switch on<br/>fill"]
    primary --> checkbox["Checkbox/Radio<br/>selected"]
    primary --> chip["Chip/Filter<br/>selected"]
    primary --> progress["Progress<br/>relleno"]
    primary --> avatar["Avatar<br/>fill"]
    primary --> tooltipx["Tooltip<br/>(ink-800)"]
    focus --> fieldf["Text Field<br/>State=focus<br/>stroke 1.5px"]
    outline --> card["Cards / Fields<br/>stroke 1px"]
    tprimary --> labeltext["Etiquetas y datos<br/>(text-primary)"]
```

### 05.2 Árbol de dependencias por decisión de diseño

```mermaid
flowchart TD
    A["Decisión:<br/>acción principal visible<br/>en interfaz densa"] --> B["primary #2A2A2A"]
    B --> B1["Button primary (fill)"]
    B --> B2["Switch on (track)"]
    B --> B3["Checkbox/Radio selected (caja/anillo+punto)"]
    B --> B4["Chip selected (fill)"]
    B --> B5["Progress determinado (relleno)"]
    B --> B6["Avatar (fill)"]
    B --> B7["Badge neutral (fill = inverse-surface/text-primary #1C1C1C)"]
    C["Decisión:<br/>separación sin peso visual"] --> D["outline #C6C6C6 (1px)<br/>outline-variant #DBDBDB (1px, separadores)"]
    D --> D1["Campos, cards, secondary button"]
    D --> D2["Divider 240×1"]
    D --> D3["Top bar borde inferior"]
    E["Decisión:<br/>feedback jamás solo por color"] --> F["error/success/warning/info<br/>+ containers + on-*-container"]
    F --> F1["Text Field error (borde+ayuda)"]
    F --> F2["Dialog destructive (círculo error-container)"]
    F --> F3["Notification (acento 4px por prioridad)"]
    F --> F4["Badge (neutral/alta/media/baja/éxito)"]
    G["Decisión:<br/>foco accesible sin color"] --> H["focus-ring #2A2A2A · 1.5px"]
    H --> H1["Text Field State=focus"]
    H --> H2["Regla: 'anillo 1.5 px dark' (Guidelines)"]
```

### 05.3 Tabla de correspondencias exhaustiva (nivel 1 ↔ nivel 2)

Relación = **igualdad de valor** (no hay aliases; Verificado). "—" = sin correspondencia.

| Valor | Tokens ink (primitivo) | Tokens semánticos |
|---|---|---|
| `#F5F5F5` | `ink-10` | `surface-variant` |
| `#EDEDED` | `ink-25` | `background` |
| `#DBDBDB` | `ink-50` | `outline-variant` |
| `#C6C6C6` | `ink-100` | `secondary` · `outline` |
| `#A3A3A3` | `ink-200` | `text-disabled` |
| `#8B8B8B` | `ink-300` | `text-muted` |
| `#6E6E6E` | `ink-400` | — |
| `#575757` | `ink-500` | `text-secondary` |
| `#3D3D3D` | `ink-600` | — |
| `#2A2A2A` | `ink-700` | `primary` · `focus-ring` |
| `#1C1C1C` | `ink-800` | `inverse-surface` · `text-primary` · `on-secondary` |
| `#121212` | `ink-900` | — |
| `#FFFFFF` | — (sin primitivo ink; blanco puro) | `surface` · `on-primary` · `on-inverse` · `on-error` · `on-success` · `on-warning` · `on-info` |
| `#FAFAFA` | — | `surface-container` |
| `#A9442E` | — | `error` |
| `#F3E2DB` | — | `error-container` |
| `#6E2A1C` | — | `on-error-container` |
| `#3E6B4F` | — | `success` |
| `#E1EDE5` | — | `success-container` |
| `#24402F` | — | `on-success-container` |
| `#8A6414` | — | `warning` |
| `#F4ECD8` | — | `warning-container` |
| `#54400D` | — | `on-warning-container` |
| `#33566E` | — | `info` |
| `#E3EAF0` | — | `info-container` |
| `#1F3748` | — | `on-info-container` |

### 05.4 Referencias compartidas y duplicados de valor

1. `ink-100` alimenta dos roles con **propósitos estructurales distintos** (`secondary` relleno/contorno de acción alterna vs `outline` contorno de campo/borde estándar) — misma tinta, intención distinta; riesgo de "un valor, dos significados" si se cambia `outline` globalmente.
2. `#2A2A2A` alimenta `primary` y `focus-ring`: **intencional** (el foco es acción embebida), pero si `primary` cambiara de hue, el foco lo seguiría sin que quien edite el foco lo perciba.
3. `#1C1C1C` sirve como superficie invertida, texto primario y texto sobre secondary.
4. `#DBDBDB`: separadores (`outline-variant`), iconografía deshabilitada, fondo de disabled (Button/Icon Button/Switch), track de Progress — todos "tinta al 25 %"—sin distinción de rol en disabled-fill vs separador.
5. `#FFFFFF`: superficie + 7 roles `on-*`.
6. `disabled` no tiene variables propias: se implementa con valores crudos (`#DBDBDB`, `#A3A3A3`, `#E6E6E6`) en los componentes (Verificado) en vez de tokens.

### 05.5 Referencias rotas, tokens sin uso, dependencias circulares

| Tipo | Hallazgo | Evidencia |
|---|---|---|
| Estilos sin referencias | Los **12 estilos de texto** y los **3 estilos de efecto** existen pero **ningún nodo del archivo** los referencia (`textStyleId`/`effectStyleId` vacíos en las 6 secciones inspeccionadas; los componentes usan formato crudo) | use_figma: `styleRefs` = `{}` en Primitives/Components/Foundations |
| Tokens sin consumidor semántico | `ink-400`, `ink-600`, `ink-900` (+ posiblemente `ink-10` sólo via surface-variant) — `ink-400`/`ink-600`/`ink-900` no alimentan ninguna variable semántica local | §03.4 |
| Semánticos sin swatch impreso | `on-error`, `on-success`, `on-warning`, `on-info` (29/33 con swatch) | Foundations |
| Referencias rotas | Ninguna variable `VARIABLE_ALIAS` rota encontrada; no hay aliases en absoluto (por diseño) | API `valuesByMode`: todos valores finales |
| Dependencias circulares | Ninguna (no hay cadena de alias) | — |
| Tokens potencialmente obsoletos | Ninguno marcado; sin embargo `elevation/none` es redundante con "sin estilo" (decisión de librería), y `surface-container` no tiene equivalente ink ni consumidor impreso prioritario | Foundations |
| Componentes con valor directo | **Todos** los componentes inspeccionados (96/96) usan valores crudos; 0 consumen variables (excepto `Tabs active` → `itemSpacing: space-1`) | §04 |
| Elementos sin clasificar | Paddings 13/18/22 px (Button), radios 2/8/14/20/22 px, fill `#F2F2F2`, `#E6E6E6`, `#EBEBEB`, `#FAFAFA`, sombras `#1A1A1A` | §07 |

### 05.6 Diagrama de cobertura de niveles

```mermaid
flowchart TD
    subgraph N1["Nivel 1 · Primitivos — 41"]
        L["12 ink (biblioteca)"]
        SP["8 space (local)"]
        RD["6 radius (local)"]
        TY["12 estilos texto"]
        EL["3 estilos efecto"]
    end
    subgraph N2["Nivel 2 · Semánticos — 33"]
        SUR["5 superficies"]
        ACC["4 acción"]
        BRD["3 contornos"]
        TXT["5 texto"]
        FB["16 feedback (4 familias × 4)"]
    end
    subgraph N3["Nivel 3 · Componentes — 96 variantes / 15 sets"]
        PR["Primitives: Button…Select Field (76)"]
        CP["Components: cards, dialog, notification… (20)"]
    end
    L --> N2
    SP --> N3
    RD --> N3
    TY -.->|"no aplicados"| N3
    EL -.->|"no aplicados"| N3
    N2 -.->|"correspondencia por valor, sin alias"| N3
```

---

## 06. Lenguaje visual propio

### 06.1 Rasgos distintivos (verificados en el nodo auditado)

1. **Monocromatismo como identidad, no como límite.** "Monocromatismo primero — Blanco, negro y grises. El color comunica estados." (Overview §Principio 01, Metodología "y por qué": *"El SGFIDM es un sistema transaccional de alta densidad: el color compite con el dato. La jerarquía se logra con tamaño/peso/superficie; el color se reserva para semántica."*). La escala ink de 12 pasos es la única base cromática.
2. **Inter 400/500/600 exclusivamente**, a tamaños densos (8.5–28 px), sin Display. Tamaño máximo 28 px (lo que en M3 sería `display/headline` aquí no existe).
3. **Feedback emocional desaturado**: terracota `#A9442E` (error), verde `#3E6B4F`, ámbar `#8A6414`, azul `#33566E` — hues tierra, lejos de los rojos/verdes saturados de M3 baseline. El contenedor es tinte al ~90 % luminosidad; el texto-contenedor es la misma hue oscurecida.
4. **El foco no es un color.** Anillo 1.5 px `#2A2A2A` sobre cualquier superficie monocromática; cumple 3:1 sin matiz (WCAG 1.4.11) — decisión justificada en Guidelines §"Por qué el foco no usa color".
5. **Elevación funcional mínima**: 3 niveles (`none`, `raised` hairline 1 px/3 px blur @8 %, `dialog` ambiental −6 spread @22 %). "✕ Sombras para separar contenido lateral: usar outline y espacio". Los componentes inspeccionados **no aplican** estos estilos (ninguna sombra en canvas).
6. **Geometría de baja tensión**: radios escalonados 4/6/10/12/16; pills sólo donde el patrón lo exige (icon button, chip, switch, search bar). Nada por encima de 16 px en elementos de sistema ("solo modales, máx. 16").
7. **Bordes de 1 px como separadores universales** (`outline`/`outline-variant`); nunca bordes dobles; nunca degradados.
8. **Densidad controlada**: filas 44 px, hit target 40 px, POS 48 px, ticket 80 mm — el sistema respira en 4 pt pero empaqueta como ERP. CAPS + tracking para eyebrows/encabezados de tabla.
9. **Estados que no dependen solo del color**: todo estado lleva icono o etiqueta (badge, glifo, helper). "UN COLOR, UN SIGNIFICADO · SIEMPRE CON TEXTO O ICONO".
10. **Notification con acento lateral de 4 px** en vez de fondo tintado: decisión propia frente al patrón M3 (snackbar/banner con contenedor lleno). Tres prioridades + éxito; "exito = confirmación, no celebra".
11. **Datos como primera clase**: `SGFIDM/data/medium` (Inter Medium 11/16 +0.1) para códigos EMP/VTA/CAJ y montos; "números tabulares naturales" (Guidelines §Por qué Inter).
12. **Nombres con disciplina**: `SGFIDM/Nombre`, variantes `Prop=valor`, estados minúscula — "Consistencia de nomenclatura" es regla de utilización, no solo convención.

### 06.2 Convenciones heredadas de M3 (estructura, no estética)

| Elemento | En SGFIDM |
|---|---|
| Roles `primary/on-primary/…/outline-variant` | Mismos nombres, valores gris/tinte |
| Pares container/on-container | 4 familias completas (error/success/warning/info) |
| Variante-como-componente (`Size/State/Type`) | 96 variantes en 15 Component Sets |
| Hit target generoso (40 px) | Sí (menos que M3-48; ver adaptación) |
| Foco independiente del hue | Sí, reforzado con 1.5 px y tinta pura |
| FAB / navegación inferior | **Ausentes** (ERP de escritorio-first) |
| Motion de énfasis / spring | **Ausente** (sin motion tokens) |
| Dynamic color / theming | **Ausente** (monocromo fijo) |
| Shape scale M3 (16–28 px) | Descartado; máximo 16 px |

### 06.3 Adaptaciones documentadas con justificación propia (fuentes: `06 — Guidelines`)

| Decisión SGFIDM | Justificación impresa (transcrita) |
|---|---|
| Monocromático | "el color compite con el dato. La jerarquía se logra con tamaño/peso/superficie; el color se reserva para semántica." |
| Inter | "Legible a 11–13 px, números tabulares naturales, una sola familia con 400/500/600, y ya presente en el producto." |
| Sin Display | "No hay titulares de marketing. El tamaño máximo (28 px) es suficiente para orientar sin romper la escala de densidad." |
| 12 estilos y no 40 | "Roles semánticos + 2 tamaños de cuerpo + 1 de datos + 4 etiquetas cubren todas las necesidades detectadas en 116 artefactos." |
| 33 tokens y no 200 | "El sistema cubre el 95 % de casos con roles; los grises primitivos (ink-*) quedan disponibles pero no se usan directamente en pantallas." |
| Foco sin color | "El anillo dark de 1.5 px distingue foco sobre cualquier superficie monocromática y cumple 3:1 sin depender del matiz (WCAG 2.1 §1.4.11)." |
| Se descartó M3 | "Paletas expresivas (secondary colorful), motion de énfasis, elevación decorativa, shapes redondeadas 28 px, tipografía Display/headline separada de la escala body." |

### 06.4 Decisiones cuya procedencia no puede determinarse

- Existencia de `surface-container` como **único** nivel (¿simplificación de la rampa M3 `surfaceContainerLowest…Highest`?).
- Radio `radius-full = 999` (patrón Bootstrap/Tailwind) vs `100 %` — la variable usa 999, convención antigua, no M3 (M3 usa shape scale con valores fijos y "full" como concepto en FAB; no hay equivalente numérico estándar).
- Uso de `#F2F2F2` (Sidebar active, Search bar, Empty state icon, Dialog confirm icon) y `#FAFAFA` (surface-container): **grises entre pasos de ink** (ink-10 #F5F5F5 / ink-25 #EDEDED). Ni M3 ni la escala ink los prescriben → decisión local sin documentar (o arrastre de boceto — "Consolidación — SGFIDM v2.3" existe como página; procedencia exacta no verificable desde el nodo).
- `#E6E6E6` (secondary disabled stroke): fuera de ink → decisión local.
- `#EBEBEB` (texto de Tooltip): casi `on-inverse` (#FFFFFF) pero distinto → decisión local.
- Sombras `#1A1A1A` en `elevation/*`: tinta distinta de ink-900 `#121212` e ink-800 `#1C1C1C` → decisión local.

### 06.5 Materialidad y profundidad

El sistema es **plan con contornos**, no de superficies apiladas: la separación se logra con 1 px de outline + espacio en blanco (`space-*`), no con elevación ni overlay. Los únicos elementos con profundidad declarada son `Dialog` (elevation/dialog, no aplicada en canvas) y `Tooltip` (inverso). Los "bloques invertidos" (`inverse-surface`) son el único bloque oscuro del sistema y se usan con moderación (tooltips y badges neutral). La "materialidad" de M3 (superficies tonales) está **ausente** por decisión expresa.

### 06.6 Tratamiento de estados

| Estado | Tratamiento verificado |
|---|---|
| Hover / Pressed | No diseñados estáticamente; especificados como reglas ("superficie-container y shift de 1 px respectivamente"), verificados en prototipo |
| Focus | Anillo 1.5 px `#2A2A2A`; nunca solo tono |
| Disabled | `#DBDBDB` fill / `#A3A3A3` texto / `#E6E6E6` stroke — sin variables propias |
| Loading | Texto "Cargando…" + control deshabilitado; icono de spinner no prescrito (GAP) |
| Error | Borde+ayuda `#A9442E` 1.5 px en fields; doble confirmación en destructivos |
| Selected | Fill `primary` con contenido `on-primary` (chips, tabs, checkbox) |
| Active (nav) | `#F2F2F2` + acento 3 px (sidebar) — sin uso de color para navegar |

---

## 07. Auditoría y observaciones

> Ningún hallazgo implica corrección en esta tarea. Se registran para auditoría futura. Clasificación: (A) arquitectónico · (B) duplicado · (C) inconsistencia de vinculación · (D) valor fuera de paleta/sistema · (E) nomenclatura · (F) procedencia/dependencia · (G) contraste/accesibilidad · (H) especificación incompleta · (I) documentación.

### 07.A Hallazgos arquitectónicos

- **A-1 · Las colecciones locales no referencian a los primitivos de biblioteca.** `Semantic color` fija RGB finales; cambiar `ink-100` en la librería `Primitives` no propagaría a `secondary`/`outline`. La cadena primitivo→semántico es documental, no ejecutable. *Impacto: mantenimiento alto; fuente: §05.4.*
- **A-2 · Los componentes no consumen ninguna variable ni estilo.** 96/96 variantes usan fills/strokes/textos crudos (única excepción: `Tabs active` → `itemSpacing: space-1`). Un cambio global de `primary` o `outline` **no** se propaga. *Impacto: crítico para theming/mantenimiento.*
- **A-3 · Los 12 estilos de texto y 3 de efecto no están aplicados en ningún nodo** (verificado en las 6 secciones). Existen como librería de referencia sin consumidores. *Tipo: I.*
- **A-4 · Doble fuente de verdad de color:** swatches impresos (Foundations) vs variables (`Semantic color`) — los valores coinciden 33/33, pero los swatches no están ligados; una edición futura divergiría silenciosamente. *Tipo: C.*
- **A-5 · Los primitivos viven en una librería cuyo archivo publicador no se pudo identificar** (`Primitives`, `VariableCollectionId:200:730`, modo `Mode 1`, scopes `ALL_SCOPES`). No figura entre las 2 librerías suscritas listadas por `get_libraries` (`Material 3 Design Kit`, `Simple Design System` — ambas community). Las variables ink-10/25…900 resuelven por `getVariableByIdAsync`, pero su archivo origen no es navegable/identificable con las herramientas disponibles. *Tipo: F.*
- **A-6 · El borde/foco de 1.5 px (foco, checkbox, radio, error) no tiene variable** — es un peso tipográfico “de hecho”, no un token (`strokeWeight` crudo). *Tipo: D/H.*

### 07.B Duplicados y valores repetidos con nombres distintos

| Valor | Aparece como |
|---|---|
| `#C6C6C6` | `ink-100` · `secondary` · `outline` (y strokes de campo/card/botones crudos) |
| `#DBDBDB` | `ink-50` · `outline-variant` · fondo disabled (crudo) · track Progress (crudo) · divider (crudo) · swatch `ink-50` ligado a biblioteca |
| `#2A2A2A` | `ink-700` · `primary` · `focus-ring` · botón primary, switch on, chip selected, progress, avatar, Icon Button filled, Pagination activo (✎) |
| `#1C1C1C` | `ink-800` · `inverse-surface` · `text-primary` · `on-secondary` · tabs indicador/etiqueta activa · tooltip fill |
| `#FFFFFF` | `surface` · 7 × `on-*` · botones secondary/chip default fill · exports |
| `#A3A3A3` | `ink-200` · `text-disabled` · textos disabled crudos |
| `#8B8B8B` | `ink-300` · `text-muted` · eyebrows/captions crudos |

**B-1 · Duplicación estructural:** `ink-25` ≡ `background` ≡ fondo disabled de Icon Button estándar (`#EDEDED`) — tres conceptos, un valor.

### 07.C Inconsistencias de vinculación (variables ↔ canvas)

- **C-1 ·** Swatches semánticos de Foundations con fills crudos no ligados a las variables semánticas (12 ink ligados; 29 semánticos no).
- **C-2 ·** `elevation/dialog` no aplicada en el Dialog (el componente está plano); `elevation/raised` no observado en ningún nodo (hover es regla de prototipo).
- **C-3 ·** `space-1` ligado solo en `Tabs active`; nada más en el sistema referencia `space-*` ni `radius-*`. Los radios impresos en canvas (2/6/8/10/12/14/16/20/22) coinciden *por casualidad dimensional*, no por alias.
- **C-4 ·** Ningún texto usa el estilo que le correspondería por nombre (p. ej. `Button` usa 11.5/12.5/13 px sin estilo; `data/medium` no verificado en ningún nodo).

### 07.D Valores fuera de la paleta ink/semántica (off-palette)

| Valor | Dónde aparece | Observación |
|---|---|---|
| `#FAFAFA` | `surface-container` | Entre `surface` y `background`; no en ink |
| `#F2F2F2` | Sidebar active · Search bar · Empty state icono · Dialog confirm icono | Tres usos, un off-palette común |
| `#E6E6E6` | Button secondary disabled stroke | No en ink/semánticas |
| `#EBEBEB` | Texto de Tooltip | ≠ `on-inverse` (#FFFFFF) |
| `#1A1A1A` | Sombras `elevation/raised`/`dialog` (rgba 26,26,26) | ≠ ink-900/800 |
| `#F5F5F5` | `surface-variant` ≡ `ink-10` ✓ (en paleta) — listado para contraste | — |

### 07.E Nomenclatura

- **E-1 ·** Variantes de Badge/Notification con em-dash y espacio (`Variant=alta — error`, `Variant=media — warning`, `Variant=baja — info`, `Variant=exito` vs. tilde "éxito" en textos) — mezcla de convenciones; Guidelines exige "estados en minúscula" (cumplido) pero no regula separadores.
- **E-2 ·** `SGFIDM/Progress — Linear (determinada)` mezcla em-dash + paréntesis + tildes; `Ticket 80 mm` usa minúsculas y unidades dentro del nombre.
- **E-3 ·** `exito` (Badge/Notification) y `Éxito` (textos) coexisten; el token textual no normaliza tildes.
- **E-4 ·** `radius-full=999` en vez de `100 %` o `9999`: convención heredada no documentada.
- **E-5 ·** Colecciones sin prefijo `SGFIDM/` (`Semantic color`, `Spacing`, `Radius`, `Primitives`) mientras estilos y componentes sí lo llevan.
- **E-6 ·** `SGFIDM/elevation/none` como estilo vacío: nombre correcto pero semánticamente redundante (un estilo que prescribe "nada").

### 07.F Procedencia y dependencias externas

- **F-1 ·** Origen exacto de la librería `Primitives` (A-5): **No determinado**. Si es una librería de equipo SGFIDM, el archivo auditado depende de ella y la especificación debe replicarla o importarla; si es externa, constituye una dependencia no documentada de terceros.
- **F-2 ·** Librerías comunitarias suscritas (`Material 3 Design Kit`, `Simple Design System`) presentes pero **sin referencias** desde ningún nodo auditado — dependencias posiblemente heredadas del scaffold. Riesgo de contaminación futura si alguien arrastra componentes de ellas.
- **F-3 ·** El patrón `P6 · POS` y `Ticket 80 mm` implican la web app de producción (“POS-01”, "INICIO-08", "G10"…): codificación de requisitos opaca sin el documento funcional completo; no auditados aquí.

### 07.G Contraste y accesibilidad (cálculos derivados, WCAG 2.1)

| Par | Ratio aprox. | Veredicto |
|---|---|---|
| `text-primary #1C1C1C` sobre `background #EDEDED` | ≈ 13.1:1 | OK |
| `text-secondary #575757` sobre `#EDEDED` | ≈ 6.3:1 | OK |
| `text-muted #8B8B8B` sobre `#EDEDED` | ≈ 3.1:1 | **Falla 4.5:1** (falla AA para texto normal; pasa para texto grande ≥ 18 pt/14 pt negrita) — riesgo en captions 11/10 px |
| `text-disabled #A3A3A3` sobre `#DBDBDB` | ≈ 1.6:1 | Falla — pero disabled está exento (WCAG 1.4.3 nota); aún así ilegible: revisar |
| `on-primary #FFFFFF` sobre `primary #2A2A2A` | ≈ 12.6:1 | OK |
| `on-error-container #6E2A1C` sobre `error-container #F3E2DB` | ≈ 8.6:1 | OK |
| `on-success-container #24402F` sobre `success-container #E1EDE5` | ≈ 8.0:1 | OK |
| `on-warning-container #54400D` sobre `warning-container #F4ECD8` | ≈ 7.6:1 | OK |
| `on-info-container #1F3748` sobre `info-container #E3EAF0` | ≈ 8.9:1 | OK |
| `text-muted` sobre `surface #FFFFFF` | ≈ 3.5:1 | Falla 4.5:1 (AA normal) |
| Botón primary disabled (`#A3A3A3` sobre `#DBDBDB`) | ≈ 1.6:1 | Exento (disabled) pero pobre |
| Foco 1.5 px `#2A2A2A` sobre `#EDEDED` | ≈ 11.7:1 | OK (no-text 3:1 ampliamente) |

*Los ratios son derivados (cálculo rel. luminance WCAG), no extraídos de Figma.*

### 07.H Especificación incompleta / asimetrías

- **H-1 ·** Select Field sin estado `focus` (Text Field sí). Ambos comparten lienzo; la asimetría no está justificada en el nodo.
- **H-2 ·** `disabled` en Switch es indistinguible de `off` (ambos `#DBDBDB`).
- **H-3 ·** Icon Button existe sin iconos prescritos en las variantes (slot vacío en el lienzo documentado); "Icon Button siempre con tooltip" pero no hay binding tooltip↔button.
- **H-4 ·** Loading sin spinner/indicador prescrito (solo texto "Cargando…").
- **H-5 ·** `SGFIDM/table/header` 8.5 px CAPS — por debajo del mínimo legible habitual (aunque por encima del mínimo absoluto de 8 pt); su Kontrast con `#8B8B8B` caería por debajo de 4.5:1 si se usara muted — usar `text-secondary`, no declarado.
- **H-6 ·** Button sm usa 11.5 px, tamaño inexistente en `SGFIDM/*`; label/large (12.5) no se usa en sm.
- **H-7 ·** El sistema documenta "Densidad por contexto" pero no existe token de densidad; las alturas 40/44/48 viven como dimensiones de componente.
- **H-8 ·** No hay token de `stroke` genérico (outline/width) — 1 px y 1.5 px hardcoded.
- **H-9 ·** `SGFIDM/Tooltip` existe como componente pero su color de texto (`#EBEBEB`) no corresponde a ningún token.
- **H-10 ·** Notification promete cierre ("✕") sin rol ni teclado documentado; PIN input "5 intentos máximos" sin patrón de bloqueo visual (auth-14 referido en Guidelines pero no en el componente).

### 07.I Hallazgos de documentación

- **I-1 ·** Swatches impresos coinciden con variables (33/33) pero no se declaran como "same source" — duplicación riesgosa.
- **I-2 ·** Guidelines declara “33 tokens y no 200” — contabilidad consistente con la colección `Semantic color` (33), pero la cifra omite spacing/radius/estilos (total real 41 primitivos + 33 semánticos).
- **I-3 ·** Foundations imprime "INK (GRISES)" con roles FONDO/BORDE/TEXTO/ACCIÓN que se solapan con la capa semántica (doble anotación).
- **I-4 ·** "116 artefactos" (Guidelines) no es trazable desde el nodo; no se auditó su inventario.

### 07.J Oportunidades de mejora (solo registro; no ejecutar)

1. Introducir aliases `ink-*` → semánticos (VARIABLE_ALIAS) para propagación real, manteniendo nombres.
2. Ligar swatches a variables semánticas y componentes a variables/estilos (o aceptar y documentar el sistema como "valores fijos").
3. Unificar los off-palette (`#F2F2F2`, `#FAFAFA`, `#E6E6E6`, `#EBEBEB`, `#1A1A1A`) dentro de la escala ink o elevarlos a tokens propios nombrados.
4. Añadir codeSyntax (p. ej. `--color-primary`, `space-4`, `radius-md`) para exportación CSS/TS.
5. Definir tokens de componente derivados (`button-primary-fill = primary`) si se quiere tematizar.
6. Resolver contraste de `text-muted` sobre fondos claros (subir a `ink-400`/`#6E6E6E` o restringir uso a texto grande).
7. Publicar la colección `Primitives` desde un archivo librería identificable y documentado.
8. Añadir modo de alto contraste (ya declarado "Siguiente" en Guidelines).

---

## 08. Glosario

- **Álgebra de niveles** — progresión Primitivo → Semántico → Componente → Interfaz; en SGFIDM la cadena es por valor, no por alias.
- **Atomic Design** — vocabulario de la auditoría para agrupar tokens (átomos=primitivos, moléculas=semánticos, organismos=componentes). El archivo fuente no usa esta nomenclatura.
- **CAPS / eyebrow** — etiqueta en mayúsculas con tracking ≥ +0.4 (`label/medium`, `label/small`, `table/header`).
- **Collection (variable)** — contenedor Figma de variables con modos (`Semantic color`, `Spacing`, `Radius`, `Primitives`).
- **Component Set** — conjunto de variantes de un componente (15 en el archivo: 11 primitivos + 4 compuestos).
- **Container (feedback)** — rol M3 `X-container` con fondo tinte y `on-X-container` para texto; en SGFIDM solo se usan en Dialog destructive (error-container) y como spec; las Notification no los usan.
- **Densidad legible** — principio 03: datos compactos, controles eficientes (ERP).
- **Disabled** — estado deshabilitado; valores crudos, sin tokens.
- **Eyebrow** — microetiqueta CAPS sobre secciones (`label/small`).
- **Focus ring** — anillo 1.5 px `#2A2A2A`; nunca solo cambio de tono.
- **Hairline** — sombra/borde de peso mínimo perceptible (`elevation/raised` = y=1 blur=3 α 0.08).
- **Hit target** — objetivo táctil mínimo; 40 × 40 px (POS: 48 px).
- **ink** — escala de grises de 12 pasos (`ink-10…ink-900`); única base cromática.
- **Modo** — eje temático de una colección; único modo `Valores` en SGFIDM.
- **Off-palette** — valor fuera de ink y de la colección semántica (§07-D).
- **P1…P8** — patrones codificados en `05 — Patterns` (no componentes).
- **Roles `on-*`** — color de contenido sobre un rol de fondo (`on-primary`, `on-error-container`…).
- **Segmented / container nesting** — `surface-container` ("Anidados"): tercer nivel de superficie (app → tarjeta → anidado).
- **Swatch** — muestra visual documental en Foundations; no ligada a variables.
- **Táctil / POS** — contextos de densidad especial: formularios 44 px, tablas 44 px, POS 48 px.
- **Token** — decisión de diseño nombrada y reproducible (variable, estilo o convención documentada). En SGFIDM conviven tokens formales (variables/estilos) y tokens de-facto (valores crudos unificados).
- **T17 / T18 / T20 / G10 / W4…** — códigos de requisitos referidos en el nodo (documento funcional externo; no auditados).
- **Variable font** — Inter con `variationSettings` (`wght`, `slnt=0`).
- **Verificado / Derivado / Inferido / No determinado** — niveles de confianza (§09.F).

---

## 09. Anexos

### 09.A Inventario completo de tokens formales

**Colección `Semantic color`** (modo Valores; `hiddenFromPublishing=false`; referencias al nodo Foundations):
background `195:636` · surface `195:637` · surface-variant `195:638` · surface-container `195:639` · inverse-surface `195:640` · primary `195:641` · on-primary `195:642` · secondary `195:643` · on-secondary `195:644` · outline `195:645` · outline-variant `195:646` · text-primary `195:647` · text-secondary `195:648` · text-muted `195:649` · text-disabled `195:650` · on-inverse `195:651` · error `195:652` · on-error `195:653` · error-container `195:654` · on-error-container `195:655` · success `195:656` · on-success `195:657` · success-container `195:658` · on-success-container `195:659` · warning `195:660` · on-warning `195:661` · warning-container `195:662` · on-warning-container `195:663` · info `195:664` · on-info `195:665` · info-container `195:666` · on-info-container `195:667` · focus-ring `195:668`.

**Colección `Spacing`**: space-1 `195:670`=4 · space-2 `195:671`=8 · space-3 `195:672`=12 · space-4 `195:673`=16 · space-6 `195:674`=24 · space-8 `195:675`=32 · space-12 `195:676`=48 · space-16 `195:677`=64.

**Colección `Radius`**: radius-sm `195:679`=4 · radius-md `195:680`=6 · radius-lg `195:681`=10 · radius-xl `195:682`=12 · radius-2xl `195:683`=16 · radius-full `195:684`=999.

**Biblioteca `Primitives`**: ink-10 `200:731` · ink-25 `200:734` · ink-50 `200:735` · ink-100 `200:736` · ink-200 `200:737` · ink-300 `200:738` · ink-400 `200:739` · ink-500 `200:740` · ink-600 `200:741` · ink-700 `200:742` · ink-800 `200:743` · ink-900 `200:744`.

**Estilos de texto `SGFIDM/*`**: headline/large `S:e0957a5d…` · headline/small `S:d6c042c1…` · title/medium `S:ce7c6624…` · title/small `S:ddee3c13…` · body/large `S:d7946492…` · body/medium `S:a1bd85b2…` · body/small `S:63e57211…` · data/medium `S:335d49f7…` · label/large `S:9f8abcc5…` · label/medium `S:ecf8db86…` · label/small `S:8998897d…` · table/header `S:e03085ac…`. Familia Inter (400/500/600), `variationSettings` wghts `400/500/600`, `slnt:0`.

**Estilos de efecto `SGFIDM/elevation/*`**: none `S:02720293…` (vacío) · raised `S:b9a9eb1a…` · dialog `S:ac8978c2…`.

### 09.B Datos de origen

- Archivo: `SGFIDM` · `fileKey: aFdYIAXpAGeMysj6MFqgQI` · URL con nodo: `https://www.figma.com/design/aFdYIAXpAGeMysj6MFqgQI/SGFIDM?node-id=195-630&m=dev`
- Página auditada: `Design System` (`189:1724`). Secciones: `01 — Overview` `195:629` · **`02 — Foundations` `195:630` (auditada)** · `03 — Primitives` `195:631` · `04 — Components` `195:632` · `05 — Patterns` `195:633` · `06 — Guidelines` `195:634`.
- Otras páginas (fuera de alcance): `PWA/Boceto` `2:2` · `Consolidación — SGFIDM v2.3` `190:629`.
- Dimensiones del nodo auditado: `x=2270 y=−2108 w=2700 h=3230`.
- Colecciones locales: `Semantic color` `VariableCollectionId:195:635` (`195:0`) · `Spacing` `…:669` (`195:1`) · `Radius` `…:678` (`195:2`). Default mode = único mode.
- Librería suscritas: `Material 3 Design Kit` y `Simple Design System` (community), sin referencias desde lo auditado.

### 09.C Referencias de Figma por categoría

| Categoría | IDs |
|---|---|
| Swatches ink (ligadas, biblioteca) | 12 frames `195:1855…195:1913` → `Color` `195:1856…195:1911` → `VariableID:200:731…744` |
| Swatches semánticos (sin ligar) | `background 195:1916/1917` … `focus-ring 195:1971/1972`, `error 195:2003/2004` … `on-info-container 195:2058/2059` |
| Tipografía (frames) | `195:2064…195:2111` |
| Espaciado (frames) | `195:2120…195:2135` |
| Densidad (frame) | `195:2136` |
| Radios (frames) | `195:2149…195:2170` |
| Elevación (frames) | `195:2175…195:2183` |
| Iconografía (textos) | `195:2184…195:2198` |
| Componentes primitivos | §04.1 (IDs `195:2370…195:2683`) · sets `11` |
| Componentes compuestos | §04.2 (IDs `195:2705…195:2863`) · sets `4` (`195:2761`, `195:2794`, `195:2808`, `195:2815`) |

### 09.D Información necesaria para reproducir la extracción

1. Acceso (lectura) al archivo; herramientas Figma MCP: `get_metadata`, `get_screenshot`, `use_figma` (código de solo lectura: `getLocalVariableCollectionsAsync`, `getLocalVariablesAsync`, `getLocalTextStylesAsync`, `getLocalEffectStylesAsync`, `getLocalPaintStylesAsync`, `getLocalGridStylesAsync`, `getNodeByIdAsync(…).findAllWithCriteria`, `boundVariables`).
2. Conversión float→hex: `round(v × 255)`; los ink-swatches se ligan a biblioteca `VariableCollectionId:200:730` (modo `200:0`).
3. Los `styleRefs` se obtienen leyendo `textStyleId/effectStyleId/fillStyleId/strokeStyleId/gridStyleId` en todo el árbol — resultado vacío (§05.5).
4. Conteos: `findAllWithCriteria({types:['COMPONENT','COMPONENT_SET','INSTANCE','TEXT']})`.
5. Ningún paso modificó el archivo (operaciones de lectura; sin `use_figma` de escritura).

### 09.E Patrones codificados (referencia rápida; `05 — Patterns`, fuera de nodo pero inseparables del sistema)

| Código | Patrón | Reglas impresas |
|---|---|---|
| P1 | Acceso empleado | EMP-XXX + contraseña/OTP; el correo NO es identificador; bloqueo P4-like |
| P2 | Formulario estándar | Etiqueta arriba · validación al blur · 1 mensaje/campo · 1 acción primaria |
| P3 | Tabla administrativa | Header CAPS · fila 44 px · acciones al final · orden visible · paginación `‹ n ›` |
| P4 | Confirmación destructiva | Fondo ink-900 @40 % · primaria destructiva única · Cancelar enfocado |
| P5 | Vacío / bloqueado | Nunca vacío sin salida (T18/T39) · contacto a Administrador |
| P6 | Terminal POS | Búsqueda unificada + carrito + cobro; caja abierta requerida; ≤48 px/acción |
| P7 | Tour de primer uso | 4 pasos · “Saltar tour” siempre visible · ligado al Usuario, no al dispositivo |
| P8 | Encabezado de reporte (T20) | Periodo · sucursal · filtros · fecha/hora · usuario · moneda — visible y exportado |

### 09.F Niveles de confianza usados en este documento

- **Verificado** — extraído directamente de Figma (variables, estilos, nodos, textos).
- **Derivado** — igualdad/referencia comprobable (p. ej. hex variable = hex swatch; semantic = valor de ink).
- **Inferido** — interpretación respaldada por estructura visual (p. ej. rol del círculo de icono en Dialog; mapeo Notification→feedback).
- **No determinado** — información insuficiente (origen exacto de librería `Primitives`; motion; theming; contenido de páginas producto).

### 09.G Resumen de cobertura

**Elementos inspeccionados (conteo)**

| Elemento | N.º | Cobertura |
|---|---|---|
| Nodos en sección auditada `195:630` | 111 hijos → 229 textos + 119 frames + 12 swatches ink ligados | **100 % inspeccionados** |
| Swatches impresos con hex verificado vs variables | 33/33 semánticos + 12/12 ink | 100 % |
| Variables locales | 47 (33 COLOR + 8 FLOAT espacio + 6 FLOAT radio) | 100 % |
| Variables de biblioteca ink | 12 (col. `Primitives`) | 100 % de las visibles vía binding; el conjunto total de la biblioteca **no es enumerable** → cobertura parcial documentada |
| Estilos de texto | 12 | 100 % |
| Estilos de efecto | 3 | 100 % |
| Estilos de color / cuadrícula | 0 | — |
| COMPONENT_SET | 15 (11 + 4) | 100 % |
| Variantes COMPONENT | 96 (76 + 20) | 100 % con fills/strokes/radios/texto |
| Componentes profundos (internos) | 20 (muestra dirigida) | ~21 % — resto inferible por uniformidad verificada |
| Secciones de contexto (01, 03, 04, 05, 06) | 6/6 revisadas; textos íntegros extraídos | 100 % textos; visual de 04/03/06 no renderizada |
| Páginas producto (PWA, Consolidación) | 0 | No auditadas (fuera de alcance) |

**Tokens encontrados y documentados**

| Nivel | Encontrados | Documentados |
|---|---|---|
| Primitivos | 12 ink + 8 space + 6 radius + 12 text styles + 3 effect styles = **41** | **41** (100 %) |
| Semánticos | **33** | **33** (100 %) |
| Componentes (tokens formales) | **0** | 0 (documentado; uso crudo catalogado para 96 variantes) |
| De facto (valor directo en canvas) | 375+ ocurrencias de fills/strokes crudos | Tabulados por componente/sección (§04) |

**Elementos pendientes / no alcanzables**

1. Archivo publicador y contenido completo de la colección biblioteca `Primitives` (A-5/F-1).
2. Render visual de `03`–`06` (no se generaron screenshots; la documentación usa datos vectoriales).
3. Código fuente (no hay repositorio de componentes en el alcance de esta auditoría).
4. Guías de prototipo (hover/pressed/loading como animaciones) — solo reglas impresas.
5. Documento funcional externo con códigos T17/T18/T20/G10/… — no accesible.

**Porcentaje de cobertura (base cuantificable):** sección auditada ≈ **100 %**; sistema completo (con 03–06) ≈ **90 %** de nodos tocados; páginas producto **0 %** (fuera de alcance). No se ofrece un 96/100 % global único: la base no es homogénea entre niveles.

**Limitaciones técnicas:** biblioteca ink no enumerable vía API pública MCP; `get_metadata` trunca textos (resuelto con extracción `characters`); swatches sin binding; sin acceso a Modo oscuro/variables de tema; ratios WCAG calculados, no impresos.

**Confirmación de integridad:** todos los elementos accesibles de la fuente fueron inspeccionados; todos los tokens identificados están registrados (41 + 33 + 0 formalizados); no se detectaron categorías omitidas dentro del nodo objetivo; las relaciones entre niveles están documentadas; los nombres originales y aliases (`SGFIDM/…`, `Prop=valor`) se conservaron; todos los hallazgos están clasificados Verificado/Derivado/Inferido/No determinado; ningún diagrama contradice las referencias documentadas.

---

*Fin del documento. SGFIDM — Especificación del Sistema de Diseño v1.0 · Generado 2026-11-12 · Archivo fuente: aFdYIAXpAGeMysj6MFqgQI · Nodo auditado: 195:630.*

