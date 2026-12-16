# Desarrollo de THE WILDLANDS

Trabaja en la copia existente. Lee README.md, docs/GDD.md y docs/Alpha.md antes de cambiar reglas. El GDD recoge la visión completa y su sección 16 fija las fases. Prioriza el siguiente criterio de Alpha pendiente. Documenta cualquier cambio de alcance y distingue propuestas de funciones verificadas.

## Código y seguridad

- Usa Luau con --!strict. Define tipos para mensajes, inventarios y perfiles. Conserva los textos de interfaz en español y los identificadores de código en inglés.
- Mantén reglas deterministas en src/shared y la lógica de cada lugar en src/lobby o src/survival. Registra nuevas rutas compartidas de servidor y cliente en ambos proyectos Rojo cuando corresponda. Nunca pongas secretos ni datos privados en ReplicatedStorage.
- El cliente solicita acciones y muestra vistas previas. El servidor comprueba tipos, límites, distancia, pertenencia al grupo, frecuencia, costes y estado de la partida. Evita recompensas duplicadas ante peticiones simultáneas.
- Usa semillas explícitas para reproducir mapas y eventos. Desconecta señales y destruye instancias temporales al terminar cada partida.
- Para persistencia usa perfiles versionados, UpdateAsync, reintentos limitados y operaciones idempotentes. Una lectura fallida no autoriza sobrescribir el perfil con valores iniciales. Separa las pruebas de los datos reales.
- No publiques lugares, actives cobros ni cambies datos de producción sin autorización explícita.

## Validación

Ejecuta los comandos del README desde la raíz y amplía tests/ al cambiar reglas. Mantén fuera de Git las compilaciones de Studio. Comprueba los cambios de interacción en Studio con un jugador y con cuatro clientes, incluidos controles táctiles y mando. Para teletransportes usa una experiencia de prueba publicada con permiso. Indica qué pruebas no se pudieron ejecutar y por qué.

## Colaboración con Gemini

Cuando Dylan pida trabajar con Gemini, ella coordina desde [Encargos](docs/equipo/Encargos.md). Lee también [Respuestas](docs/equipo/Respuestas.md) y evita repetir encargos ya atendidos. Codex añade allí el identificador del encargo, resultado, archivos, comprobaciones y pendientes. Respeta las rutas asignadas y la petición actual de Dylan. Deja las decisiones de reparto y cierre a Gemini.
