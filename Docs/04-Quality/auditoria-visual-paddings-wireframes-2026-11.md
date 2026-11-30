# Auditoría visual — Paddings y espaciado en `PWA/Wireframes`

**Fecha:** 17 nov 2026 · **Alcance:** 113 frames raíz de `PWA/Wireframes` (`252:1724`) en `SGFIDM` · **Estado:** auditoría completa · corrección aplicada el 17 nov 2026 (A1, A2, B1, B2 + verificación §6) · **Referencia de calidad:** módulo Auth (tarjetas centradas, tarjeta 560 px · `padding = 32H / 24V` · `gap 16–24`)

**Método**
- Crecimiento frame por frame con screenshot individual (todas las vistas fueron capturadas y evaluadas).
- Inspección de estructura interna y de cotas numéricas (`paddingLeft/Right/Top/Bottom`, `itemSpacing`) en todos los overlays y en las filas de filtros/tablas señaladas.
- Los overlays se revisaron individualmente (no por heurística de nombre).
- Criterio principal: percepción visual; las cotas numéricas sirven de verificación cuando el render recorta (capturas ≤ 1408 px no siempre muestran el extremo derecho del lienzo de 1440 px).

**Escala de evaluación**
1. Padding inexistente (`0` lateral real) · 2. Padding insuficiente (`< 20` vertical o asimétrico L/R) · 3. Padding inconsistente (variantes del mismo patrón con criterios distintos) · 4. Padding visualmente adecuado

---

## 1. Resumen ejecutivo

| # | Severidad | Problema | Ubicación |
|---|---|---|---|
| A1 | **Alta** | 4 overlays con **padding lateral = 0** (contenido flush a ambos bordes) | FIN-10 Anular gasto · NOT-02 Detalle · NOT-02 agregada · REP-07 Exportar |
| A2 | **Alta** | Fila de filtros **desborda** el ancho disponible (hijos suman más que el contenedor 1112 px) | Ingresos · Gastos · Movimientos financieros |
| B1 | **Media** | Tabs «Categorías de gasto / ingreso» **colapsan** en una sola línea corrida (labels demasiado largos vs. tabs de 260 px) | Categorías financieras |
| B2 | **Media** | 6 overlays con **vertical < 20** o **asimetría L/R** (aun con lateral correcto) | FIN-09 detalle · 662 · 664 · 687 · 695 · NOT-01 |
| C1 | Baja | Composición REP-01: tarjetas con cuerpo vacío (no es padding: es contenido ausente / altura estirada) | Centro de reportes |
| C2 | Baja | Paginación «1–50 de N · Anterior» percibida pegada (gap numérico real = 10 px; cosmético) | Ingresos · Movimientos |
| C3 | Info | Densidad funcional alta en REP-05 / FIN-01 (aceptada; el ancho se agotó por contenido, no por falta de insets) | Reportes · Finanzas |

Total de overlays/capas raíz revisadas: **23** (12 modales, 9 drawers, 2 paneles de actividad, 1 panel de accesibilidad) + **3 menús contextuales**. Solo 4 incurren en (1) `padding inexistente`; los demás están en (4) o, como máximo, en (2–3).

---

## 2. Criterio de referencia (Auth)

Medido directamente sobre las tarjetas Auth:

| Vista | Nodo | Tarjeta | Pad | Gap |
|---|---|---|---|---|
| Registro de cuenta | `304:14` | Formulario de registro 560×659 | 32/32/24/24 | 24 |
| Verificación de cuenta | `317:61` | Verificación de correo 560×468 | 32/32/24/24 | 16 |
| Inicio de sesión | `322:103` | Inicio de sesión 560×409 | 32/32/24/24 | 24 |
| Contraseña restablecida | `337:345` | Contraseña restablecida 560×300 | 32/32/24/24 | 24 |
| Auth empleado (todas) | `338:392`…`350:1158` | mismas tarjetas 560 px | 32/32/24/24 | 16–24 |

