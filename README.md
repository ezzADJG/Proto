# GAALDADI

<img src="assets/logos/logo_on_light.png" width="280" alt="GAALDADI">

Aplicación móvil de gestión integrada para operaciones mineras. Hecha con Flutter
(Android e iOS) y Firebase.

## Descargar

- **Android:** [GAALDADI 1.0.1 · APK](https://github.com/ezzADJG/Proto/releases/latest) —
  `gaaldadi-1.0.1-demo.apk`, listo para instalar.
- **iOS:** [IPA sin firmar](https://github.com/ezzADJG/Proto/releases/download/v1.0.1-demo/gaaldadi-1.0.1-unsigned.ipa) —
  `gaaldadi-1.0.1-unsigned.ipa`; cada persona debe firmarlo con su Apple ID
  antes de instalarlo. Ver [iOS: IPA y firma](#ios-ipa-y-firma).

## Qué resuelve

Unifica en un solo móvil los procesos que hoy viven en papel y hojas de cálculo:

| Módulo | Alcance de la demo |
|---|---|
| Acceso | Login con Firebase Auth, roles y consentimiento de datos (Ley 29733) |
| Personal | Asistencia con hora real, modo sin conexión y sincronización |
| Requerimiento | Solicitud en 3 pasos, aprobación y entrega con descuento de stock |
| Almacén | Inventario, stock mínimo, movimientos y recepción de compras |
| Compras | Registro con IGV, aprobación y recepción |
| Control de Activo | Salida/retorno de vehículos, checklist y combustible (km/gal) |
| Finanzas | Cuentas por pagar/cobrar, caja y vencidos |
| Ventas | Servicios, despachos y cobros vinculados a Finanzas |
| Mantenimiento | Órdenes preventivas/correctivas y estado del activo |
| Dashboard | KPIs, aprobaciones pendientes y alertas para el gerente |

## Arquitectura

- **Flutter + Material 3**, estado con `provider`.
- **SQLite (`sqflite`)** como fuente de verdad local: la app funciona sin señal.
- **Firebase Auth** para autenticación por correo y contraseña.
- **Cloud Firestore** para perfiles (`users/{uid}`), asistencia
  (`attendance/{uid_userId_fecha}`) y la réplica de las tablas de negocio:
  `products`, `movements`, `suppliers`, `requests`, `request_items`, `purchases`,
  `purchase_items`, `trips`, `fuel`, `counts`, `finance_docs`, `cash_movements`,
  `sales` y `maintenance` (un documento por fila, con el id local).
- **Cola offline**: la asistencia marcada sin conexión se guarda con
  `synced = 0` y se envía a Firestore al pulsar "Sincronizar".
- **Réplica automática**: tras cada operación la app compara las tablas con la
  última copia enviada y solo sube las que cambiaron; al iniciar sesión y al
  deslizar para refrescar descarga la versión de la nube, de modo que todos los
  equipos trabajan sobre los mismos datos. Si no hay red, la app sigue trabajando
  en local y reintenta el envío en la siguiente operación.
- **Asistencia**: es la única operación pensada para funcionar sin conexión; se
  guarda en el equipo y se sincroniza al pulsar "Sincronizar".

Reglas de Firestore en `firestore.rules`: cada usuario lee perfiles y solo puede
crear o leer su propia asistencia; las colecciones operativas comparten lectura y
escritura entre usuarios autenticados.

## Requisitos

- Flutter 3.50+ / Dart 3.14+
- Proyecto Firebase `gaaldadi-a8b83` (Android e iOS ya configurados)
- Android SDK 36 o Xcode 26+ para iOS

## Ejecutar

```bash
flutter pub get
flutter run
```

Android usa `android/app/google-services.json`. iOS usa
`ios/Runner/GoogleService-Info.plist` y las opciones de `lib/firebase_options.dart`.

Compilar sin firma (iOS, verificado):

```bash
flutter build ios --no-codesign --no-tree-shake-icons
```

El flag `--no-tree-shake-icons` evita que el subsetting de íconos agote la memoria
en equipos con poca RAM; en un Mac con más memoria puede omitirse.

## Compilar release

```bash
flutter build apk --release
```

Genera `build/app/outputs/flutter-apk/app-release.apk`. Firma con la clave de
debug (configurada en `android/app/build.gradle.kts`), suficiente para la entrega
del curso; para publicar en Play Store habría que crear un keystore propio.

## iOS: IPA y firma

El release incluye un `.ipa` **sin firma** para que cada persona lo firme con su
propia cuenta de Apple y lo instale en su equipo.

- Bundle ID: `com.gaaldadi.gaaldadiApp`
- Versión: `1.0.1` (build `2`)
- Arquitectura: dispositivo real (arm64), no simulador

### Firmarlo e instalarlo

**Opción rápida — Sideloadly o AltStore** (macOS o Windows):

1. Descargar `gaaldadi-1.0.1-unsigned.ipa`.
2. Conectar el iPhone y confiar en el equipo.
3. Abrir el IPA con Sideloadly/AltStore e ingresar el Apple ID.
4. Instalar y, en el iPhone, confiar en el desarrollador desde Ajustes.

Con un Apple ID gratuito la app funciona **7 días** y hay que volver a firmarla.
Con una cuenta de Apple Developer (paga) dura **1 año**.

**Opción con certificado — zsign o similar:**

```bash
zsign -k certificado.p12 -p contraseña -m perfil.mobileprovision \
  -o gaaldadi-firmado.ipa gaaldadi-1.0.1-unsigned.ipa
```

Luego instalar con Xcode (Window → Devices and Simulators) o `ios-deploy`.

**Opción recomendada para desarrollo — compilar desde el código:**

```bash
git clone https://github.com/ezzADJG/Proto.git
cd Proto
flutter pub get
open ios/Runner.xcworkspace
```

En Xcode: seleccionar el equipo en *Signing & Capabilities*, conectar el iPhone
y ejecutar. Xcode crea el perfil automáticamente.

> "Cualquier equipo" significa cualquier iPhone incluido en el perfil de firma
> de esa persona. Para distribución sin límites ni vencimiento hace falta
> TestFlight/App Store con una cuenta de Apple Developer.

## Primer arranque y datos

1. Al instalar, la app crea SQLite y siembra los datos de ejemplo.
2. En el primer login con la nube vacía, sube ese seed a Firestore.
3. Cualquier instalación posterior descarga esa misma versión al entrar.
4. "Restablecer datos de demo" borra la réplica en la nube y deja el seed listo
   para volver a subirse en el siguiente login.

Para empezar de cero en un equipo: borrar datos de la app (o reinstalarla), iniciar
sesión una vez y esperar la sincronización.

## Identidad visual

- **Icono**: símbolo de GAALDADI en azul institucional `#14305C`, con variante
  adaptativa de Android (fondo, frente y máscara) y todos los tamaños de iOS.
- **Splash**: fondo azul institucional con el símbolo en blanco, tanto en Android
  (incluido Android 12) como en iOS.
- **Logo en la app**: versión horizontal en la cabecera del login, versión vertical
  en el cuerpo y símbolo en el perfil.
- Los recursos editables están en `assets/logos/` y el paquete original se conserva
  fuera del repositorio.

## Credenciales de demo

Contraseña para todas las cuentas: `Gaaldadi2026`.

`gerente@gaaldadi.com`, `admin@gaaldadi.com`, `almacen@gaaldadi.com`,
`operario1@gaaldadi.com`, `conductor1@gaaldadi.com`, `mecanico@gaaldadi.com`.

El guion completo de la presentación está en [`DEMO.md`](DEMO.md).

## Reglas de Firestore

```bash
firebase deploy --only firestore:rules --project gaaldadi-a8b83
```

## Estructura

```
lib/
  main.dart              arranque, tema y ruteo por sesión
  state.dart             estado de la app y casos de uso
  db.dart                esquema SQLite, datos semilla y lógica de negocio
  models.dart            modelos de datos
  firebase_sync.dart     Auth, perfiles y sincronización con Firestore
  firebase_options.dart  configuración de Firebase por plataforma
  screens/               pantallas por módulo
  widgets.dart           componentes compartidos
```
