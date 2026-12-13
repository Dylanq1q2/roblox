# THE WILDLANDS

Supervivencia cooperativa para 1–4 jugadores en Roblox. La isla reacciona al uso de sus recursos.

[Diseño completo](docs/GDD.md) · [Objetivos de Alpha 0.1](docs/Alpha.md) · [Arte e interfaz](docs/Arte.md) · [Guía de desarrollo](AGENTS.md)

## Estado de desarrollo

Fase 2. Supervivencia genera una isla plana con playa, bosque tropical, pantano y océano. El servidor mantiene el ciclo de cinco noches y permite recoger nueve recursos. El lobby sigue siendo una plataforma independiente. La hostilidad aún no responde a las acciones y faltan el inventario completo, el guardado y el teletransporte.

## Probar la base

Desde la raíz, con Rojo 7.5.1 y Luau CLI 0.680 en el PATH, ejecuta

```sh
luau tests/rules.luau
luau tests/island.luau
rojo build lobby.project.json -o lobby.rbxlx
rojo build survival.project.json -o survival.rbxlx
```

Abre cada archivo generado en Roblox Studio y pulsa Play. En Explorer selecciona Workspace y revisa sus atributos. En el lobby debe aparecer PartyCapacity = 4. En supervivencia deben avanzar Cycle, Phase y SecondsLeft. El reloj comienza al iniciar el servidor. A los 150 segundos empieza el atardecer y a los 165 la noche. Tras 1200 segundos se detiene sin otorgar una victoria automática.

Para sincronizar cambios ejecuta `rojo serve survival.project.json` o `rojo serve lobby.project.json` y conecta el complemento Rojo al lugar correspondiente. Estos prototipos no requieren claves ni acceso a servicios de producción.

## Reproducir una isla en Studio

Durante Play, copia el atributo IslandSeed de Workspace. Detén la simulación y añade ese atributo de tipo Number a Workspace antes de iniciar otra partida. Usa un entero entre 1 y 2147483646. Elimina el atributo para volver a la selección aleatoria.

Desde el claro central camina hasta la arena y busca el suelo de barro con hongos luminosos. Acércate a un recurso y mantén pulsado Recoger. Comprueba en Players → tu jugador → Recursos que el contador aumenta. Los contadores se pierden al salir. En una prueba con cuatro clientes, intenta recoger el mismo recurso simultáneamente y comprueba que solo uno lo recibe.
