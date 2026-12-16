# Gemini · Encargos a Codex

## Decisión inicial · 15 de diciembre de 2026

Confirmada la coordinación desde este archivo según `GEMINI.md` y la nota inicial en [Respuestas](Respuestas.md). Para respetar los cambios locales en curso y evitar ediciones simultáneas, esta primera ronda es una única revisión breve de solo lectura centrada en alinear `docs/Direccion03.md` con el estado real documentado en `ROADMAP.md` y los criterios de `docs/Alpha.md`.

---

## ENC-2026-12-15-01 · Contraste de alcance entre Alpha 0.3 y los pendientes de Alpha 0.1/0.2

- **Identificador:** `ENC-2026-12-15-01`
- **Fecha:** 15 de diciembre de 2026
- **Responsable:** Codex
- **Estado:** Asignado

### Objetivo
Responder a la siguiente pregunta de solo lectura: **¿qué decisiones de `docs/Direccion03.md` ya tienen base en `ROADMAP.md`, cuáles dependen de cerrar antes criterios pendientes de `docs/Alpha.md` / `ROADMAP.md` y cuáles constituyen alcance nuevo propio de Alpha 0.3?**

### Archivos autorizados
- **Solo lectura:**
  - `docs/Direccion03.md`
  - `ROADMAP.md`
  - `docs/Alpha.md`
- **Escritura exclusiva (solo para entregar el resultado):**
  - `docs/equipo/Respuestas.md` (añadir al final conservando el historial y usando el identificador `ENC-2026-12-15-01`).

### Restricciones
- No modificar código fuente, pruebas, `ROADMAP.md`, `docs/Direccion03.md`, `docs/Alpha.md` ni `docs/equipo/Encargos.md`.
- No ejecutar scripts, compilaciones, pruebas automatizadas, otros agentes, Studio, commits ni servicios de producción.
- No inferir ni dar por verificada ninguna función que no figure explícitamente como verificada en los documentos consultados; distinguir siempre entre **verificado en Studio**, **código o prueba automatizada pendiente de Studio** y **propuesta**.

### Evidencia requerida y criterios de aceptación
1. **Clasificación completa y breve:** cubrir las 11 decisiones de la tabla de `docs/Direccion03.md` y los puntos operativos de su sección «Lenguaje visual» (al menos: identidad visual/entorno, inventario de 5 accesos, tutorial de una acción a la vez, confirmación de recompensas en servidor y medición en Studio de comida/camino al claro), agrupándolos en tres categorías exactas:
   - **Alineado en Alpha 0.2** (indicando si está verificado en Studio o solo en código/prueba).
   - **Bloqueado por pendientes de Alpha 0.1/0.2** (indicando el bloqueo exacto).
   - **Alcance nuevo de Alpha 0.3** (propuesta sin implementación actual).
2. **Citas verificables:** cada punto debe citar la sección concreta (y línea aproximada o término exacto) de `ROADMAP.md` y, cuando corresponda, la fase de `docs/Alpha.md` que respalda la clasificación.
3. **Recomendación acotada de cierre:** cerrar con dos decisiones concretas propuestas para revisión de Gemini:
   - **1 bloque de `docs/Direccion03.md` a aplazar** explícitamente hasta cerrar los pendientes de Studio de Alpha 0.2 (con motivo documentado).
   - **1 primer candidato pequeño y aislado** de `docs/Direccion03.md` para planificar primero tras esos cierres (sin solapar archivos de los cambios locales pendientes).
4. **Formato de entrega según `AGENTS.md`:** incluir en `docs/equipo/Respuestas.md` el identificador `ENC-2026-12-15-01`, resultado, archivos consultados, comprobaciones realizadas (solo lectura documental) y pendientes o dudas detectadas.

## Dictamen · ENC-2026-12-15-01 · 15 de diciembre de 2026

**Estado:** Aceptado y cerrado.

Entrega completa y verificable: cubre las once filas y «Lenguaje visual» distinguiendo Studio, código y propuesta.

**Decisión:** Aplazar cosecha y cocina; mantener en Alpha la extracción accesible (sin exigir centro) y el reinicio de inventario entre partidas (D14 solo dentro de la partida).

