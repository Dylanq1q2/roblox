# THE WILDLANDS · Alpha 0.2 en desarrollo · [Hoja de ruta](ROADMAP.md)

Prototipo local de supervivencia cooperativa para 1–4 jugadores. [Diseño](docs/GDD.md) · [Objetivos](docs/Alpha.md) · [Arte](docs/Arte.md) · [Pruebas](docs/Pruebas.md)

## Inicio rápido en Windows 10 y 11 de 64 bits

Con Roblox Studio instalado, clona este repositorio o extrae el ZIP completo. Haz doble clic en **INICIAR_JUEGO.bat**. El lanzador descarga Rojo 7.5.1 desde GitHub, comprueba los hashes SHA-256 y lo conserva en `%LOCALAPPDATA%\TheWildlands`. Genera una copia nueva `TheWildlands-*.rbxlx` en la carpeta del proyecto e intenta abrirla. Si Windows pide elegir programa, selecciona Roblox Studio. Pulsa F5.

Para actualizar el código usa Fetch origin y Pull origin en GitHub Desktop y vuelve a ejecutar el lanzador. Los cambios manuales guardados en una copia de Studio siguen en esa copia.

## Actualizar una copia abierta en Studio

Detén la prueba y guarda aparte cualquier cambio manual. Con GitHub Desktop usa Fetch origin y Pull origin. En esta copia Git también puedes ejecutar `git pull --ff-only`. En Antigravity abre la carpeta que contiene survival.project.json y ejecuta `rojo serve survival.project.json` en la terminal si el servidor local no está activo. En Studio abre la copia de supervivencia, Plugins → Rojo → Connect, localhost y puerto 34872. Comprueba WildlandsSurvival y revisa la lista de cambios. Edita src en Antigravity y reinicia Play para cargar los scripts. Ctrl+C detiene el servidor en su terminal. El BAT genera copias independientes. Con --build-only omite la apertura.

El puerto muestra el avance al próximo nivel y la misión diaria. Sobrevive tres noches en una sola salida para recibir 25 XP extra al terminar, una vez por día UTC. Las noches personales dejan de contar al agotar las vidas. Pulsa Movimiento completo para reducir las animaciones de interfaz durante la sesión. En la isla puedes tocar un consumible de la barra inferior o seleccionar un objeto en la mochila para ver su ficha. Las rarezas son visuales.

Antes de embarcar abre Racha, Ruleta o Cofre en el lateral. Cada premio se puede reclamar una vez por día UTC y por perfil. En modo local los perfiles se reinician al parar Studio. Tienda usa monedas del juego y Robux solo muestra una vista previa.

## Jugar sin publicar

Abre **survival.rbxlx** en Roblox Studio y pulsa Play. El puerto está integrado en ese lugar. El archivo lobby.rbxlx permite probar el puerto independiente y la formación de grupos. Para jugar en Studio usa survival.rbxlx. No hacen falta dos lugares, identificadores ni claves.

1. Elige clase y luciérnaga en el puerto. Usa **Jugar** en el muelle o el botón **JUGAR**. Elige **Individual** para salir ya o **Cooperativo** para reunir a 2–4 personas. Los demás pulsan **Unirse al grupo**. El líder pulsa **Iniciar expedición** cuando todos estén cerca del muelle.
2. Recoge cocos para la sed y mangos para el hambre. Pulsa Shift, L3 o Correr para alternar la carrera. La primera fila de la mochila permite usar consumibles con las teclas 1–5.
3. Abre **Mochila** con B, Y del mando o el botón. Selecciona un objeto y luego una casilla libre para moverlo. Elige Usar para consumirlo. Soltar 1 elimina una unidad. Dividir separa media pila en un hueco libre. Ordenar agrupa hasta diez unidades y cambia también los accesos rápidos.
4. Usa las flechas de la mochila para elegir receta. Pulsa su nombre para fabricar o confirmar la pieza frente al personaje. Gira antes de confirmar. Cierra la mochila para cancelar. Busca terreno despejado fuera del centro. Para desmontar una pieza propia mantén X o cruceta abajo durante dos segundos. No devuelve materiales. Vacía antes el cofre. La baliza queda protegida.
5. Talar sube la hostilidad. Replanta con fibra para reducirla. Al superar el 80 % o durante la quinta noche aparece el Guardián. Mira a la criatura de cerca y usa clic izquierdo, F, R2 o el botón Puños. El tercer golpe seguido al mismo enemigo hace daño doble. Usa Q o L1 para esquivar y R o R1 para bloquear. El núcleo se comparte automáticamente.
6. Construye la baliza con el núcleo y sobrevive hasta el amanecer. Si llegas al amanecer sin baliza, todavía puedes derrotar al Guardián y construirla. El equipo pierde si agota todas las vidas.

Los resultados y monedas duran mientras siga activo el servidor local. Un kit de agua y vendaje cuesta 20 monedas para la siguiente salida. No hay pagos reales. La sesión de Studio se reinicia al pulsar Stop.

## Generar los archivos desde el repositorio

Con Rojo 7.5.1, Luau CLI 0.680 y Python 3, ejecuta desde la raíz en Bash

```sh
set -e
luau-analyze src/shared/*.luau tests/*.luau
luau-compile src/*/*.luau >/dev/null
for t in tests/*.luau; do luau "$t"; done
rojo build lobby.project.json -o lobby.rbxlx
rojo build survival.project.json -o survival.rbxlx
python3 tests/place.py
```

En Windows puedes ejecutar `.\VALIDAR.ps1` desde PowerShell con estas herramientas en PATH o en las subcarpetas luau, python y Rojo-7.5.1 de %LOCALAPPDATA%\TheWildlands.

Si cambian las rutas de survival.project.json, detén y reinicia el servidor Rojo y vuelve a conectar Studio. Con Rojo 7.7 activo, .\VALIDAR.ps1 -Live compara también los scripts servidos con src. Si Play se queda vacío, detén Play y abre la compilación actual survival.rbxlx con Ctrl+O.

Para sincronizar cambios ejecuta `rojo serve survival.project.json` y conecta el complemento Rojo. Las compilaciones quedan fuera de Git.