Solidez confirmada visualmente en 30/30 vistas Auth muestreadas (Admin + Empleado + estados de error): tarjeta centrada, contenido jamás al borde, helper alineado al texto del campo, CTA ancho completo, aviso contextual con icono y inset igual al texto de apoyo.

Los overlays que sí alcanzan el criterio: `Procesar pago` (24/24/20/20), `Venta registrada` (28/28/32/32), `Archivar producto` ×2 (28/24), `Cancelar venta` (24/24/18/18), `CAJ-04` (32/32/48/48), `Registrar ingreso/gasto` (24/24/20/20), `Editar/Registrar categoría` (40/28), `Editar producto` (32/32), `Detalle de venta`-lateral (24/20·L/R).

---

## 3. Hallazgos detallados

### A1 · Overlays sin padding lateral (padding inexistente) — 4 casos

Estructura común: **root con `pad = 0/0/T/B` y todos los hijos con `width` fijo igual al ancho del overlay** (no son `FILL`), por lo que avisos, tarjetas, dropdowns y filas de acciones tocan los bordes exactamente. Esto contradice Auth y el regla «Inset · Container = `Spacing/16`–`Spacing/24`».

| Vista | Overlay (nodo hijo) | Pad actual | Hijos | Evidencia visual |
|---|---|---|---|---|
| `ADM - Solo / Anular gasto` `745:18191` | `Modal · FIN-10 Anular gasto` (dentro de `Fondo`) | **0 / 0** / 18T / 16B | `Encabezado`, aviso «Acción no reversible», `Resumen del movimiento`, aviso verde `IMPACTO SOBRE CAJA`, `Dropdown · Motivo`, `Notas de justificación`, `Nota · Registro`, `Acciones` (todos w=640) | Aviso rojo, dropdown, textarea y botones «Volver/Confirmar anulación» a ambos filos; el modal se recorta contra el fondo |
| `ADM - Solo / Detalle de notificación` `751:19141` | `Drawer · NOT-02 Detalle de notificación` (dentro de `Fondo`) | **0 / 0** / 14T / 14B | `Encabezado`, `Entidad de origen`, `Mi negocio`, `Empleado que registró`, `Referencia documental`, `Creada/Leída/Resuelta/Descartada`, `Aviso · Resolución`, `Empuje`, `Acciones`, 2 TEXT de pie (todos w=700) | Tarjeta de entidad, filas kv y aviso inferior a ambos filos del drawer |
| `ADM - Solo / Detalle de notificación agregada` `753:19352` | `Drawer · NOT-02 Notificación agregada` (dentro de `Fondo`) | **0 / 0** / 14T / 14B | igual estructura, 5× «PROD-… · …» y kv (todos w=700) | 5 filas de entidades a ambos filos; pie con botones al borde |
| `ADM - Solo / Exportar reporte` `766:21925` | `Modal · REP-07 Exportar` (dentro de `Fondo`) | **0 / 0** / 16T / 16B | `Encabezado`, `RESUMEN DEL REPORTE`, `FORMATO`, `OPCIONES`, `INCLUIR DETALLE`, `Aviso · Límite`, `Acciones`, TEXT de pie (todos w=620) | Título y × al filo; todos los controles a ambos bordes; aviso de límite flush |

**Comparación con Auth:** ambos cajones quedan al mismo ras que un botón primario al borde de la pantalla — la violación más clara del criterio.

**Corrección recomendada (no aplicada):**
1. En los 4 overlays, `padLeft/Right = Spacing/24` (ligado a variable; `Spacing/32` si se quiere replicar Auth exacto).
2. Convertir los hijos de `width` fijo a `layoutSizingHorizontal = "FILL"` para que hereden el inset.
3. Subir `paddingTop/Bottom` a `Spacing/24` (o `Spacing/20` mínimo) y conservar `gap` actual.
4. Verificar que nada exceda el ancho resultante del overlay (640/700/620 − 48 px).

### A2 · Filas de filtro que desbordan el contenedor (padding inexistente anclado en el reparto) — 3 casos