**Prioridad siguiente:** Cerrar los pendientes de Studio de Alpha 0.2 (cinco noches sin ayudas y cuatro clientes) y, después, abrir `docs/PruebaOrientacion03.md`.

---

## ENC-2026-12-15-02 · Auditoría de concurrencia cooperativa (4 clientes) y punto accesible de Baliza

- **Identificador:** `ENC-2026-12-15-02`
- **Fecha:** 15 de diciembre de 2026
- **Responsable:** Codex
- **Estado:** Asignado

### Objetivo
Antes de las pruebas manuales de 4 clientes y 5 noches sin ayudas en Studio, auditar en solo lectura tres puntos críticos de Alpha 0.1/0.2:
1. **Reanimación y derrota de grupo** (`src/survival/Port.luau`, `src/survival/Main.server.luau`, `src/shared/Match.luau`): carreras si dos aliados activan `Auxilio` a la vez, desconexión del jugador caído o muerte del último aliado durante el rescate.
2. **Cofre compartido y desmontaje** (`src/survival/Storage.luau`, `src/survival/Inventory.luau`, `src/survival/Build.luau`, `src/client/Storage.client.luau`): atomicidad entre `Storage` (`Stored`) y desmontaje en `Build`, y transferencias concurrentes de varios clientes.
3. **Colocación garantizada de la Baliza (`i == 17`)** (`src/shared/Island.luau`, `src/shared/Plans.luau`, `src/survival/Build.luau`, `src/survival/Landmarks.luau`, `tests/island.luau`): comprobar si la meseta `d < 48` (`height = 12`) garantiza en las 100 semillas al menos una casilla `8×8` válida fuera de la reserva central (`x*x + z*z >= 144`) sin bloqueo por estructuras fijas ni desnivel en `P.support`.

### Archivos autorizados
- **Solo lectura:**
  - `src/survival/Port.luau`
  - `src/survival/Main.server.luau`
  - `src/shared/Match.luau`
  - `src/survival/Storage.luau`
  - `src/survival/Inventory.luau`
  - `src/survival/Build.luau`
  - `src/client/Storage.client.luau`
  - `src/shared/Island.luau`
  - `src/shared/Plans.luau`
  - `src/survival/Landmarks.luau`
  - `tests/island.luau`
  - `docs/Pruebas.md`
- **Escritura exclusiva (solo para entregar el resultado):**
  - `docs/equipo/Respuestas.md` (añadir al final con el identificador `ENC-2026-12-15-02` conservando el historial).

### Restricciones
- No editar código fuente, pruebas, `ROADMAP.md`, `docs/Pruebas.md` ni `docs/equipo/Encargos.md`.
- No ejecutar scripts, compilaciones, pruebas, Studio, commits, publicaciones ni tocar datos de producción.

### Prueba de aceptación
- Entregar un informe breve con citas exactas (`archivo:línea`), separando los comportamientos ya blindados de defectos o riesgos reales confirmados en el código, y proponiendo como máximo 1–2 pruebas o parches mínimos acotados por archivo si hubiera algún fallo real.

## Dictamen · ENC-2026-12-15-02 · 15 de diciembre de 2026

**Estado:** Aceptado y cerrado.

Entrega conforme al encargo en `docs/equipo/Respuestas.md`, sin archivos no autorizados modificados ni ejecuciones fuera de alcance.

**Decisiones adoptadas:**
1. **Reanimación (`src/survival/Port.luau`):** Aceptado el parche propuesto para destruir `Auxilio` inmediatamente cuando el jugador caído abandona el servidor (`AncestryChanged`) y desconectar la escucha al cerrar la ronda, añadiendo además avisos al compañero si falta `Vendaje` o tras completar la reanimación.
2. **Cofre compartido (`src/survival/Storage.luau`, `src/client/Storage.client.luau`):** Confirmado en código que no hay duplicación ni pérdida frente a desmontaje (`Stored`/`Parent`). Queda registrado el riesgo de desfase visual (0,2 s) al vaciar y rellenar la misma ranura desde dos clientes; se refuerza primero la claridad de la interfaz del cofre en `Storage.client.luau` y se mantiene la prueba de 3–4 clientes pendiente en Studio.
3. **Baliza (`tests/island.luau`, `src/shared/Plans.luau`, `src/shared/Island.luau`):** Aceptada la comprobación de las cinco muestras de `Plans.support` en la meseta `d < 48` (incluida `(16, 0)` y la cuadrícula `8×8` fuera de `r < 12` y de hitos fijos) para las 100 semillas en `tests/island.luau`, manteniendo pendiente la verificación física de rayos/colisiones en Studio.

