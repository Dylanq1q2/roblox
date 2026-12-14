# Preparación de beta · prueba local

**Estado** · Candidato de prototipo. No publicado. Las pruebas de Luau cubren reglas puras. La inspección XML verifica la inclusión de scripts y el orden de arranque. Ninguna sustituye ejecutar el motor.

Para acortar la prueba añade a Workspace el atributo booleano FastTest con valor true antes de Play. Solo en Studio, los cinco ciclos durarán cuatro minutos en total. El hambre y los encuentros siguen en tiempo real. Para reproducir el mapa añade IslandSeed de tipo Number con un entero entre 1 y 2147483646.

## Comprobaciones pendientes en Studio

- Play individual. Comprobar la consola de salida, la aparición en el muelle, la selección de clase y el embarque. Recorrer playa, bosque y pantano.
- Server & Clients con cuatro participantes. Entrar juntos, disputar el mismo recurso, probar mochila llena y desconectar al primer jugador. Nadie debe recibir el mismo recurso dos veces.
- Comparar la vista verde con suelo libre y materiales suficientes, y la roja sin materiales. Probar construcción en suelo ocupado, mar y centro de aparición. Confirmar que no se gastan materiales en rechazos. Probar desmontaje con X, cruceta abajo del mando y táctil. Verificar que otro jugador no puede desmontar la pieza, que el cofre lleno y la baliza quedan protegidos y que se puede reutilizar la casilla. Validar controles y legibilidad en emulador táctil y mando.
- Verificar daño, tres reapariciones, muerte definitiva y reinicio. Completar otra ronda con victoria y comprobar que el kit se consume una vez.
- Medir rendimiento en dispositivo real y validar audio, visibilidad nocturna, movimiento y cámara antes de considerar una beta.

- En FastTest dejar vivo al Guardián al amanecer. Debe seguir persiguiendo al grupo. Activar la baliza tarde, volver al puerto, embarcar y morir una vez. Deben quedar dos vidas. Vaciar la cola durante la cuenta atrás y comprobar que la siguiente espera vuelve a diez segundos.

- Acertar tres veces a la misma criatura en intervalos de 0,44 a 1,2 s. El tercer golpe quita dos puntos si quedan suficientes. Probar esquiva (Q/L1, 25 de energía, 0,65 s) y bloqueo (R/R1, 15, 1,4 s) también con los botones. Comparten recarga de 2,5 s. Probar pared y recompensa única con dos atacantes.

- Recoger dos fibras, dividir, ordenar y fabricar cuerda. Verificar cantidades, mover una pila al acceso rápido, consumir y soltar una unidad. Llenar veinte huecos y comprobar que cabe otra unidad de una pila incompleta.

## Alcance

Un grupo por servidor. Modelos geométricos, persecución directa sin navegación de obstáculos, piezas sencillas y cofre de una madera. La armadura solo tiene indicador. El núcleo es un recurso del grupo. Hay tres clases, una mascota y una tienda de prueba. Los precios del documento de diseño no están activos.

La persistencia opcional requiere una experiencia de prueba separada con acceso a DataStore y el atributo TestPersistence activado. El almacén Wildlands_Test_v1 es experimental. No usar con datos de producción. En el entorno aislado probar lectura fallida, versión desconocida y desaparición de un registro tras leerlo. Verificar que se rechazan las escrituras sin sustituir el registro por valores iniciales. Quedan fuera del prototipo la publicación, los cobros, el emparejamiento entre servidores y las funciones de progresión avanzada.

## Interacciones del puerto y combate

Abrir Cómo jugar y cerrarlo. Tras la partida revisar noches y hostilidad en Resultados y guía. Antes de embarcar, reclamar racha, girar una vez y abrir el cofre. Comprobar el saldo y repetir para verificar que cada recompensa se acredita una vez. Comprar el kit y verificar que no hay cobros en Robux. Tras embarcar, probar clic izquierdo, F, R2 y el botón Puños contra una criatura cercana. Verificar que la mochila bloquea el ataque, que una pared impide acertar y que el equipo recibe un único núcleo al vencer al Guardián.
