# TaskFlow

Aplicación Android de gestión de tareas desarrollada en Flutter.

**Creador:** Raúl Cedeño Mendoza

| Listado | Detalle | Formulario | Búsqueda y filtros |
|---|---|---|---|
| ![Listado](docs/capturas/01-listado.png) | ![Detalle](docs/capturas/02-detalle.png) | ![Formulario con validaciones](docs/capturas/03-formulario.png) | ![Búsqueda y filtros](docs/capturas/04-busqueda-filtros.png) |

> Capturas del APK release en un Samsung Galaxy SM-S731B (Android 17), con los
> datos reales de la API. Se ocultó la barra de estado del sistema.

## Alcance

TaskFlow ayuda a un estudiante a organizar sus actividades académicas: ver qué
tareas tiene pendientes, revisar el detalle de cada una, registrar nuevas,
editarlas, marcarlas como completadas y eliminarlas.

Las tareas vienen de una API REST pública. Quedan fuera del alcance la
autenticación, la sincronización entre dispositivos y las notificaciones.

## Funcionalidades

- **Listado** con contador de tareas pendientes, actualización manual y
  "deslizar para actualizar".
- **Detalle** de cada tarea con sus acciones: completar, editar y eliminar.
- **Crear y editar** con validaciones: título obligatorio (3 a 80
  caracteres), descripción opcional (máximo 200), prioridad obligatoria y
  fecha límite opcional.
- **Eliminar** con diálogo de confirmación (desactivable en Preferencias).
- **Búsqueda** por título sin distinguir mayúsculas ni tildes.
- **Filtros** por estado (todas, pendientes, completadas) y por prioridad,
  con estado "sin resultados" y botón para limpiar filtros.
- **Preferencias** guardadas en el dispositivo: orden del listado (recientes,
  prioridad o título), confirmación al eliminar y el último filtro usado.
- **Estados de carga, vacío y error**, con mensajes claros según el tipo de
  fallo (sin conexión, tiempo agotado, error del servidor) y opción de
  reintentar.
- **Accesibilidad:** objetivos táctiles de al menos 48 dp, botones con
  etiqueta para lectores de pantalla y texto con contraste WCAG AA.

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

## Arquitectura

La app sigue **MVVM con patrón Repository**, organizada por funcionalidad:

```text
lib/
├── main.dart                  # Arranque: lee preferencias y arma los providers
├── app/taskflow_app.dart      # MaterialApp, tema y rutas (go_router)
├── core/                      # Piezas compartidas
│   ├── app_colors.dart        # Paleta pastel
│   ├── date_format.dart       # Fechas dd/mm/aaaa
│   ├── settings_store.dart    # Interfaz sobre shared_preferences
│   └── task_failure.dart      # Errores tipados (red, tiempo, servidor, validación)
└── features/
    ├── settings/              # Preferencias: ViewModel y pantalla
    └── tasks/
        ├── domain/            # Task, validaciones, orden y filtros (Dart puro)
        ├── data/              # Servicio HTTP y repositorios
        ├── viewmodel/         # TasksViewModel (estado de la interfaz)
        └── view/              # Pantallas y TaskCard
```

```text
View ──watch/read──▶ ViewModel ──▶ TaskRepository ──▶ TaskApiService ──▶ API REST
 ▲                      │          (interfaz)          (Dio)
 └──notifyListeners()───┘
```

- **View:** widgets que solo muestran estado y envían acciones.
- **ViewModel:** `TasksViewModel` y `SettingsViewModel` (`ChangeNotifier`),
  inyectados con `provider`.
- **Repository:** la interfaz `TaskRepository` tiene dos implementaciones:
  `ApiTaskRepository` (la que usa la app) y `LocalTaskRepository` (datos de
  ejemplo para pruebas). Traduce los errores de Dio a `TaskFailure`.
- **Navegación** con `go_router`:

