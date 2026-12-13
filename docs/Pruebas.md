# Preparación de beta · prueba local

**Estado** · Candidato de prototipo. No publicado. Las pruebas de Luau cubren reglas puras. La inspección XML verifica la inclusión de scripts y el orden de arranque. Ninguna sustituye ejecutar el motor.

Para acortar la prueba añade a Workspace el atributo booleano FastTest con valor true antes de Play. Solo en Studio, los cinco ciclos durarán cuatro minutos en total. El hambre y los encuentros siguen en tiempo real. Para reproducir el mapa añade IslandSeed de tipo Number con un entero entre 1 y 2147483646.

## Comprobaciones pendientes en Studio

- Play individual. Comprobar la consola de salida, la aparición en el muelle, la selección de clase y el embarque. Recorrer playa, bosque y pantano.
- Server & Clients con cuatro participantes. Entrar juntos, disputar el mismo recurso, probar mochila llena y desconectar al primer jugador. Nadie debe recibir el mismo recurso dos veces.
- Probar construcción en suelo ocupado, mar y centro de aparición. Confirmar que no se gastan materiales en rechazos. Validar controles y legibilidad en emulador táctil y mando.
- Verificar daño, tres reapariciones, muerte definitiva y reinicio. Completar otra ronda con victoria y comprobar que el kit se consume una vez.
- Medir rendimiento en dispositivo real y validar audio, visibilidad nocturna, movimiento y cámara antes de considerar una beta.

## Alcance

Un grupo por servidor. Modelos geométricos, persecución directa sin navegación de obstáculos, piezas sencillas y cofre de una madera. La armadura solo tiene indicador. El núcleo es un recurso del grupo. Hay tres clases, una mascota y una tienda de prueba. Los precios del documento de diseño no están activos.

La persistencia opcional requiere una experiencia de prueba separada con acceso a DataStore y el atributo TestPersistence activado. El almacén Wildlands_Test_v1 es experimental. No usar con datos de producción. Quedan fuera del prototipo la publicación, los cobros, el emparejamiento entre servidores y las funciones de progresión avanzada.