`Contenido` = 1192 px · hijos con `pad 40/40` · fila concreta (`Filtros`, 1112 px, `gap 8 · HORIZONTAL`):

| Vista | Nodo | Hijos (anchos) | Suma | Disponible | Desborde |
|---|---|---|---|---|---|
| `Ingresos` `730:14617` | `Filtros` | Buscar 200 · Periodo 118 · Origen(seg) 310 · Método 166 · Categoría 172 · Limpiar 84 | 1050 | 1112 | nulo, pero sin aire (Limpiar al filo dcha.) |
| `Gastos` `734:15029` | `Filtros` | Buscar 185 · Periodo 118 · Vista(seg) 310 · Método 150 · Categoría 160 · Caja 130 · Limpiar 82 | **1135** | 1112 | **+23 px** (Caja recortado/Limpiar al borde) |
| `Movimientos financieros` `736:15801` | `Filtros` | Buscar 158 · Periodo 108 · Tipo(seg) 413 · Método 133 · Categoría 124 · Limpiar 74 · Estado 124 | **1134** | 1112 | **+22 px** (Estado recortado) |

**Comparación con Auth:** Auth no tiene filas de filtros, pero la economía de anchos sí: el DS distribuye con `MIN/CENTER` y reserva aire entre grupos; aquí el control derecho queda recortado o al filo, rompiendo el criterio de respiración.

**Corrección recomendada (no aplicada):** reducir búsqueda a ~150 px; cambiar el botón «Limpiar» a icono-button o al borde lógico tras el último dropdown; o permitir que la fila haga wrap en 2 líneas (o reducir el `segmented button` de Origen/Vista a 240 px). Objetivo: suma ≤ 1104 px manteniendo `gap = Spacing/8`.

### B1 · Tabs rotos en `Categorías financieras` (`735:32114`)

- Instancia `Tabs` (`I735:32539`, 2 tabs × 260 px, HORIZONTAL). El texto de las etiquetas mide ~48 chars a 14 px → no cabe; al renderizarse, ambos labels colapsan en una sola línea corrida («Categorías de gasto (8 activas, 2 arch.)Categorías de ingreso (3 activas, 1 arch.)») y el subrayado activo pierde su correspondencia visual con la opción.
- En contraposición, `SGFIDM/Tabs` secundaria label-only existe para este caso; las pestañas fueron rellenadas con el texto completo de NEGOCIO, no con la etiqueta corta.
- **Corrección recomendada:** acortar labels a «Gasto», «Ingreso» (o «Gasto · 8» / «Ingreso · 3»), o reemplazar por `SGFIDM/Segmented button` (Segments=2) cuyo `Label text` sí escala. Sin esto, no hay jerarquía legible entre las dos vistas.

### B2 · Overlays con padding insuficiente / inconsistente (lateral correcto pero vertical seco o asimétrico) — 6 casos

| Vista | Overlay | Pad real (L/R · T/B) | Problema |
|---|---|---|---|
| `FIN-09 · Detalle del movimiento` `743:17693` | `Drawer · FIN-09` | 24 / 24 · **18 / 16** | T/B estrechos para un panel master-detail de 1080 px; hiere el criterio Auth sin necesidad |
| `Comprobante de venta` `662:10354` | `Modal · POS-04` | 24 · **18 / 18** | vertical seco dentro de un modal denso de 2 columnas (preview + acciones) |
| `Detalle de venta` `664:11196` | `Drawer · Detalle de venta` | **24 / 20** (asim. L/R) | asimetría 24/20; coherente solo como decisión histórica |
| `Registrar devolución` `687:12046` | `Drawer · Registrar devolución` | **24 / 20** · 24 / **18** | asimetría L/R + bottom seco |
| `Reembolso` `695:12634` | `Modal · POS-10` | 24 · 18T / 18B | vertical seco |
| `Centro de notificaciones` `746:18849` | `Drawer · NOT-01` | 20 · **12 / 10** | el más seco de los laterales correctos; búsqueda y tarjetas rozan el top |