```text
Listado (/) ──tocar tarea──▶ Detalle (/task/:id) ──Editar──▶ Formulario (/task/:id/edit)
   │
   ├──Nueva tarea──▶ Formulario (/new)
   └──Preferencias──▶ Preferencias (/settings)
```

## Modelo de datos

La clase `Task` está en `lib/features/tasks/domain/task.dart`.

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `int` | Identificador único de la tarea. |
| `title` | `String` | Título obligatorio. |
| `description` | `String` | Detalle opcional; vacío por defecto. |
| `priority` | `String` | `Alta`, `Media` o `Baja`; `Media` por defecto. |
| `completed` | `bool` | Estado: `false` pendiente, `true` completada. |
| `dueDate` | `DateTime?` | Fecha límite opcional. |

## API

Se usa [JSONPlaceholder](https://jsonplaceholder.typicode.com), una API REST
pública de prueba, con las tareas del usuario 1.

| Acción | Método y ruta |
|---|---|
| Listar | `GET /todos?userId=1` |
| Crear | `POST /todos` |
| Actualizar | `PATCH /todos/:id` |
| Eliminar | `DELETE /todos/:id` |

Tiempo máximo de conexión y de respuesta: 10 segundos.

## Dependencias

| Paquete | Uso |
|---|---|
| `go_router` | Navegación por rutas |
| `provider` | Inyección de dependencias y estado |
| `dio` | Cliente HTTP |
| `shared_preferences` | Preferencias locales |
| `mocktail` (dev) | Objetos simulados en las pruebas |
| `flutter_lints` (dev) | Reglas de análisis estático |

## Pruebas

78 pruebas automáticas en `test/`, sin depender de la red: el HTTP se simula
con un adaptador falso de Dio y los repositorios con `mocktail` o
implementaciones en memoria.

| Archivo | Qué cubre |
|---|---|
| `task_api_service_test.dart` | JSON del modelo y peticiones HTTP |
| `tasks_viewmodel_test.dart` | Estados de carga, vacío y error |
| `task_validators_test.dart` | Reglas del formulario |
| `task_form_test.dart` | Formulario en la interfaz |
| `task_crud_test.dart` | Crear, editar, completar y eliminar |
| `error_handling_test.dart` | Traducción de errores, Reintentar y envíos duplicados |
| `mock_unit_test.dart` | ViewModel y repositorio con `mocktail` |
| `essential_flow_test.dart` | Flujo completo: ver, completar, crear y eliminar |
| `settings_test.dart` | Orden y preferencias guardadas |
| `search_filter_test.dart` | Búsqueda, filtros y pautas de accesibilidad |
| `widget_test.dart` | Navegación entre listado y detalle |

```bash
flutter test
```

## Instalación y ejecución

Requisitos: Flutter 3.47 o superior (Dart 3.13) y un dispositivo o emulador
Android.

```bash
git clone https://github.com/Rackaras/TaskFlow.git
cd TaskFlow
flutter pub get
flutter run
```

Para revisar la calidad del código:

```bash
dart format lib test
flutter analyze
flutter test
```

## Limitaciones conocidas

- **Escrituras simuladas.** JSONPlaceholder responde a `POST`, `PATCH` y
  `DELETE` pero no guarda nada: al recargar vuelven las 20 tareas originales.
  Los cambios se mantienen solo mientras la app está abierta.
- **Ids locales.** La API devuelve siempre el id 201 al crear, así que la app
  asigna ids propios desde 201. Las tareas creadas en la app no se envían a
  la API al editarlas o eliminarlas, porque el servidor no las conoce.
- **Campos propios.** La API no tiene descripción, prioridad ni fecha límite:
  las tareas que llegan de ella se muestran con prioridad `Media` y sin
  descripción. La fecha límite no se envía al servidor.
- **Datos en latín.** Los títulos de JSONPlaceholder son texto de relleno.
- **Sin modo sin conexión.** Si no hay red se muestra el error con la opción
  de reintentar, pero no hay caché local de tareas.
