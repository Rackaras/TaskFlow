# Entrega final: TaskFlow

**Creador:** Raúl Cedeño Mendoza
**Repositorio:** https://github.com/Rackaras/TaskFlow

## Resumen

TaskFlow es una app Android en Flutter para organizar tareas académicas:
listar, ver el detalle, crear, editar, completar y eliminar tareas, con
búsqueda, filtros y preferencias guardadas en el dispositivo. Los datos vienen
de la API REST pública JSONPlaceholder.

## APK

| Dato | Valor |
|---|---|
| Archivo | `build/app/outputs/flutter-apk/app-release.apk` |
| Paquete | `com.raul.taskflow` |
| Versión | 1.0.0 (código 1) |
| Tamaño | 52 MB (incluye arm64-v8a, armeabi-v7a y x86_64) |
| Android mínimo | 7.0 (API 24) |
| Android objetivo | API 36 |
| Permisos | `INTERNET` |
| Firma | Clave de depuración de Flutter (sin publicación en tienda) |

El APK no se sube al repositorio. Para generarlo:

```bash
flutter build apk --release
```

## Prueba en dispositivo real

El APK release se instaló con `adb install` en un **Samsung Galaxy SM-S731B
con Android 17** (pantalla 1080×2340) y se comprobó:

- La app abre con el nombre "TaskFlow" y carga las 20 tareas de la API
  (9 pendientes).
- Abrir el detalle de una tarea y volver al listado.
- El formulario muestra las validaciones al guardar vacío.
- La búsqueda "qui" con el filtro "Pendientes" muestra 4 de 20 tareas.

| Listado | Detalle | Formulario | Búsqueda y filtros |
|---|---|---|---|
| ![Listado](capturas/01-listado.png) | ![Detalle](capturas/02-detalle.png) | ![Formulario](capturas/03-formulario.png) | ![Búsqueda y filtros](capturas/04-busqueda-filtros.png) |

Las capturas se tomaron con `adb shell screencap`; se ocultó la barra de
estado del sistema.

## Arquitectura

MVVM con patrón Repository, organizado por funcionalidad
(`lib/features/tasks` y `lib/features/settings`). Las vistas observan a
`TasksViewModel` y `SettingsViewModel` con `provider`; el ViewModel usa la
interfaz `TaskRepository`, cuya implementación `ApiTaskRepository` llama a la
API con Dio y traduce los errores a `TaskFailure`. El detalle está en el
[README](../README.md#arquitectura).

## API

JSONPlaceholder (`https://jsonplaceholder.typicode.com`), usuario 1:
`GET /todos?userId=1`, `POST /todos`, `PATCH /todos/:id` y
`DELETE /todos/:id`, con 10 segundos de tiempo máximo.

## Calidad

- `flutter analyze`: sin problemas.
- `flutter test`: 78 pruebas pasan (modelo, servicio HTTP simulado,
  ViewModels, validaciones, formularios, CRUD, errores, preferencias,
  búsqueda, filtros, flujo completo y pautas de accesibilidad).

## Limitaciones

- JSONPlaceholder no guarda los cambios: al reabrir la app vuelven las 20
  tareas originales.
- Las tareas creadas en la app reciben ids locales desde 201 y no se envían a
  la API al editarlas o eliminarlas.
- La API no tiene descripción, prioridad ni fecha límite; las tareas remotas
  se muestran con prioridad `Media`.
- No hay caché sin conexión.
- El APK está firmado con la clave de depuración, válida para instalar y
  probar, pero no para publicar en Google Play.

## Historial de commits

| # | Commit | Mensaje |
|---|---|---|
| 1 | `9c56c7d` | feat: crear pantalla de bienvenida de TaskFlow con paleta propia y contador estático |
| 2 | `7b82284` | feat: personalizar bienvenida con grupo Quinto B y paleta pastel |
| 3 | `9bb75dd` | feat: mostrar nombre completo del creador en la bienvenida |
| 4 | `e04681b` | feat: agregar estado de tareas |
| 5 | `b823bc3` | feat: mostrar listado local de tareas |
| 6 | `d3a0727` | feat: agregar detalle de tarea |
| 7 | `de7653c` | docs: definir alcance y modelo de TaskFlow |
| 8 | `a721138` | refactor: organizar feature tasks con MVVM |
| 9 | `beb88bd` | feat: consultar tareas desde API |
| 10 | `2b15425` | feat: integrar estado remoto de tareas |
| 11 | `9e44398` | feat: agregar formulario de tareas |
| 12 | `b34f3ce` | feat: completar CRUD de tareas |
| 13 | `30363f0` | feat: manejar errores de red |
| 14 | `bf3b1f2` | fix: corregir codificación de acentos en pruebas de errores |
| 15 | `530f950` | test: cubrir flujo esencial de tareas |
| 16 | `58ba233` | feat: persistir preferencias de usuario |
| 17 | `02bc64e` | feat: agregar búsqueda y filtros |
| 18 | `67e8c9a` | docs: preparar documentación de entrega |
| 19 | `d569c44` | fix: declarar permiso de internet para la versión release |
| 20 | — | build: preparar entrega final (este commit) |
