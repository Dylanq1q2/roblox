# The Great Overhaul · Auditoría inicial

Corte 15748c0, antes de la migración. La prueba automática valida funciones puras o contenido del archivo. No acredita ejecución dentro del motor.

| Sistema | Estado | Evidencia y riesgo |
|---|---|---|
| Entorno | Implementado y comprobado | VALIDAR.ps1 -Live compiló los dos proyectos y comparó 31 fuentes de supervivencia. El servidor activo puede conservar rutas antiguas al editar un proyecto. |
| Arranque, puerto y retorno local | Implementado pendiente de prueba | Action y Board se crean al cargar Session y Dock. Los últimos errores registrados corresponden a la antigua ausencia de Dock. Falta repetir Play. |
| Reloj, resultados y hostilidad | Parcialmente implementado | Simulaciones de cinco ciclos, derrota, baliza y amanecer. La hostilidad solo conecta tala, replantación, jefe y saldo. |
| Mapa y arte | Provisional | 100 semillas con conectividad en cuadrícula. Suelo de bloques de 16, ruta sin desnivel, puerto a 278 unidades, piezas sin pivotes de modelo. Cambiar solo el relieve rompería Port, Build, Hud y Creatures. |
| Recursos y mochila | Parcialmente implementado | 20 nombres y siete recetas, coste atómico, límite global de diez. Cofre de una madera. El núcleo vive en el grupo. El tiempo del prompt no se comprueba por separado en servidor. |
| Construcción | Parcialmente implementado | Diez piezas, permisos de desmontaje y rotación. Un rayo en el centro no valida las esquinas. Las alturas son absolutas. |
| Supervivencia | Parcialmente implementado | Vitals comprueba consumo y energía. No hay protección térmica. Armadura sin efecto. |
| Criaturas y combate | Parcialmente implementado | Combos y defensa probados como reglas. Persecución horizontal, cuerpos de caja, sin rutas ni fases. |
| Cooperación | Parcialmente implementado | Un grupo abierto, médico y núcleo común. El puerto independiente ya existe. No hay recuperación por compañero. |
| Retención | Parcialmente implementado | XP, niveles, misión diaria y premios idempotentes en pruebas. Historial de 64 operaciones. La memoria local se pierde al parar. |
| Interfaces | Implementado pendiente de prueba | Pruebas aritméticas en siete tamaños. Hud concentra inventario, puerto, construcción y combate. Necesita separar paneles y validar el foco con mando. |
| Audio e iluminación | Provisional | Una señal integrada, filtro local y reloj. Faltan grabaciones autorizadas. |
| Agricultura, pesca, estaciones y tutorial guiado | Pendiente | Sin ciclo jugable al inicio de esta versión. |
| Teletransporte, persistencia y rendimiento real | Requiere intervención externa | Prueba publicada aislada con permiso, dos lugares y dispositivos reales. No hay muestras de FPS ni trazas de memoria. |

## Orden de intervención

Separar el cálculo del relieve de su representación y consultar el suelo real en cada interacción. Alejar el puerto antes de aumentar el radio. Limitar escritura de vóxeles a regiones propias, evitar regenerar toda la escena en un fotograma y medir tiempos. Mantener el claro de extracción accesible. Evitar escanear todas las plantas por criatura y reemplazar listas paralelas de objetos con validación de recetas. Conservar un único punto de resolución de cada premio. El coste real se medirá en Studio con el mismo mapa, carga inicial, cambio de noche, cuatro jugadores y dos rondas completas.