**Corrección recomendada (no aplicada):** unificar T/B a `Spacing/24` (o al menos `Spacing/20`) y L/R a `Spacing/24`; conservar asimetrías solo si son intencionales y documentadas.

### C1 · `Reportes` (`755:36098`) — tarjetas con cuerpo vacío

Las 4 tarjetas (REP-02/03/04/05) reservan una gran área interna sin contenido (solo «Destino: …» arriba y «Abrir reporte →» abajo). No es un problema de padding — el contenedor es correcto y aireado —, es **contenido ausente / altura estirada**. Reportado por honestidad del recorrido; no se toca en esta fase.

### C2 · Paginación — percepción «pegada»

En `Ingresos` (`730:14617`) y `Movimientos` (`736:15801`), «1–50 de 284 · Anterior» se percibe sin separación del grupo paginado. Cotas reales: `Summary` termina x=175 y `Páginas` inicia x=175 · `gap = 10` → técnicamente correcto; la percepción es por coincidencia exacta de borde. Opcional: subir `gap` a `Spacing/24`.

### C3 · Densidad funcional

`REP-05` (`764:20745`), `FIN-01` (`726:14720`) y `Reporte de caja` (`761:20328`): contenido con alta densidad pero insets suficientes; ningún control al borde. Se acepta como complejidad inherente al dato, no como defecto de padding. `FIN-06` (`738:16212`): nota de advertencia «No aportan…» queda a ~10 px del filo derecho del card derecho — observación menor a vigilar, no violación.

---

## 4. Overlays — tabla de medición completa

| Vista (nodo raíz) | Overlay | Medidas (L/R · T/B) | Verdict |
|---|---|---|---|
| Actividad reciente `413:23578` · vacío `420:17905` | `Panel · Actividad reciente` | 0 · 0 (excepción documentada; children con insets propios ~32) | 4 · correcto (excepción) |
| Archivar producto `520:4334` · dup. `563:24765` | `Modal · PROD-06` | 28 · 24 | 4 · adecuado |
| Editar producto `522:4478` | `Drawer · PROD-04` | **32 · 32** | 4 · adecuado (ref. alta) |
| Registrar categoría `526:4687` | `Drawer · PROD-05 Nueva` | **40 · 28** | 4 · adecuado (ref. alta) |
| Editar categoría `564:6649` | `Drawer · PROD-05 Editar` | **40 · 28** | 4 · adecuado (ref. alta) |
| Procesar pago `642:9666` | `Modal · POS-02` | 24 · 20 | 4 · adecuado |
| Venta registrada `644:26095` | `Modal · POS-03` | 28 · 32 | 4 · adecuado |
| Comprobante de venta `662:10354` | `Modal · POS-04` | 24 · **18** | 2 · insuficiente (vertical) |
| Detalle de venta `664:11196` | `Drawer · Detalle de venta` | **24 / 20 · 24 / 24** | 2–3 · inconsistente |
| Cancelar venta `677:11256` | `Modal · POS-07` | 24 · **18** | 2 · insuficiente (vertical) |
| Registrar devolución `687:12046` | `Drawer · Registrar devolución` | **24 / 20 · 24 / 18** | 2–3 · inconsistente |
| Reembolso `695:12634` | `Modal · POS-10` | 24 · 18 | 2 · insuficiente (vertical) |
| Registrar movimiento `710:13878` | `Modal · CAJ-04` | **32 · 48** | 4 · adecuado (ref. alta) |
| Registrar ingreso `741:16659` | `Drawer · FIN-07` | 24 · 20 | 4 · adecuado |
| Registrar gasto `742:712` | `Drawer · FIN-08` | 24 · 20 | 4 · adecuado |
| Detalle del movimiento `743:17693` | `Drawer · FIN-09` | 24 · **18 / 16** | 2 · insuficiente (vertical) |
| **Anular gasto `745:18191`** | **Modal · FIN-10** | **0 / 0 · 18 / 16** | **1 · padding inexistente** |
| Centro de notificaciones `746:18849` | `Drawer · NOT-01` | 20 · **12 / 10** | 2 · insuficiente (vertical) |
| **Detalle de notificación `751:19141`** | **Drawer · NOT-02** | **0 / 0 · 14 / 14** | **1 · padding inexistente** |
| **Notificación agregada `753:19352`** | **Drawer · NOT-02** | **0 / 0 · 14 / 14** | **1 · padding inexistente** |
| **Exportar reporte `766:21925`** | **Modal · REP-07** | **0 / 0 · 16 / 16** | **1 · padding inexistente** |

