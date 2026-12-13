# 🌴 THE WILDLANDS

**Género:** Survival cooperativo, aventura, terror y roguelite.  
**Plataforma:** Roblox (PC, móvil y consola).  
**Jugadores:** 1-4 por partida.  
**Estética:** Low Poly estilizado, iluminación cinematográfica y naturaleza dinámica.

> La isla está viva. Cada noche aprende de ti. Cada amanecer es una oportunidad para escapar.

---

**Estado** · Diseño propuesto. La sección 16 define el alcance de Alpha 0.1. Ver [criterios de aceptación](Alpha.md) y [dirección visual](Arte.md). Los precios y porcentajes son provisionales.

# 1. Lobby principal

El lobby sería un puerto tropical con barcos, comerciantes, jugadores y una isla misteriosa visible en el horizonte.

Un espacio social donde puedas enseñar tus logros y personalizar tu personaje.

### Zonas del lobby

| Zona | Función |
|---|---|
| 🚤 Puerto | Crear o buscar partidas |
| 🏪 Mercado | Comprar objetos y mejoras |
| 🎒 Campamento | Configurar equipamiento inicial |
| 🧬 Laboratorio | Desbloquear habilidades |
| 🐾 Santuario | Gestionar mascotas |
| 🏆 Monumento | Rankings mundiales |
| 📜 Tablón | Misiones diarias y semanales |
| 🔥 Fogata | Zona social |
| 🎁 Almacén | Reclamar recompensas |

### Creación de partidas

El líder del grupo podrá configurar:

- Individual.
- Dúo.
- Trío.
- Escuadrón de cuatro.
- Partida pública.
- Solo amigos.
- Partida privada mediante código.
- Dificultad.
- Modo de juego.

Los jugadores podrán preparar su equipamiento mientras esperan al resto.

---

# 2. Sistema de dificultad

| Característica | Fácil | Normal | Difícil | Pesadilla |
|---|---:|---:|---:|---:|
| Vida enemiga | 75% | 100% | 150% | 220% |
| Daño enemigo | 60% | 100% | 140% | 200% |
| Recursos | 150% | 100% | 85% | 65% |
| Consumo de hambre | 70% | 100% | 125% | 150% |
| Recompensas | ×0,75 | ×1 | ×1,75 | ×3 |
| Reanimaciones por jugador | 5 | 3 | 2 | 1 |

La dificultad Pesadilla se desbloquearía al completar una partida en Difícil.

Además, los enemigos escalarían según la cantidad de jugadores para evitar que jugar entre cuatro resulte demasiado fácil.

---

# 3. Bucle principal de juego

```mermaid
flowchart TD
    A[Lobby] --> B[Preparar equipamiento]
    B --> C[Generación de la isla]
    C --> D[Explorar y recolectar]
    D --> E[Construir y mejorar]
    E --> F[Sobrevivir a la noche]
    F --> G{¿Sobreviviste?}
    G -->|Sí| H[Recompensas y evolución de la isla]
    H --> D
    G -->|No| I[Resultados y experiencia]
    I --> A
    H --> J[Escapar de la isla]
    J --> I
```

### Duración propuesta

- Día: 150 segundos.
- Atardecer: 15 segundos.
- Noche: 75 segundos.
- Ciclo completo: 4 minutos.
- Primera posibilidad de escapar: noche 5.
- Final principal: noche 10.
- Modo infinito después del final.

Así una partida puede durar 20 minutos, 40 minutos o varias horas dependiendo del jugador.

---

# 4. La isla está viva

Esta sería nuestra principal característica diferenciadora.

La isla tendrá un sistema de **hostilidad del 0 al 100%**, que reaccionará al comportamiento de los jugadores.

| Acción | Consecuencia |
|---|---|
| Talar demasiados árboles | Aumenta la hostilidad |
| Destruir estructuras antiguas | Despierta criaturas |
| Permanecer demasiado tiempo en una zona | Aparecen amenazas |
| Explorar ruinas | Desbloquea acontecimientos |
| Replantar vegetación | Reduce la hostilidad |
| Restaurar santuarios | Mejora las condiciones de la isla |

### Evolución de la hostilidad

