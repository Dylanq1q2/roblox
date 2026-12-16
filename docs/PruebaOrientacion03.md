# Prueba de orientación en Studio · Alpha 0.3 (Pendiente)

**Estado:** Protocolo aprobado en `Dictamen · ENC-2026-12-15-01`, pendiente de ejecución manual en Roblox Studio sin ayudas ni guías verbales (tras cerrar los criterios pendientes de Alpha 0.2).

## Objetivo
Medir en sesión real de Studio (`survival.rbxlx`, primera persona en la isla, dificultad Normal, sin `Saltar` tutorial previo salvo cuando el protocolo indique probar sin pistas) si un jugador nuevo:
1. Encuentra comida por referencias visuales desde `Campamento` `(0, 12, 0)` sin instrucciones verbales externas.
2. Reconoce y regresa al claro central / punto de extracción (`d < 48`) desde un mirador alto usando hitos naturales del relieve (cono del volcán, costa y senderos).

## Condiciones de prueba
- Semillas fijas recomendadas: `42`, `7`, `99` (`Workspace.IslandSeed`).
- `Workspace.FastTest = false` para medir tiempos reales sin acortar ritmos, o anotar explícitamente si se usó `FastTest`.
- Registrar al menos 1 intento por semilla antes de proponer ajustes de vegetación, senderos o contraste visual en Alpha 0.3.

## Hoja de registro

| Semilla | Tiempo hasta primera fruta (s) | Fruta y zona encontrada | Tiempo de regreso desde mirador al claro (s) | Referencias usadas | Visibilidad en primera persona y bloqueos |
|---|---|---|---|---|---|
| `42` | _Pendiente_ | — | _Pendiente_ | — | — |
| `7` | _Pendiente_ | — | _Pendiente_ | — | — |
| `99` | _Pendiente_ | — | _Pendiente_ | — | — |

## Criterios de aceptación propuestos para Alpha 0.3
- **Comida sin guía verbal:** recoger y consumir la primera fruta antes de superar el 50 % de sed/hambre sin necesidad de pedir pistas externas.
- **Regreso desde mirador:** volver a la meseta central (`d < 48`) en menos de 90 s desde la ladera sur del volcán o la colina este sin perder orientación entre copas bajas o maleza.
- **Trazabilidad:** separar en los resultados qué mejoras visuales proceden de medición real en Studio de cualquier propuesta previa de `docs/Direccion03.md`.
