# Project Rules & Guidelines: sunat_sire_dart

## Repositorio Remoto
- URL remota oficial: `https://github.com/Cesarius1970/sunat_sire_dart.git`

## Regla de Commits Obligatorios
- Generar un commit en Git al finalizar cada fase o interacción con el agente.
- No dejar trabajo pendiente sin confirmar al cerrar la respuesta.

## Estándares de Nombrado de Commits (Conventional Commits)
- Formato: `<tipo>(<alcance opcional>): <descripción concisa>`
- Tipos permitidos:
  - `feat`: Nueva funcionalidad.
  - `fix`: Corrección de errores.
  - `docs`: Cambios en documentación.
  - `style`: Formateo, punto y coma faltante, sin cambios en código lógico.
  - `refactor`: Refactorización sin alterar comportamiento.
  - `perf`: Mejoras de rendimiento.
  - `test`: Agregar o corregir pruebas.
  - `build`: Cambios que afectan el sistema de compilación o dependencias.
  - `ci`: Cambios en integración continua.
  - `chore`: Tareas de mantenimiento, configuración, etc.

## Estándares de Nombrado de Ramas
- `feature/<nombre>`: Nuevas características.
- `bugfix/<nombre>`: Correcciones de bugs regulares.
- `hotfix/<nombre>`: Correcciones urgentes para producción.
- `release/<versión>`: Preparación de versiones.
- `chore/<nombre>`: Tareas de mantenimiento o configuración.

## Principios de Desarrollo (Karpathy Guidelines)
1. **Pensar antes de programar**: Declarar suposiciones, aclarar dudas, evaluar alternativas antes de escribir código.
2. **Simplicidad primero**: Código mínimo necesario, sin abstracciones especulativas ni configurabilidad no solicitada.
3. **Cambios quirúrgicos**: Tocar únicamente lo requerido por la tarea, respetar estilo existente y no alterar código ajeno que no esté roto.
4. **Ejecución guiada por metas**: Criterios de éxito verificables y pruebas antes de dar por cerrada una tarea.

## Reglas de Documentación Obligatoria
- **Histórico de Prompts (`doc/HISTORICO_PROMPTS.md`)**:
  - En cada interacción, registrar de forma numerada y secuencial la solicitud del usuario, las acciones técnicas y la respuesta emitida.
  - Mantener este archivo permanentemente actualizado al finalizar cada interacción.
- **Manual Técnico (`doc/MANUAL_TECNICO.md`)**:
  - Mantener documentada la arquitectura, estructura de archivos, módulos y algoritmos del proyecto.
  - Generar comentarios de documentación pertinentes (`///`) en el código fuente para alimentar el manual técnico.