- 🟢 **0-20% — Tranquila.** Naturaleza pacífica.
- 🟡 **21-40% — Inquieta.** Sonidos extraños y criaturas observando.
- 🟠 **41-60% — Agresiva.** Transformaciones del terreno.
- 🔴 **61-80% — Corrupta.** Enemigos especiales y vegetación hostil.
- 🟣 **81-100% — Despertar.** Aparición del guardián de la isla.

Cuanto mayor sea la hostilidad, mejores serán las recompensas disponibles. El jugador decidirá cuánto quiere arriesgar.

---

# 5. Generación procedural

Cada partida utilizará una semilla diferente.

| Bioma | Recursos | Peligrosidad |
|---|---|---|
| Playa | Coco, madera, restos | ★ |
| Bosque tropical | Madera, frutas, fibras | ★★ |
| Pantano | Hongos, plantas especiales | ★★★ |
| Montañas | Minerales y cristales | ★★★ |
| Cuevas | Recursos raros | ★★★★ |
| Volcán | Obsidiana y minerales únicos | ★★★★★ |
| Bosque corrupto | Esencias y mutaciones | ★★★★★ |
| Ruinas ancestrales | Reliquias legendarias | ★★★★★ |

También aparecerán estructuras aleatorias.

- Aviones accidentados.
- Laboratorios abandonados.
- Barcos hundidos.
- Templos.
- Campamentos antiguos.
- Búnkeres.
- Pueblos abandonados.
- Portales misteriosos.

---

# 6. Supervivencia

### Estadísticas del personaje

| Estadística | Inicial |
|---|---:|
| ❤️ Salud | 100 |
| 🍗 Hambre | 100 |
| 💧 Hidratación | 100 |
| ⚡ Energía | 100 |
| 🧠 Cordura | 100 |
| 🛡️ Armadura | 0 |

La cordura sería especialmente interesante para introducir terror psicológico.

Cuando disminuya, el jugador podría experimentar:

- Siluetas entre los árboles.
- Sonidos de pasos inexistentes.
- Susurros.
- Falsas criaturas.
- Alteraciones visuales.
- Apariciones de compañeros que no están ahí.

Cada jugador podría experimentar alucinaciones diferentes.

---

# 7. Inventario y rarezas

### Inventario inicial

- 5 espacios de acceso rápido.
- 15 espacios de mochila.
- 4 espacios de equipamiento.
- 2 espacios de accesorios.
- 1 mascota equipada.

Las mochilas podrán mejorarse durante la partida.

### Rarezas

| Rareza | Color | Probabilidad base en cofres |
|---|---|---:|
| Común | Gris | 50% |
| Poco común | Verde | 25% |
| Raro | Azul | 15% |
| Épico | Morado | 7% |
| Legendario | Dorado | 2,5% |
| Mítico | Rojo | 0,45% |
| Ancestral | Turquesa | 0,05% |

Los objetos ancestrales tendrán habilidades únicas. Estas probabilidades serían para cofres obtenidos jugando.

---

# 8. Construcción

El sistema de construcción sería modular, con una previsualización transparente antes de colocar cada pieza.

### Categorías

- Cimientos.
- Paredes.
- Puertas.
- Ventanas.
- Escaleras.
- Tejados.
- Iluminación.
- Almacenamiento.
- Agricultura.
- Generación eléctrica.
- Estaciones de trabajo.
- Decoración.

### Evolución tecnológica

| Nivel | Etapa |
|---|---|
| 1 | Supervivencia primitiva |
| 2 | Campamento de madera |
| 3 | Asentamiento de piedra |
| 4 | Tecnología industrial |
| 5 | Electricidad y automatización |
| 6 | Tecnología ancestral |

En las etapas avanzadas podremos tener recolectores automáticos, sistemas eléctricos, invernaderos y máquinas procesadoras.

---

# 9. Sistema de clases

Cada clase tendrá una habilidad activa, una pasiva y un árbol de mejoras permanente.

| Clase | Habilidad | Precio en monedas |
|---|---|---:|
| Superviviente | Recuperación de energía | Gratis |
| Explorador | Detectar recursos cercanos | 500 |
| Constructor | Reducir costes de construcción | 750 |
| Médico | Recuperación en área | 1.000 |
| Minero | Duplicar temporalmente la extracción | 1.250 |
| Ingeniero | Reparación automática | 2.000 |
| Domador | Controlar animales | 3.000 |
| Científico | Generar mutaciones | 5.000 |
| Druida | Manipular la naturaleza | 8.000 |
| Entidad ancestral | Transformación especial | 15.000 |

