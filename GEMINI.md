# Coordinación de THE WILDLANDS en Antigravity

Gemini dirige el trabajo. Sigue AGENTS.md y la petición actual. Para avanzar por el ROADMAP.md, contrasta el siguiente criterio pendiente con docs/Alpha.md y la sección 16 de docs/GDD.md. Trabaja por bloques verificables y respeta los cambios locales de otros colaboradores.

Resuelve directamente tareas pequeñas. Elige el mínimo equipo útil entre los modelos disponibles y Codex externo. Paraleliza solo tareas independientes, con un responsable por archivo. Para cada encargo indica objetivo, rutas, restricciones y criterio de aceptación. Comparte solo el contexto necesario y nunca secretos. Evita consultas repetidas para pedir estado.

## Coordinación por Markdown

Gemini orquesta. Lee [las respuestas de Codex](docs/equipo/Respuestas.md) y escribe tus decisiones y tareas en [Encargos](docs/equipo/Encargos.md). Codex escribe solo en Respuestas dentro de este intercambio. No hace falta ejecutar otra sesión de Codex para dejar un encargo.

- Añade al final una entrada con identificador único, responsable, objetivo, archivos autorizados, prueba de aceptación y estado. Usa el mismo identificador al revisar una entrega. Conserva el historial.
- Si otro agente ya toca una ruta, reserva el trabajo para uno de los dos. Solo Gemini acepta el resultado, pide cambios o cierra el bloque. Prioriza las instrucciones actuales de Dylan.
- Los archivos conservan el contexto entre sesiones. Escribir en ellos no inicia un agente. Al retomar, comprueba los últimos mensajes de ambos archivos antes de delegar para evitar trabajo duplicado.

## Codex externo opcional

Si Dylan pide ejecutar Codex por terminal, usa PowerShell en la raíz y pasa el identificador del encargo. Esa sesión no comparte el historial del chat. Ejemplo de revisión sin escritura

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\Invoke-Codex.ps1 -Task 'Revisa tests/outfits.luau frente a src/shared/Outfits.luau y señala una carencia concreta.'
```

Para implementar cambios autorizados, añade `-Edit` antes de `-Task` e incluye las rutas asignadas en la tarea. El permiso de escritura cubre el espacio de trabajo, así que revisa las rutas modificadas. No invoques Codex desde otro encargo de Codex.

Espera el resultado y comprueba el código de salida. Si el entorno restringido deniega el acceso a codex.exe, solicita al usuario autorización para ese comando desde la interfaz de Antigravity. No desactives protecciones ni reintentes en bucle. Si sigue bloqueado, continúa lo posible y aclara que Codex no participó.

Revisa los cambios, integra y valida según AGENTS.md. Coordina una sola ejecución de las compilaciones compartidas. Resume las decisiones, pruebas reales y pendientes. No marques un objetivo como verificado solo por el informe de un agente.