**Menús contextuales (3)** — `Productos - menú` (`473:19281`), `Categorías - menú` (`559:6374`), `Existencias generales - menú` (`581:7574`): ítems con icono+insets propios correctos; ancho 240 px; aire adecuado. **No afectados.**

---

## 5. Vistas conformes (recorridas y verificadas sin hallazgos)

- **Auth · Admin** (y −5104 → 5216, escalones de error): 30/30 muestreadas — adecuadas. Incluyen `330:249`, `349:737`, `347:656`, `328:219`, `320:87`, `327:184`, `347:571`, `349:717`, `320:135`, `324:137`, `347:486`, `349:657`, `349:684`, `349:757`, `349:684` y variantes Empleado.
- **Inicio / Bienvenida / Dashboards** (`y = 7110 … 15960`): 15/15 adecuadas (`385:955`, `400:19271`, `409:17037`, `412:16911`, `400:19349`, `400:19993`, `406:18518`, `400:20195`, `400:20420`, `415:347`, `417:4`, `413:22079`, `415:556`, `413:23578`, `420:17905`).
- **Productos** (`y = 18161 … 22681`): 19/19 adecuadas (`429:17845`, `489:18167`, `510:19110`, `512:3636`, `514:3764`, `515:3886`, `516:4008`, `517:19707`, `520:4334`, `522:4478`, `526:4687`, `534:6134`, `536:4780`, `564:6649`, `567:22893`, `437:2778`, `563:24765`).
- **Inventario** (`y = 24683 … 25893`): 8/8 adecuadas (`575:22137`, `585:23661`, `591:23333`, `600:8381`, `612:23650`, `617:24636`, `581:7574`).
- **POS** (`y = 28600`): 5/5 no-overlay adecuadas (`628:25676`, `650:26524` + modales/drawers en §4).
- **Caja** (`y = 30860`): 6/6 adecuadas (`700:13485`, `703:13297`, `709:13440`, `710:13878`, `712:14230`).
- **Finanzas** — vistas base: `FIN-01` adecuada (excepción densidad) · `FIN-02`/`03`/`05` con hallazgo A2 · `FIN-04` B1 · `FIN-06` adecuada · `FIN-09` B2.
- **Notificaciones** — `Preferencias` (`748:35409`) adecuada · `Centro` (`746:18849`) B2 · `Detalle`/`Agregada` A1.
- **Reportes** — `REP-02..06` adecuadas (excepción densidad e informe) · `REP-01` C1 · `REP-07` A1 · `REP-06` adecuada.
- **Estados de error / vacío / GUARDANDO** muestreados dentro de cada módulo: adecuados.

---

## 6. Propuesta de corrección priorizada (aprobada 17 nov 2026 · ejecutada en §7)

1. **A1** · 4 overlays: `padLeft/Right = Spacing/24` (ligado) + hijos a `FILL`; `paddingTop/Bottom = Spacing/24` (min 20). Esfuerzo bajo, riesgo bajo (verificar desbordes de botones en pie).
2. **A2** · Filas de filtros en `730/734/736`: reducir búsqueda a ~150 px y/o compactar el segmented; objetivo suma ≤ 1104 px con `gap = Spacing/8`.
3. **B1** · Acortar labels de tabs en `735:32114` o cambiar a `SGFIDM/Segmented button · Segments=2`.
4. **B2** · Unificar T/B ≥ `Spacing/20` y L/R = `Spacing/24` en los 6 overlays listados; eliminar asimetrías no intencionales.
5. **C1/C2** · (Opcional) contenido faltante en tarjetas REP-01; subir `gap` de paginación a `Spacing/24`.
6. Reverificación final: screenshot comparativo de las 8 vistas tocadas + re-auditoría económica (`0` frames con `pad ≠ variable` o `gap ≠ variable` en las páginas tocadas).

