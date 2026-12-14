# THE WILDLANDS · Alpha 0.2 y siguientes

Orden de trabajo de Dylan sobre los criterios de docs/Alpha.md y las fases de docs/GDD.md §16. «Código» indica implementación pendiente de prueba en Studio. «Prueba» indica una regla automatizada. El resto son propuestas.

## 1 · Auditoría en curso
- Corregido el arranque de supervivencia cuando Rojo servía Port sin Dock. Ambos viven en la misma carpeta. Se comprueban las rutas XML y opcionalmente las fuentes del servidor activo con VALIDAR.ps1 -Live. Pendiente repetir Play en Studio.
- Código y prueba de reloj normal y acelerado. El amanecer detiene hambre y sed, el Guardián sigue activo. Simulaciones con 1 y 4, victoria, derrota, mochila llena, recetas, premios repetidos y semillas. Sin lluvia ni carrera se agota primero el agua (~417 s) y después el hambre (~556 s). Conservar tasas hasta medir rutas reales.
- Código de limpieza de muertes, salidas durante embarque, cierre antes de guardar, filtros de acciones, descarte de destinos inválidos y ajuste de vida según participantes.
- Siguiente comprobación en Studio según docs/Pruebas.md. Revisar aparición, reaparición, desconexiones, disputa de recursos, costes, duplicados, latencia, rendimiento y dos rondas consecutivas. Conexión TCP de Studio al servidor Rojo observada. Pendiente verificar aplicación de cambios en el explorador, entrada táctil y mando.

## 2 · Combate y supervivencia
- Código previo de puños, animación local y aviso de impacto. Código y prueba de combo, esquiva y bloqueo. Código de daño, barras, obstrucción de ataques y una baya al vencer una criatura común si cabe. Pendientes efectos, sonidos, estados adicionales, equipamiento, armaduras, herramientas, navegación y reanimación cooperativa.

## 3 · Inventario y fabricación
- Código previo de 20 espacios, cinco accesos por teclado, consumo, descarte, movimiento y recetas. Código y pruebas de pilas de diez, cantidades, separación, orden y costes. Código de iconos, rarezas visuales, fichas y cinco botones de acceso rápido. Pendientes arrastre, equipamiento, ampliación, categorías, desbloqueos, estaciones, almacenamiento compartido y cocina.

## 4 · Construcción
- Código previo de rotación, cuadrícula, cimientos, paredes, puerta, ventana, escalera, tejado, fogata, cofre y colector. Código de previsualización verde y roja y pruebas de límites. Código y pruebas de desmontaje por propietario sin devolución, salvo baliza y cofre con contenido. Pendientes encaje modular, camas, cultivos, agua y almacenamiento ampliados, reparación, piedra y cooperación.

## 5 · Puerto
- Código de Jugar desde botón o embarcadero, individual inmediato y un grupo cooperativo abierto de 2–4 con relevo de líder. Sustituye la cuenta atrás. Pruebas de permisos y capacidad. Carga, resultados y regreso local pendientes de Studio.
- Viajes reservados entre dos lugares implementados y desactivados. Pendientes de prueba publicada autorizada según docs/Pruebas.md. No se han probado reservas, transferencia de clase y mascota, retorno ni conservación de premios entre servidores.
- Código previo de lateral, tienda, clases, mascota, grupo, racha, ruleta y cofre. Código de guía, resultados, aparición animada del premio y nivel provisional cada 200 XP hasta 100 con prueba de límites. Código de cofre animado, medidor de XP y misión diaria de tres noches personales (+25 XP). Pruebas de límites y repetición. Pendientes inventario permanente, más misiones diarias y semanales, tiempo de juego, logros, títulos, ajustes, dificultad y tutorial interactivo.

## 6 · Progresión
- Código previo de monedas, XP, perfil v1, reintentos y premios con identificador. Código y pruebas de validación de versión, saldos, días e historial de 64 operaciones. Se rechazan registros incompatibles y desaparición de un perfil ya observado en este servidor. Pendientes recuperación y pruebas de persistencia aisladas, cristales, esencias, clases desbloqueables, maestrías, mascotas, prestigio, preparación de pases y consumibles. Sin cobros, publicación ni datos reales.

## 7 · Mundo tras estabilizar las mecánicas
- Ampliar isla, relieve y costas. Montañas, volcán, cuevas, ríos, cascadas, ruinas, campamentos, aviones, cofres ocultos, bosques, cristales, biomas, animales, eventos dinámicos, exploración y distribución de recursos.

## 8 · Arte y accesibilidad
- Código de tarjetas, colores de acción, movimiento reducido de interfaz, avisos de recolección y combo, partículas y barras animadas. Pruebas de distribución en siete tamaños. Falta verificación visual en Studio.
- Seguir docs/concepto.png. Modelado low poly, agua, vegetación, iluminación, atardeceres, noches, paneles oscuros redondeados, turquesa, animaciones, transiciones, música y sonidos dinámicos. Validar PC, móvil y consola.
