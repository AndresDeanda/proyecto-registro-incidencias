# InciTech

Aplicación móvil para registrar, consultar y dar seguimiento a incidencias tecnológicas dentro de una institución. Proyecto individual de la materia Programación de Dispositivos Móviles (Ingeniería en Sistemas Computacionales, UAA).

## Funcionalidades

- Listado de incidencias con título, categoría y estado.
- Registro de incidencias con título, descripción, categoría y fecha automática.
- Detalle de la incidencia y cambio de estado (Pendiente / Resuelta).
- Categorías: Computadoras, Red e internet, Impresoras, Proyectores y Otros.
- Se guarda la última categoría seleccionada con `shared_preferences`.
- Selección de una imagen de la galería con vista previa en el formulario (no se sube al servidor).
- Animación en la etiqueta de estado de la pantalla de detalle.
- Dirección del servidor configurable desde la app (botón de ajustes), que también se guarda con `shared_preferences`.

## Tecnologías

- Flutter y Dart (aplicación móvil)
- Node.js y Express (backend, API REST)
- SQLite con better-sqlite3 (base de datos)
- Git y GitHub (control de versiones)

## Estructura del proyecto

- `lib/main.dart`: punto de entrada y tema de la aplicación.
- `lib/models/`: modelo `Incidencia`.
- `lib/services/`: `ApiService`, comunicación con el servidor.
- `lib/screens/`: pantallas de listado, registro y detalle.
- `lib/widgets/`: componentes reutilizables (`TarjetaIncidencia`, `EtiquetaEstado`).
- `backend/server.js`: servidor Express con la API.
- `backend/schema.sql`: script para crear la tabla de la base de datos.
- `backend/incidencias.db`: base de datos SQLite (el servidor la crea automáticamente al iniciar).

## Requisitos

- Flutter SDK
- Node.js
- Un teléfono Android o un emulador

## Cómo ejecutar el backend

```bash
cd backend
npm install
node server.js
```

El servidor queda escuchando en el puerto 3000. Si la base de datos no existe, se crea sola con la tabla `incidencias` (la estructura está en `backend/schema.sql`).

Si el teléfono no logra conectarse, revisa que el Firewall de Windows permita conexiones al puerto 3000.

## Cómo ejecutar la aplicación

1. Inicia el servidor (sección anterior).
2. Instala las dependencias y ejecuta la app (o instala el APK en el teléfono):

```bash
flutter pub get
flutter run
```

3. Configura la dirección del servidor desde la app, sin modificar el código: toca el ícono de ajustes (engranaje) de la barra superior, escribe la dirección y presiona **Guardar**.

   - **Teléfono físico:** la IPv4 de la computadora donde corre el servidor (se obtiene con `ipconfig` en Windows), por ejemplo `http://192.168.1.68:3000`. El teléfono y la computadora deben estar en la misma red Wi-Fi.
   - **Emulador de Android:** `http://10.0.2.2:3000`.

La dirección se conserva al cerrar y abrir la aplicación. Si no se configura ninguna, la app usa `http://192.168.1.68:3000` (definida en `lib/services/api_service.dart`).

## API REST

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/incidencias` | Consulta todas las incidencias |
| POST | `/incidencias` | Registra una incidencia |
| PATCH | `/incidencias/:id/estado` | Cambia el estado de una incidencia |

## Prueba de comunicación entre dispositivos

1. Se ejecuta el servidor en la computadora.
2. Se registra una incidencia desde el primer teléfono.
3. Desde el segundo teléfono se consulta la incidencia y se cambia su estado.
4. En el primer teléfono se actualiza el listado y se comprueba que el estado cambió.

## Repositorio

https://github.com/AndresDeanda/proyecto-registro-incidencias