# GAALDADI · Guion de demo completa

**Versión 1.0.1** · Flutter + Firebase · Android e iOS
10 módulos visibles para Gerencia · 7 flujos principales · datos compartidos entre equipos

---

## 1. Alcance de esta versión

El acceso por correo y contraseña, la recuperación de contraseña y el
consentimiento de datos preceden al inicio. Desde el inicio, Gerencia tiene
acceso a estos 10 módulos:

| Módulo | Qué se puede demostrar | Estado |
|---|---|---|
| **Dashboard** | KPIs, gráfico compras vs. requerimientos, aprobaciones, alertas y notificaciones | Real |
| **Aprobaciones** | Bandeja única de requerimientos y compras pendientes | Real |
| **Requerimiento** | Solicitud en 3 pasos, aprobación/rechazo, entrega total o parcial y descuento de stock | Real |
| **Compras** | Registro con IGV, aprobación, recepción y aumento de stock | Real |
| **Almacén** | KPIs, búsqueda, filtro por categoría, stock bajo, ficha de producto y movimientos | Real |
| **Control de Activo** | 6 activos, salida con checklist, retorno, combustible y cálculo km/gal | Real |
| **Personal** | Asistencia con hora real, cola sin conexión, horas y boletas | Asistencia real; boletas simuladas |
| **Finanzas** | Por pagar, por cobrar, caja, vencidos y registro de pago/cobro | Real |
| **Ventas** | Pendientes, despachadas y cobradas; despacho vinculado a cuentas por cobrar | Real |
| **Mantenimiento** | Órdenes programadas, en proceso y completadas; costo y estado del activo | Real |

La navegación inferior reúne **Inicio**, **Pendientes**, **Notificaciones** y
**Perfil**. La versión 1.0.1 incorpora el nombre e ícono de GAALDADI en el
lanzador, una pantalla de arranque azul y los logos en el acceso y el perfil.

### Integración entre módulos

| Acción | Efecto en cadena |
|---|---|
| Entregar un requerimiento | Descuenta stock, crea un movimiento de salida y genera una notificación local para el solicitante |
| Recibir una compra | Aumenta stock y crea movimiento de entrada |
| Despachar una venta | Conserva su cuenta por cobrar vinculada; si no tiene una, la crea en Finanzas |
| Registrar un cobro | Marca la venta vinculada como cobrada e ingresa el dinero a caja |
| Iniciar mantenimiento | Pone el activo en “En mantenimiento” |
| Completar la última orden | Devuelve el activo a “Disponible” |

> El KPI de inventario usa un conteo de ejemplo; la app no registra nuevos
> conteos físicos ni escanea códigos QR. Las solicitudes de permiso u horas
> extra y la vista previa de boletas PDF son simulaciones. El registro de pagos
> y cobros actualiza la caja del prototipo; no realiza transferencias ni emite
> comprobantes tributarios.

---

## 2. Credenciales

Todas las cuentas usan la contraseña **`Gaaldadi2026`** y el correo
`<usuario>@gaaldadi.com`.

| Usuario | Correo | Rol | Área | Módulos que ve |
|---|---|---|---|---|
| `gerente` | `gerente@gaaldadi.com` | Gerente | Gerencia | Los 10 |
| `admin` | `admin@gaaldadi.com` | Administración | Administración | Compras, Requerimiento, Personal, Finanzas |
| `almacen` | `almacen@gaaldadi.com` | Almacenero | Almacén | Almacén, Requerimiento, Personal |
| `operario1` | `operario1@gaaldadi.com` | Operario | Planta | Requerimiento, Personal |
| `operario2` | `operario2@gaaldadi.com` | Operario | Planta | Requerimiento, Personal |
| `operario3` | `operario3@gaaldadi.com` | Operario | Planta | Requerimiento, Personal |
| `conductor1` | `conductor1@gaaldadi.com` | Conductor | Transporte | Control de Activo, Requerimiento, Personal |
| `conductor2` | `conductor2@gaaldadi.com` | Conductor | Transporte | Control de Activo, Requerimiento, Personal |
| `mecanico` | `mecanico@gaaldadi.com` | Mecánico | Mantenimiento | Mantenimiento, Control de Activo, Requerimiento, Personal |

> `operario1` tiene el consentimiento pendiente en los datos iniciales. Si ya
> aceptó, la pantalla no se muestra de nuevo mientras su perfil de Firestore
> conserve esa aceptación.
>
> El login necesita Internet porque valida contra Firebase Auth y lee el perfil de
> Firestore. La sesión no se guarda: al cerrar la app se vuelve a pedir ingreso.

---