Cada clase tendrá 25 niveles de maestría.

---

# 10. Eventos aleatorios

La idea es que nunca sepas exactamente qué va a ocurrir.

| Evento | Efecto |
|---|---|
| 🌑 Eclipse | Oscuridad total durante el día |
| 🌧️ Lluvia tropical | Recuperación de agua |
| 🌪️ Huracán | Daños en construcciones |
| 🌋 Erupción | Transformación del mapa |
| ☄️ Meteorito | Aparición de minerales especiales |
| 🌫️ Niebla | Visibilidad reducida |
| 🩸 Luna roja | Criaturas potenciadas |
| 🌊 Tsunami | Inundación de zonas costeras |
| ✨ Aurora | Mejoras temporales |
| 👁️ El observador | Una entidad persigue al equipo |
| 🌳 Renacimiento | Regeneración masiva de recursos |
| 🛩️ Suministros | Caída de cajas especiales |

---

# 11. Economía permanente

Tendríamos tres monedas.

| Moneda | Obtención | Utilidad |
|---|---|---|
| 🪙 Monedas | Partidas y misiones | Clases y mejoras |
| 💎 Cristales | Logros, eventos y Robux | Objetos premium |
| 🔮 Esencias | Jefes y dificultades avanzadas | Evoluciones especiales |

Las esencias serían exclusivamente obtenibles jugando, de manera que incluso alguien que gaste muchos Robux tenga motivos para seguir jugando.

---

# 12. Monetización y Game Passes

Las ventajas de pago deben conservar el valor de la progresión jugando.

Los siguientes precios serían propuestas iniciales para probar.

### Game Passes permanentes

| Game Pass | Beneficio | Robux |
|---|---|---:|
| 🌙 Night Skip | Saltar una noche por partida | 49 |
| 🎒 Extra Backpack | 5 espacios adicionales | 79 |
| 🧲 Magnet | Recoger recursos cercanos | 99 |
| 🏃 Marathon | 20% de energía adicional | 99 |
| 🍀 Lucky | Mejorar la suerte en cofres normales | 149 |
| 🐾 Double Pet | Equipar dos mascotas | 199 |
| 🪙 Double Coins | Duplicar monedas obtenidas | 249 |
| 🔨 Master Builder | 20% menos de coste al construir | 199 |
| ❤️ Second Life | Una reanimación adicional | 149 |
| ⚡ Double XP | Duplicar experiencia | 249 |
| 👑 VIP | Ventajas sociales y recompensas | 399 |
| 🌌 Ancestral | Clase premium con habilidades especiales | 599 |

### Funcionamiento del Night Skip

- Una utilización por partida.
- Requiere votación mayoritaria en cooperativo.
- No permite saltar noches de jefes.
- No concede las recompensas de la noche omitida.
- Máximo de dos noches omitidas por equipo durante los primeros diez ciclos.

Así evitamos que cuatro jugadores con el pase eliminen prácticamente toda la dificultad.

### Compras consumibles

| Producto | Robux |
|---|---:|
| Reanimación individual | 19 |
| Caja de suministros de contenido fijo | 29 |
| Recuperación de inventario | 39 |
| Reanimación del equipo | 79 |
| Potenciador de experiencia de 30 minutos | 49 |

También habilitaría alternativas obtenibles jugando para las reanimaciones y los suministros.

### Modo competitivo

Los rankings competitivos tendrían las ventajas de pago desactivadas para que los récords sean comparables.

---

# 13. Retención de jugadores

Quiero que tengamos motivos reales para volver al juego.

### Misiones diarias

- Sobrevive tres noches.
- Recolecta 100 unidades de madera.
- Descubre dos estructuras.
- Reanima a un compañero.
- Completa una partida.

### Misiones semanales

- Derrota cinco jefes.
- Sobrevive 25 noches acumuladas.
- Completa una partida en difícil.
- Descubre todos los biomas.

### Otros sistemas

- Pase de temporada gratuito y premium.
- Colección de criaturas.
- Enciclopedia de objetos.
- Logros secretos.
- Títulos exclusivos.
- Clasificaciones globales.
- Eventos de temporada.
- Prestigio.
- Variantes de finales.

