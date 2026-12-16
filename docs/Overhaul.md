# Alpha 0.3 · Registro técnico por fase

## 2 · Relieve y adaptación

Radio de referencia de 326 studs frente a 176. El campo continuo mezcla ruido, costa polar, caminos, cuenca y tres islotes. Una galería horizontal entra por el este de las montañas. La zona de partida reserva el volumen x y z entre −448 y 448, y vertical entre −32 y 160. No colocar terreno manual en esa región. El puerto está en z 568. El generador escribe 49 regiones de vóxeles de cuatro studs y publica MapProgress y TerrainMs. Se limpia su región al terminar. [Terrain de Roblox](https://create.roblox.com/docs/reference/engine/classes/Terrain).

Las pruebas verifican 100 semillas, conectividad cardinal de muestras en seco con desnivel máximo de 12 cada 16 studs, existencia de la cavidad, altura de volcán y claro. La colocación comprueba centro y esquinas. Pendiente comprobar superficies interpoladas, orientación, acceso real a la cueva, aguas y rendimiento en Studio. El muestreo no prueba navegación del avatar.

## 3 · Diferenciar ocho zonas y abrir el santuario cooperativo

El pantano ralentiza, la corrupción y la galería consumen cordura y el cráter daña. Al suroeste, activar I, II y III abre un alijo y reduce la hostilidad una sola vez. Un error la eleva. Hay alijos de costa y cueva, una cascada decorativa y un volcán humeante. Se prueban las zonas y la secuencia, quedan por jugar los recorridos y ajustar modelos y recompensas.

## 4 · Modelar copas, veleros y mercado del Puerto del Alba

Generadores Luau propios para palmas curvas, árboles de selva, toldos, fruta, barriles, veleros, faroles y señal del puerto. Colisión en suelos y mostradores. El puerto independiente incluye Scenery por ruta explícita comprobada en el XML. Faltan pruebas de cámara, colisiones y densidad y parte del catálogo de decoración.

## 5 · Transiciones de luz y once estados del cielo

La semilla selecciona cinco estados sin repetición por ronda. Lluvia y tormenta aceleran el colector. Viento resta energía al moverse, eclipse afecta cordura y erupción eleva hostilidad y sed en el volcán. Meteoritos deja cristal y Renacimiento restaura nodos. La niebla depende de la zona y hostilidad. Falta validar atmósfera y efectos en dispositivos y representar lluvia visible.

## 6 · Conectar lluvia, refugio, descanso y temperatura

La humedad acelera el enfriamiento nocturno. Un techo modera extremos. Descansar junto a fuego devuelve vida y cordura. La fatiga y la sed se anticipan en el HUD. Tasas propuestas en reposo de 0,14 de hambre y 0,20 de agua por segundo. El clima usa una carpeta de estructuras para no recorrer el bosque por jugador. Falta validar balance y mobiliario.

## 7 · Ampliar materiales, consumibles y recolección regional

Catálogo de 72 entradas con ID, origen, categoría, icono, uso y pila. Se prueba la distribución de materiales por 100 semillas antes del ajuste físico. Duraciones variables con comprobación temporal y de proximidad, rebrote de recursos no arbóreos y efectos de medicina y agua turbia. El equipo, la cocina, la parcela y los peces necesitan sus respectivos sistemas en las fases siguientes. Probar latencia de las pulsaciones en Studio.

## 8 · Equipar prendas, ampliar mochila y transferir pilas

Equipo abre un retrato del avatar, comparación de protección, siete ranuras, búsqueda y categorías. Usar equipa y pulsar la ranura devuelve la pieza. La mochila añade cinco espacios, el servidor impide retirarla con carga extra. Herramientas conservan desgaste, el suplemento de cesta gasta un uso al conseguirlo. Dar transfiere una unidad al compañero vivo más cercano a menos de diez studs. El retrato no representa aún las prendas fabricadas. Validar arrastre, filtros y mando en Studio.

## 9 · Conectar 43 recetas, diez estaciones y seis niveles

Recetas y Construir abren listas desplazables. Las flechas se conservan. Se fabrican lotes de una a cinco unidades en serie, comprobando personaje, estación a 16 studs, coste y capacidad al terminar cada unidad. Cada tecnología exige la anterior por materiales o estación. El grafo se comprueba desde las fuentes de los objetos. El nodo eléctrico da acceso a circuitos y baterías, no existe red automática de producción. Validar ritmo de recetas y estaciones en partida.

## 10 · Apoyos de construcción, refuerzo y cofres compartidos

Tejados sobre pared, ventana, puerta o pilar. Los pisos superiores se apoyan en tejados. No se permite quitar soportes con piezas encima ni desmontar un cofre con contenido. El cofre ofrece 20 huecos y transferencias unitarias. Añadidos cama, luz y refuerzo con piedra. Pendiente comprobar solapamientos, especialmente la vista previa y las escaleras. El mantenimiento necesita todavía desgaste ambiental.

## 11 · Cultivar calabazas y pescar en dos aguas

Parcela y semilla requieren riego o lluvia. El invernadero mantiene el riego. El abono acelera el crecimiento. Equipar caña y pulsar junto al poste del lago o de costa cuando pase de turquesa a dorado. Ventana de 1,8 s y tres especies para cocinar. Probar latencia y visibilidad del poste. Fauna ambiental, domesticación y registro permanente de capturas pendientes.

## 12 · Diez arquetipos, patrulla y cambio de fase del Guardián

El servidor avisa un segundo antes de aplicar el efecto. El Guardián gana alcance, rapidez y potencia al llegar a media vida. Los cuerpos combinan formas soldadas y varias especies comparten silueta. Se intenta [PathfindingService](https://create.roblox.com/docs/characters/pathfinding) ante desniveles u obstáculos con dos cálculos simultáneos como máximo. Validar rutas, alcance, colocación en costas variables y señales con cuatro jugadores. No todas las especies aparecen si el punto está sumergido.

## 13 · Hacer que la isla responda al uso de recursos

Después de once extracciones cada cuarta acción suma presión. Menos de cinco al cambiar el ciclo reduce seis puntos. Se conservan tala y replantación. Los cinco estados alteran color de la hierba, niebla, radio de percepción, previsión del próximo ciclo y recompensas. Desde Agresiva aparecen refuerzos nocturnos. Comprobar si el grupo de cuatro necesita otro umbral.

## 14 · Ecos locales de baja cordura

Con menos de 35 de cordura la cámara puede encontrar una silueta periférica de 1,8 s. La semilla y el jugador condicionan la aparición. Movimiento reducido suprime estos ecos y el contraste de estrés. Sin colisión, daño ni cambios de control. Audio de pasos y susurros pendiente de licencia.

## 15 · Indicadores de equipo, señales y reanimación en el lugar de caída

La última muerte deja un marcador si quedan aliados vivos. Un compañero a diez studs puede gastar un vendaje para devolver al jugador sin vidas de reserva. No se repone el inventario. Señalar con G, cruceta arriba o botón marca la posición cinco segundos. Verificar las carreras de muerte y reaparición de Roblox y dos intentos simultáneos de rescate.

## 16 · Tres muelles con grupos, privacidad y reglas seleccionables

Las tres colas comparten puerto y garantizan pertenencia única. En cooperativo, el líder elige máximo de dos a cuatro y puede introducir un código de seis cifras sin publicarlo. Vigilia inicia en 61 de hostilidad. Fácil, Normal y Difícil cambian vidas y daño. La salida individual ignora el aforo. El lobby social requiere configurar externamente la capacidad del lugar. El servidor local conserva una ronda a la vez. Comprobar reservas y fallos en una experiencia de prueba. Músicos, fauna y parte de la ambientación pendientes.

## 17 · Iconos de inventario y lectura visual tras la primera partida en Studio

En Play individual con FastTest, semilla 42, se comprobó el embarque mediante evento de cliente, recogida con prompts, cuerda, fogata, panel de mochila y retrato de Equipo. La generación de terreno indicó 814 ms en la primera ejecución. La prueba mostró iconos sin glifo y frondas redondeadas en exceso. Se sustituyeron por marcas de categoría y elipsoides. No se han completado todas las pantallas ni la revisión en móvil y mando.

## 18 · Registrar exploración, maestrías, rescates y misión semanal

Cada zona nueva da 10 XP una vez en el perfil y rescatar da 15 XP por partida, incluso en derrota. Cada cinco noches con una clase descuentan un segundo de recarga hasta cinco. Diez noches en una semana UTC desde lunes dan 60 monedas. El título responde a victoria, rescate o completar las zonas. Se mantiene la sesión local y el almacén experimental v1 mediante campos opcionales validados. Faltan prestigio, nuevas clases y mascotas, enciclopedia y pase.

## 19 · Mezcla local y motivos de sonido por estado

Audio agrupa interfaz, música y efectos. Ajustes alterna cada nivel en pasos de 25 %. Los motivos son provisionales y usan el timbre integrado. Ver docs/Recursos.md para las grabaciones pendientes. Sin validación auditiva.

## 20 · Detalle local y límites de coste

Tres niveles ajustan sombras, rayos, lluvia, luciérnagas, hasta 6/12/18 resaltados y 0/18/50 posibles matas sin colisión. Se reutilizan las piezas locales y dos emisores, con nuevas sondas solo al cambiar de celda de 16 studs o nivel. El HUD evita recalcular mochila y estadísticas en puerto. Generación cooperativa por regiones y navegación con presupuesto. Se difiere StreamingEnabled hasta verificar embarque, reanimación y baliza con clientes alejados. Medir en Studio y hardware móvil antes de fijar presupuesto.

## 21 · Guía de primeros pasos e invitación desde el puerto

La guía muestra siete pasos en la isla (recoger cualquier fruta inicial, comer, cuerda, fogata, pared, tejado y primer amanecer) con un marcador en metros sobre el recurso más cercano. Pulsar el objetivo cierra los subpaneles abiertos de la mochila y abre la receta correspondiente, con botones explícitos de acción (`🔨 HACER` / `🏗️ COLOCAR`), avisos de causa al fallar la colocación, iconos en barras y accesos rápidos, selectores claros de dificultad y modo en el embarque y un radio de puerto ampliado a 85 studs. Saltar oculta la guía durante el resto de la sesión. Al completar el primer refugio desde el segundo ciclo, el servidor entrega un Vendaje una sola vez por ronda (con reintento si la mochila está llena) y la guía queda oculta el resto de la sesión. En el lateral del puerto, Invitar usa `SocialService`; en Studio muestra «No disponible» y el envío real requiere una experiencia publicada de prueba con permiso.

Para que `Workspace` no aparezca vacío en modo edición, ambos proyectos Rojo incluyen `VistaPreviaPuerto` (`PlataformaPuerto`, `MostradorJugar`, `PlazaIzquierda`, `PlazaDerecha`) y `CentroIslaProcedural` en supervivencia, con `Spawn` en `(0, 3, 568)` mediante `<CoordinateFrame name="CFrame">` en `lobby.project.json` y `survival.project.json` (verificado en XML por `tests/place.py`). Al iniciar Play, `Dock` y `World` eliminan la vista previa, agrupan todo el puerto dentro de `Puerto del Alba` y colocan el cartel 3D `⛵ EMBARCADERO · JUGAR` sobre el Muelle 1. Verificado en Studio (`survival.rbxlx`, `FastTest = true`, `IslandSeed = 42`, un jugador por MCP): modo Edit con coordenadas exactas de `VistaPreviaPuerto` y `Spawn`, arranque en puerto (`Puerto del Alba`, `Invitar` mostrando «No disponible», selectores de dificultad/modo en `▶ JUGAR` e inicio inmediato en `Solo`), reaparición en isla (`Lives 3 -> 2`, `BillboardGui` de `Tutorial` con `ResetOnSpawn = false`, cero errores de Luau en consola), persistencia de `Saltar` en Ronda 2, regreso al puerto tras `Derrota` (`30` monedas) y compra del kit `Supply` (`20` monedas) con entrega de `Agua limpia` + `Vendaje` al embarcar en Ronda 2 y reinicio limpio de atributos (`HeldSlot = 1`, `MadeWall = false`). En simulador de dispositivo (`iPhone 17 Pro` horizontal, `750×381`), el HUD de la isla se lee sin recortes, y el panel compacto del puerto queda por encima del joystick en reposo. Quedan pendientes el recorrido manual sin ayudas de 5 noches hasta `Guardián` + `Baliza` con victoria, 4 clientes simultáneos, hardware físico de mando y las pruebas en experiencia publicada (`SocialService`, `TeleportService`, `DataStoreService`).

## 22 · Aspectos de explorador, primera persona con manos visibles y taller de dos columnas

`Outfits` y `Appearance` aplican al personaje un cuerpo R15 *blocky* limpio (`Guardabosques`, `Rastreador`, `Socorrista` y `Náufrago`) con chaleco, botas, pelo, sombrero opcional y mochila 3D con saco enrollado y farol luminoso en ambos lugares (`lobby` y `survival`). En el puerto se vincula automáticamente a la clase elegida (`Según clase`) o puede seleccionarse manualmente; en la isla (`FirstPerson`) la cámara pasa a `LockFirstPerson` ocultando localmente el traje exterior mientras muestra brazos en primera persona y el objeto 3D en mano (`HandItems`, visible también en la mano derecha de los compañeros). El golpeo en 1.ª y 3.ª persona se anima junto con recolección y consumo, usando `AnimationConstraint.Transform` en `RunService.PreSimulation` (con respaldo `Motor6D.Transform`).

La ventana de mochila y fabricación (`544 × 320`, `Modal = true`) se divide en dos columnas con cuadrícula visual a la izquierda y `Workshop` a la derecha (`⭐ Listo` con recetas disponibles primero, `⚒️ Objetos`, `🏗️ Base`, tarjeta de detalle y botón único `🔨 FABRICAR` / `🏗️ CONSTRUIR`). Elegir una construcción cierra la ventana y abre un modo 3D dedicado en primera persona con holograma y barra `✅ Colocar`, `🔄 Girar · R` y `× Cancelar`. Verificado con `VALIDAR.ps1` (`luau-analyze`, `luau-compile`, las 23 pruebas `tests/*.luau` incluidas `firstSteps.luau`, `handItems.luau`, `outfits.luau`, `interface.luau` y `prototype.luau`, `rojo build` y `tests/place.py`) y en Playtest individual en Studio por MCP (`survival.rbxlx`, `FastTest = true`, `IslandSeed = 42`): traje `Guardabosques` (`WildlandsOutfit`), ciclo de `Outfit` (`Auto`/`Guardabosques`/`Rastreador`/`Socorrista`/`Náufrago`) y de `Role`, isla (`Workspace.Isla`), `LockFirstPerson`, `FirstPersonHands`, `HandItems` (`Coco` y `Madera` visibles y limpios en `HeldSlot` vacío) con ocultación local de `WildlandsOutfit`, combate (`Esquiva` `Q` `-25` energía con impulso en cliente, `Bloqueo` `R` tras recarga, `Puños` `F`), recolección (`Coco`, `Fibra`, `Madera`), consumo de `Coco`, `MOCHILA Y TALLER` (`544 × 320`, `Modal = true`), fabricación de `Cuerda`, movimiento de ranuras, retrato de `Equipo` (`ViewportFrame` + 7 ranuras) y construcción 3D (vista previa roja con `«⚠️ Busca terreno llano y libre»` en playa inclinada, vista previa activa en terreno llano, rotación `R`, colocación de `Pared` en `Structures`, bloqueo por solapamiento y desmontaje `X` de 2 s sin devolución) sin errores de Luau en consola, además de lectura limpia del HUD en isla con `iPhone 17 Pro` horizontal (`750×381`). Faltan pruebas con 4 clientes simultáneos (`AllyHeldProp`, contención de recursos, bloqueo del 5.º jugador, relevo de líder, reanimación cooperativa con `Vendaje`), hardware físico de mando (`R2/L1/R1/Y/X/B/L3/DPad`), recorrido manual sin ayudas de 5 noches hasta `Guardián` y `Baliza` con victoria y gestos del joystick en móvil físico.