## 3. Antes de presentar

1. **Instalar la versión 1.0.1**
   - Android: `gaaldadi-1.0.1-demo.apk`.
   - iOS: `gaaldadi-1.0.1-unsigned.ipa`, firmado con el Apple ID de quien presenta.
2. **Verificar Internet** en el equipo de la demo.
3. **Comprobar el estado de los ejemplos**: verificar que los documentos y órdenes
   que se mostrarán sigan en el estado indicado. Si las colecciones operativas
   están vacías, iniciar sesión desde una instalación limpia y comprobar que los
   datos aparezcan en otro equipo antes de presentar.
4. **Opcional, dos equipos**: uno con el gerente y otro con el operario o almacén
   para mostrar que ambos ven los mismos datos.
5. **Para mostrar el consentimiento**: comprobar antes que `operario1` lo tenga
   pendiente en Firestore. Si se decide reiniciar los datos, ver [qué se
   restablece](#66-restablecer-la-demo).

---

## 4. Arquitectura en una frase

La app trabaja contra **SQLite** en el equipo y usa **Firebase** para autenticación
y para compartir los datos:

- **Firebase Auth**: correo y contraseña.
- **Firestore**: perfil `users/{uid}`, asistencia `attendance` y una colección por
  tabla de negocio (`requests`, `purchases`, `products`, `assets`, `trips`, `fuel`,
  `finance_docs`, `cash_movements`, `sales`, `maintenance`, etc.).
- **Al iniciar sesión o deslizar en una pantalla con refresco**: descarga los
  datos operativos compartidos. Las colecciones con datos reemplazan sus tablas
  locales; si una colección está vacía, se conserva su copia local para subirla.
- **Después de cada operación**: compara las tablas y sube solo las que cambiaron.
- **Asistencia**: las marcas se guardan primero en el equipo. Si quedan
  pendientes, se pueden enviar con **Sincronizar**. En Firestore cada usuario
  solo puede acceder a sus propias marcas; el historial y el indicador de
  asistencia del Dashboard se calculan con datos locales.
- **Notificaciones**: se generan y se marcan como leídas en el equipo. No se
  replican a otros equipos.
- **Concurrencia**: los cambios de negocio también se guardan localmente. El
  envío es en segundo plano y puede sobrescribir cambios hechos en otro equipo
  sobre los mismos registros. Durante la demo, hacer los cambios de a uno,
  con conexión y refrescando el segundo equipo después del envío.
- **Roles**: controlan los módulos visibles en la app. Las reglas de Firestore
  del prototipo permiten leer y escribir las colecciones operativas a los
  usuarios autenticados.

Proyecto Firebase: `gaaldadi-a8b83` (Android e iOS configurados).

---

## 5. Flujos principales (15 minutos)

### 5.1 Acceso por rol y consentimiento · 1 min

1. Entrar como **gerente**: el inicio muestra los 10 módulos.
2. Cerrar sesión y entrar como **operario1**.
3. Si el consentimiento está pendiente, mostrar **Consentimiento de datos**
   (Ley 29733) y aceptar.
4. Ver que en la lista de módulos aparecen **Requerimiento** y **Personal**.
5. Mensaje clave: Firebase valida el acceso; el perfil define el rol y los módulos
   que aparecen en el inicio.

### 5.2 Asistencia sin conexión · 2 min

1. Como **operario1**: Inicio → **Marcar asistencia**. Si ya hizo ambas marcas
   del día, usar otra cuenta de operario.
2. Activar **“Simular sin conexión”** y marcar ingreso o salida, según corresponda.
3. Ver el aviso de guardado local y el contador de pendientes.
4. Desactivar el modo offline y pulsar **Sincronizar**.
5. Mostrar “Últimos registros” y, opcionalmente, el documento en Firestore.
6. Mensaje clave: la hora se guarda en el equipo y se envía al recuperar la señal.

### 5.3 Requerimiento completo · 3 min

1. Como **operario1**: Inicio → **Nuevo requerimiento**.
2. Elegir categoría EPP, agregar productos con el stepper y pasar a datos generales.
3. Completar área y prioridad, añadir un motivo opcional y pulsar **Enviar
   requerimiento**. Anotar el número generado.
4. Entrar como **gerente** → **Aprobaciones** → aprobar el requerimiento.
5. Entrar como **almacen** → **Almacén** → atender el requerimiento.
6. Ajustar cantidades y pulsar **“Entregar y actualizar stock”**. Se admite entrega
   parcial; el stock baja y se crea el movimiento.
7. Mensaje clave: trazabilidad solicitud → aprobación → entrega → stock.

### 5.4 Compra completa · 3 min

1. Como **admin**: **Compras** → **Nueva compra**.
2. Elegir proveedor, comprobante, propietario y responsable.
3. Agregar productos y precios. La app calcula subtotal, **IGV 18%** y total.
4. Enviar a aprobación y anotar el número generado.
5. Como **gerente** → **Aprobaciones** → aprobar la compra.
6. Como **almacen** → **Almacén** → **Recepción de compras** → confirmar cantidades.
   El stock sube y queda el movimiento de entrada.
7. Mensaje clave: compra formal con IGV, aprobación y entrada de almacén.

### 5.5 Vehículo, viaje y combustible · 2 min

1. Como **conductor1**: **Control de Activo** → `ABC-123` (Volvo FH 460).
2. Pulsar **Salida**, completar destino, km inicial y checklist de seguridad.
3. Iniciar viaje: el activo pasa a **“En ruta”**.
4. Registrar retorno con km final.
5. Registrar **Combustible**: kilometraje, galones, monto y grifo. Si hay
   una carga anterior y el kilometraje aumentó, calcula **km/gal**. Si cae
   más de 10 % respecto al promedio registrado, genera una alerta local.
6. Mensaje clave: control de flota y consumo desde el móvil.

### 5.6 Dashboard gerencial · 2 min

1. Como **gerente** → **Dashboard**.
2. KPIs: asistencia registrada, exactitud de inventario, vehículos con desviación y
   adopción digital.
3. Mostrar el gráfico de compras vs. requerimientos y las tarjetas **Por pagar**
   (total de compras aprobadas o recibidas) y **Stock bajo**. Para el saldo de
   documentos por pagar, abrir **Finanzas**.
4. **Aprobaciones pendientes** y **Alertas**: stock bajo, consumo, documentos por
   vencer y pagos/cobros.
5. Abrir **Notificaciones**, revisar el badge y usar “Marcar todas como leídas”.
6. Mensaje clave: el gerente decide desde el celular con datos al día.

### 5.7 Datos compartidos entre equipos · 2 min

1. En el equipo A, como **gerente**, aprobar un requerimiento en estado
   **Solicitado**. Anotar su número y esperar a que se envíe el cambio.
2. En el equipo B, iniciar sesión como **almacen** o, si la sesión ya está
   abierta, deslizar hacia abajo en **Inicio**.
3. Abrir **Almacén → Requerimientos por atender** y buscar ese mismo documento,
   ahora **Autorizado**.
4. Mensaje clave: Firestore es la fuente compartida; SQLite es la copia de trabajo.
   La descarga ocurre al entrar y al refrescar, no en tiempo real.

---

## 6. Recorrido por los demás módulos (9 minutos)

### 6.1 Almacén e inventario · 2 min

- KPIs: por atender, urgentes, stock bajo y entradas por registrar.
- **Inventario**: búsqueda por nombre/código, filtro por categoría, switch de
  “solo stock bajo” y semáforo verde/ámbar/rojo.
- Abrir un producto: stock actual, mínimo/máximo, ubicación, precio y **últimos
  movimientos**.
- **Recepción de compras**: lista de compras aprobadas pendientes.
- Mensaje clave: el almacén deja de ser una hoja de cálculo.

### 6.2 Finanzas · 2 min

- KPIs: por pagar, por cobrar, saldo de caja y documentos vencidos.
- Pestañas **Por pagar** y **Por cobrar**.
- `FIN-0002` y `FIN-0006` figuran vencidos.
- Registrar el cobro de `FIN-0005`: pasa a cobrado, entra a caja y la venta
  `VEN-0001` vinculada queda cobrada.
- Registrar un pago desde **Por pagar** para mostrar un egreso en caja.

### 6.3 Ventas · 2 min

- KPIs: ventas del mes y servicios por despachar.
- Pestañas **Pendientes**, **Despachadas** y **Cobradas**.
- Despachar `VEN-0004`: pasa a **Despachadas** y conserva su vínculo con la
  cuenta por cobrar `FIN-0008`.
- Pulsar **Cobrar** en esa venta: pasa a **Cobradas**, `FIN-0008` queda cobrado
  y se registra el ingreso en **Movimientos de caja**.
- Mensaje clave: servicio → despacho → cobro, todo enlazado.

### 6.4 Mantenimiento · 2 min

- KPIs: programados, en proceso y costo del mes.
- Pestañas **Órdenes abiertas** e historial.
- Iniciar `MNT-0001` (cambio de aceite, activo `DEF-456`): el activo pasa a
  “En mantenimiento”.
- Completar con costo y observaciones. Si `MNT-0004` sigue abierta para el
  mismo activo, este permanece en mantenimiento. Iniciar y completar esa
  orden para mostrar el retorno a **Disponible**.
- Mensaje clave: falla → orden → costo → activo disponible.

### 6.5 Personal · 1 min

- Asistencia de hoy, **Mis horas** (días, horas normales y extras) y **Mis boletas**
  (vista previa simulada).
- **Solicitar permiso u hora extra** muestra una confirmación simulada.
- Mensaje clave: el operario consulta su información sin pasar por oficina.

### 6.6 Restablecer la demo

- **Perfil → Restablecer datos de demo** vuelve a cargar los datos locales de
  ejemplo, cierra la sesión e intenta borrar las colecciones operativas
  compartidas en Firestore. Afecta a todos los equipos conectados al proyecto.
- En Firestore, el consentimiento se restablece solo para la cuenta que ejecuta
  la acción. Los registros de asistencia ya enviados se conservan en la nube.
- Si se vacían las colecciones operativas, iniciar sesión primero desde el
  equipo restablecido y comprobar que aparecen los ejemplos en otro equipo.

---

## 7. Datos sembrados útiles

- **Requerimientos**: `REQ-0001` entregado; `REQ-0002` urgente y pendiente;
  `REQ-0003` autorizado, listo para Almacén.
- **Compras**: `COM-00001` pendiente de aprobación; `COM-00002` aprobada y
  pendiente de recepción (S/ 424.80 con IGV).
- **Stock bajo**: lentes de seguridad, 8 unidades con mínimo 10.
- **Inventario**: 30 productos en 5 categorías; conteo físico con 90 % de
  exactitud.
- **Activos**: 6 (3 vehículos y 3 equipos). `EXC-01` y `GEN-01` en mantenimiento.
- **Viaje**: `ABC-123` recorrió 180 km con 6 galones → 30 km/gal.
- **Finanzas**: 8 documentos; `FIN-0002` y `FIN-0006` vencidos; `FIN-0005`
  pendiente y vinculado a `VEN-0001`.
- **Ventas**: 5 registros; `VEN-0004` pendiente de despacho; `VEN-0005` despachada
  sin cobrar.
- **Mantenimiento**: 6 órdenes; `MNT-0001` programada dos días después de generar
  los datos de ejemplo; `MNT-0002` y `MNT-0006` en proceso; `MNT-0003` y
  `MNT-0005` completadas.
- **Notificaciones del gerente**: 4 sin leer (compra, requerimiento urgente,
  desviación de consumo y stock bajo).

---

## 8. Instalación y distribución

### Android

- [Descargar APK de Android](https://github.com/ezzADJG/Proto/releases/download/v1.0.1-demo/gaaldadi-1.0.1-demo.apk).
- Instalación directa; incluye firma de debug para fines académicos.

### iOS

- [Descargar IPA de iOS sin firma](https://github.com/ezzADJG/Proto/releases/download/v1.0.1-demo/gaaldadi-1.0.1-unsigned.ipa).
- Requiere firma y un perfil de aprovisionamiento válido para el dispositivo.
  Ver [iOS: IPA y firma](README.md#ios-ipa-y-firma).

Ambos archivos están en el [release `v1.0.1-demo`](https://github.com/ezzADJG/Proto/releases/tag/v1.0.1-demo).

---

## 9. Si algo falla en vivo

| Problema | Solución |
|---|---|
| No entra el login | Verificar Internet y la contraseña `Gaaldadi2026` |
| “Sin conexión: se muestran los datos guardados” | La app cayó a la copia local; reconectar y deslizar para refrescar |
| Un equipo no ve los cambios del otro | Deslizar hacia abajo para descargar; confirmar que ambos usan la misma versión y proyecto Firebase |
| Datos de pruebas anteriores | Comprobar su estado en otro equipo. Reinstalar solo limpia ese equipo; para reiniciar los datos compartidos, usar **Restablecer datos de demo** |
| iOS no instala el IPA | Comprobar la firma y que el perfil de aprovisionamiento sea válido para ese dispositivo |
| La nube está vacía | Entrar desde un equipo con datos iniciales y comprobar que termine el envío antes de entrar desde otro |

### Guion corto (5 minutos)

Si solo hay tiempo para una demostración breve:

1. Login como gerente y mostrar los 10 módulos.
2. Requerimiento `REQ-0002` → aprobar → entregar desde Almacén.
3. Cobrar `FIN-0005` y mostrar la venta `VEN-0001` cobrada.
4. Dashboard y notificaciones.
5. Refrescar en un segundo equipo para mostrar que ambos ven lo mismo.