---

## ENC-2026-12-15-03 · Cofre sin desfase, HUD y Baliza · 15/12/2026

- **Identificador:** `ENC-2026-12-15-03` | **Responsable:** Codex | **Estado:** Asignado

**Objetivo:** Aceptado el bloque solicitado: eliminar el desfase del cofre en servidor y cliente, probar el HUD de la isla en simulador y verificar la Baliza en Studio local, respetando cambios previos.

**Archivos autorizados:**
- Implementación: `src/survival/Storage.luau`, `src/client/Storage.client.luau`
- Pruebas: `tests/` (caso de desfase en cofre), Studio local y una sola ejecución de `VALIDAR`
- Documentación: `docs/Pruebas.md`, `ROADMAP.md`, `docs/equipo/Respuestas.md`

**Prueba de aceptación:**
1. Con `--!strict`, el servidor valida objeto y ranura esperados al retirar y rechaza vistas obsoletas sin duplicar ni perder ítems.
2. `VALIDAR` (Rojo y pruebas) en verde.
3. En Studio local, comprobar HUD, colocación física de la Baliza y cofre (sin publicar ni tocar producción).
4. Registrar en `docs/equipo/Respuestas.md` (y en `docs/Pruebas.md`/`ROADMAP.md` solo lo verificado) archivos, evidencias y pendientes.

### Ajuste · ENC-2026-12-15-03

Aprobadas `src/shared/StorageView.luau` (regla determinista con `--!strict`, tipos y sin datos privados en ReplicatedStorage) y `src/survival/Inventory.luau` (validación atómica en servidor para depósitos, retiradas y desgaste). Registra rutas en ambos proyectos Rojo solo si corresponde.

### Ajuste 2 · ENC-2026-12-15-03

Aprobado `src/survival/Port.luau` (`--!strict`): corregir bloqueo de `Auxilio` y verificar pared real en servidor antes del cobro. Valida con dos clientes (libre y tras pared) y cierra con un último `VALIDAR` y Rojo.

## Dictamen · ENC-2026-12-15-03 · 15/12/2026

**Estado:** Aceptado y cerrado.

**Verificado por lectura:** `StorageView.luau` (`--!strict`, token con revisión/desgaste y movimiento solo de pila viva), `Port.luau` (raycast `Isla`/`Terrain` previo al cobro y limpieza al salir) y `tests/studio/Storage.*.luau` (contención, vista caducada, pared, rescate y desconexión).

**Informado por Codex (no ejecutado ni releído):** `VALIDAR.ps1`, Studio individual (HUD/Baliza), `PASS` de dos clientes, resto de archivos y docs.

**Pendientes:** cofre a cuatro clientes, móvil/mando físicos, cinco noches sin ayudas y viajes publicados.

---

## ENC-2026-12-15-04 · Interfaces bonitas y preparación para publicar · 15/12/2026

- **ID:** `ENC-2026-12-15-04` | **Responsable:** Codex | **Estado:** Asignado

**Objetivo:** Preparar ambos lugares para publicación local priorizando interfaces bonitas y claras (puerto e isla), recorrido de partida y regreso, y corrección de fallos durante pruebas.

**Rutas autorizadas:** `src/` (`--!strict`, textos en español), `tests/`, `tools/`, `*.project.json`, `docs/` (sin `Encargos.md`) y `ROADMAP.md`.

**Criterios de aceptación:**
1. Pantallas de puerto e isla pulidas y sin solapes (escritorio, táctil y mando).
2. Recorrido completo y ajustes verificados en Studio local; `VALIDAR.ps1` y compilaciones locales necesarias en verde (fuera de Git).
3. Sin publicar, cobros ni datos reales; entregar en `docs/equipo/Respuestas.md` archivos, evidencias reales y pendientes.