Evitaría penalizar al jugador por faltar un día. Preferiría que vuelva porque tiene algo interesante que descubrir.

---

# 14. Sistema de prestigio

Nivel máximo de jugador: **100**.

Al alcanzar el nivel máximo podrá realizar un prestigio voluntario, conservando clases, cosméticos, mascotas y compras.

| Prestigio | Recompensa |
|---|---|
| I | Aura especial |
| II | Accesorio exclusivo |
| III | Variante de clase |
| IV | Mascota exclusiva |
| V | Animaciones ancestrales |
| X | Transformación visual única |

---

# 15. Arquitectura técnica para Codex

Dividiría el juego en dos lugares dentro de la misma experiencia de Roblox.

```mermaid
flowchart TD
    A[THE WILDLANDS] --> B[Lobby]
    A --> C[Supervivencia]
    B --> D[Grupos y matchmaking]
    B --> E[Tienda y personalización]
    D --> F[Servidor reservado]
    F --> C
    C --> G[Generación procedural]
    C --> H[Supervivencia y construcción]
    C --> I[Eventos y criaturas]
    C --> J[Resultados]
    J --> B
    B <--> K[Datos persistentes]
    C <--> K
```

### Tecnologías

- Roblox Studio.
- Luau con tipado estricto.
- Visual Studio Code.
- Rojo.
- GitHub.
- Codex.
- DataStoreService.
- MemoryStoreService.
- TeleportService.
- MarketplaceService.

### Estructura inicial del proyecto

```text
TheWildlands/
├── lobby.project.json
├── survival.project.json
├── src/
│   ├── shared/
│   │   ├── Config/
│   │   ├── Items/
│   │   ├── Classes/
│   │   ├── Types/
│   │   └── Utilities/
│   ├── lobby/
│   │   ├── PartyService/
│   │   ├── MatchmakingService/
│   │   └── ShopService/
│   ├── survival/
│   │   ├── WorldGeneration/
│   │   ├── DayNightService/
│   │   ├── InventoryService/
│   │   ├── BuildingService/
│   │   ├── CraftingService/
│   │   ├── CreatureService/
│   │   ├── WeatherService/
│   │   ├── HostilityService/
│   │   └── EventService/
│   ├── server/
│   │   ├── DataService/
│   │   ├── EconomyService/
│   │   └── PurchaseService/
│   └── client/
│       ├── UI/
│       ├── Animations/
│       ├── Effects/
│       └── Controllers/
├── assets/
├── tests/
└── README.md
```

El servidor controlará el inventario, las recompensas, las compras y las estadísticas importantes para evitar manipulaciones desde el cliente.

---

# 16. Hoja de ruta

| Fase | Desarrollo |
|---|---|
| 1 | Configuración del proyecto y arquitectura |
| 2 | Generación procedural de la isla |
| 3 | Movimiento, cámara y estadísticas |
| 4 | Recolección, inventario y objetos |
| 5 | Construcción y fabricación |
| 6 | Ciclo día y noche |
| 7 | Criaturas e inteligencia artificial |
| 8 | Eventos y evolución de la isla |
| 9 | Lobby y multijugador |
| 10 | Guardado y progresión permanente |
| 11 | Clases y mascotas |
| 12 | Economía y monetización |
| 13 | Sonido, animaciones y efectos |
| 14 | Optimización móvil y pruebas |
| 15 | Lanzamiento beta |

## Primera versión jugable — Alpha 0.1

Este es el alcance objetivo de la primera versión jugable.

- Una isla procedural.
- Tres biomas.
- Sistema de recolección.
- Inventario funcional.
- Veinte objetos.
- Diez construcciones.
- Tres tipos de criaturas.
- Cinco noches.
- Un jefe.
- Una condición de victoria.
- Multijugador para cuatro personas.
- Guardado de progreso.

Después ampliaríamos el contenido sobre una base que ya funciona.

---

# 17. Identidad visual

Me imagino una estética con:

- Vegetación abundante y estilizada.
- Océano turquesa.
- Atardeceres anaranjados.
- Noches azul oscuro.
- Cristales bioluminiscentes.
- Niebla volumétrica simulada.
- Animaciones fluidas.
- Interfaces modernas, oscuras y semitransparentes.
- Indicadores de rareza con efectos visuales.
- Música ambiental que cambia según el peligro.