**Regla propuesta a fijar en el DS (spec):** *todo overlay (Modal/Drawer/Panel) raíz lleva `paddingLeft/Right ≥ Spacing/24` (o `Spacing/20` mínimo) ligado a variable; sus hijos son `FILL`; ningún control toca el filo lateral; la altura T/B respeta `Spacing/18` como mínimo funcional pero el estándar es `Spacing/24`.*

> **Restricción respetada:** la fase de inspección se ejecutó completa sin modificaciones; las correcciones se aplicaron solo tras aprobación explícita.

---

## 7. Ejecución del plan (17 nov 2026, con OK del usuario)

| Paso | Ejecutado | Resultado verificado |
|---|---|---|
| **A1** · 4 overlays (FIN-10 `745:18191`, NOT-02 `751:19141`, NOT-02b `753:19352`, REP-07 `766:21925`) | `paddingLeft/Right/Top/Bottom = Spacing/24` ligados + todos los hijos `layoutSizingHorizontal = FILL`; FIN-10 y REP-07 con `layoutSizingVertical = HUG` | FIN-10 h 575→601 · REP-07 h 838→854 · NOT-02 ambos conservan 1024 (Empuje absorbe). Capturas post-fix correctas: contenido respira a ambos lados, avisos/botones nunca al filo |
| **A2** · Filas de filtro desbordadas | `Ingresos`: búsqueda 200→170 · `Gastos`: búsqueda 185→150, Vista 310→270, Categoría 160→150 y Método 150→140 (tras detectar wrap de etiqueta a 150 px, se revirtió 150→160) · `Movimientos`: búsqueda 158→150, Tipo 413→330 | Sumas hijas: 1020 / 1050 / 1043 (+ gaps ≤ 48) — extremo derecho 1104–1101 ≤ 1112 ✓. Se detectó y corrigió una fuga real de 2 px en `Estado` |
| **B1** · Tabs `735:32114` | Etiquetas → «Gasto (8)» / «Ingreso (3)» vía prop `Label text#53409:36` | Tabs legibles; subrayado activo bajo pestaña correcta |
| **B2** · Normalización vertical/lateral | FIN-09 ×2 (743 · 745-fondo) T/B 18/16→20 · POS-04 · POS-07 · POS-10 T/B 18→20 · Detalle de venta L/R 24/20→24 (FILL ×11) · Registrar devolución L/R 24/20→24 + B 18→20 (FILL ×8) · NOT-01 ×3 (746 · 751 · 753) L/R 20→24, T/B 12/10→20 (FILL ×15) | Overlays normalizados; simétricos a ambos lados; composiciones intactas |
| **C1** · REP-01 tarjetas vacías | No aplicado (no es padding; requiere decisión de contenido) | Pendiente del usuario |
| **C2** · Gap de paginación | No aplicado (gap real 10 px, correcto; solo cosmético percibido) | Pendiente del usuario |
| **Re-barrido final** | `Library Component` 330/330 frames de producto ligados · `PWA/Wireframes` 1657/1657 | **0 frames sin variable** |

### Notas de ejecución
- Se mantuvo la política de **no editar instancias por dentro**: todos los cambios de hijos de overlay fueron `layoutSizing*` externos o bindings de variables sobre los frames de la vista.
- La altura extra de FIN-10 se resolvió con `HUG` (no se forzó altura fija nueva); los drawers NOT-02 conservaron 1024 px exactos (el `Empuje` absorbió los 20 px extra de T/B).
- Confirmado numéricamente: tras los RESIZE, `Movimientos` quedaba con `Estado` a x+w = 1114 > 1112 (2 px fuera) → corregido a 1104.
- Todos los screenshots post-fix fueron revisados (15 capturas + 4 de A1); el archivo conserva íntegro el contenido del usuario.
