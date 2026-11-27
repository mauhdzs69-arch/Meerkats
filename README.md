# Meerkats

Proyecto académico de Desarrollo de Aplicaciones Móviles, Unidad III.
Universidad Tecnológica de la Selva · Grupo 4B DSM.

Aplicación Flutter para consultar tipos de mandado y zonas de entrega,
iniciar sesión y registrar solicitudes de servicio mediante una API PHP
con almacenamiento en MySQL.

## Funciones implementadas

- Consulta de tipos de mandado y zonas desde MySQL.
- Inicio de sesión con verificación de contraseña mediante hash.
- Registro de solicitudes y devolución de un folio.
- Validación de campos obligatorios y teléfono de 10 dígitos.
- Obtención opcional de coordenadas mediante geolocator.
- Manejo de permisos de ubicación y captura manual de direcciones.
- Cierre de sesión y protección del registro de solicitudes.
- Logotipo integrado como recurso de la aplicación.

## Organización del proyecto

- `lib/`: código Dart, pantallas y servicios de comunicación.
- `assets/images/`: imágenes de la aplicación.
- `android/`: configuración y permisos Android.
- `servidor/meerkats/api/`: servicios PHP.
- `servidor/meerkats/clases/`: conexión a MySQL.
- `database/meerkats.sql`: estructura y datos de demostración.
- `pubspec.yaml`: dependencias y recursos de Flutter.

## Requisitos

- Flutter y Dart compatibles con las restricciones de `pubspec.yaml`.
- Android SDK y un emulador Android configurado.
- Laragon con Apache, PHP y MySQL.
- HeidiSQL u otro cliente para importar el archivo SQL.

## Preparación del servidor y la base de datos

Estas instrucciones corresponden a una instalación local nueva.

1. Iniciar Apache y MySQL en Laragon.
2. Importar `database/meerkats.sql` en MySQL.
3. Copiar la carpeta `servidor/meerkats` del repositorio a
   `C:\laragon\www\meerkats`.
4. Revisar `clases/conexion.php` en la copia de Laragon y ajustar
   las credenciales de MySQL si es necesario.

La configuración local utiliza la base de datos `meerkats`.
El archivo SQL contiene las tablas, cuatro tipos de mandado,
tres zonas y una cuenta de demostración.

No importar este archivo sobre una base que ya contenga esos datos:
los INSERT de demostración están destinados a una instalación nueva.

Para comprobar la consulta de catálogos, abrir:

http://localhost/meerkats/api/catalogos.php

La respuesta debe ser JSON con `tipos_mandado` y `zonas`.

## Ejecutar la aplicación

Desde la carpeta principal del proyecto:

```sh
flutter pub get
flutter run
```

Antes de ejecutar, iniciar y seleccionar el emulador Android.

Los servicios Dart utilizan esta dirección:

http://10.0.2.2/meerkats/api/

`10.0.2.2` permite que el emulador Android acceda al servidor
de la computadora. Esta configuración está preparada para pruebas
locales en emulador; un teléfono físico requiere otra configuración
de red y de las direcciones de la API.

## Cuenta de demostración

- Usuario: `prueba_movil`
- Contraseña: `Meerkats-Prueba-2026!`

Esta cuenta se incluye únicamente para probar el proyecto localmente.
No debe utilizarse como credencial de producción.

## Prueba del flujo principal

1. Iniciar sesión con la cuenta de demostración.
2. Abrir “Solicitar servicio”.
3. Completar nombre, teléfono, tipo de mandado, zona,
   direcciones y método de pago.
4. Opcionalmente, pulsar “Usar mi ubicación” y autorizar el permiso.
5. Enviar la solicitud y comprobar el folio mostrado.
6. Consultar la tabla `solicitudes` en MySQL para verificar el registro.
7. Cerrar sesión.

Las coordenadas obtenidas durante las pruebas en el emulador
corresponden a su ubicación simulada.

## Seguridad implementada

- Contraseñas verificadas con `password_verify`.
- Consultas preparadas en el acceso y registro de solicitudes.
- Sesiones PHP para autorizar el envío de solicitudes.
- Regeneración del identificador de sesión al iniciar sesión.
- Cookies configuradas con HttpOnly y SameSite.
- Comprobación de vencimiento tras 30 minutos de inactividad
  al enviar una solicitud.
- Destrucción de la sesión al cerrar sesión.
- Validación de datos en la aplicación y en la API.

La configuración de desarrollo utiliza HTTP local.
Una publicación en Internet requiere HTTPS y revisar la configuración
de seguridad y las credenciales del servidor.

## Alcance y limitaciones

- Las solicitudes se almacenan con estado “Pendiente”.
- No se asigna ni se notifica automáticamente a un repartidor.
- La lista de repartidores y los comentarios de la interfaz
  utilizan datos locales de demostración.
- No se procesan pagos reales.
- No existe seguimiento de repartidores en tiempo real.
- Las solicitudes no están vinculadas mediante una clave foránea
  al usuario que inició sesión.
- Las pruebas documentadas corresponden al entorno local y al
  emulador Android.

## Integrantes

- Gómez Jiménez Jorge Alberto — 092510383
- Hernández Sánchez Eduardo Mauricio — 092510389
- Méndez Gómez Alan Geovany — 092510299
- Molina Sánchez Maylin Alicia — 092510285
- Nájera Morales Erasmo Avisai — 092510259