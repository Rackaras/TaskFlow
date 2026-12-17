# TaskFlow

Aplicación Android de gestión de tareas desarrollada en Flutter para el
curso de Flutter de Quinto "B".

**Creador:** Raúl Cedeño Mendoza

## Alcance

TaskFlow ayuda a un estudiante a organizar sus actividades académicas: ver qué
tareas tiene pendientes, revisar el detalle de cada una, registrar nuevas,
editarlas, marcarlas como completadas y eliminarlas.

Durante el curso la app pasa de datos locales a una API REST. Quedan fuera del
alcance la autenticación, la sincronización entre dispositivos y las
notificaciones.

## Historias de usuario

1. **Ver mis tareas.** Como estudiante quiero ver la lista de mis tareas con su
   prioridad y estado para saber qué me falta por hacer.
   - *Criterio:* cada tarea muestra título, prioridad y si está pendiente o
     completada.
2. **Consultar el detalle.** Como estudiante quiero abrir una tarea para leer
   su descripción completa.
   - *Criterio:* al tocar una tarea se abre su detalle y puedo volver al
     listado.
3. **Registrar una tarea.** Como estudiante quiero crear una tarea con título,
   descripción y prioridad para no olvidar una actividad.
   - *Criterio:* el título es obligatorio y la tarea nueva aparece en la lista.
4. **Completar una tarea.** Como estudiante quiero marcar una tarea como
   completada para llevar mi avance.
   - *Criterio:* el contador de pendientes baja al completar y sube al
     desmarcar.
5. **Editar o eliminar.** Como estudiante quiero corregir o borrar una tarea
   para mantener la lista al día.
   - *Criterio:* la app pide confirmación antes de eliminar.

## Modelo de datos

La clase `Task` está en `lib/features/tasks/domain/task.dart`.

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `int` | Identificador único de la tarea. |
| `title` | `String` | Título obligatorio. |
| `description` | `String` | Detalle opcional; vacío por defecto. |
| `priority` | `String` | `Alta`, `Media` o `Baja`; `Media` por defecto. |
| `completed` | `bool` | Estado: `false` pendiente, `true` completada. |

## Flujo de pantallas

```text
Listado (/) ──tocar tarea──▶ Detalle (/task/:id)
   │                            │
   │                            └──Editar──▶ Formulario (/task/:id/edit)
   │
   └──Nueva tarea──▶ Formulario (/new) ──Guardar──▶ Listado
```

- **Listado:** contador de pendientes y tarjetas de tareas.
- **Detalle:** título, descripción, prioridad y estado; acciones sobre la tarea.
- **Formulario:** crear o editar una tarea con validaciones.

Hoy existen el listado y el detalle; el formulario llega en la Semana 5.

## Cómo ejecutar

```bash
flutter pub get
flutter run
```
