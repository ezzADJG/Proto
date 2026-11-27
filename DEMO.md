# GAALDADI · Guion de demo

## Credenciales (Firebase Auth)

Todas las cuentas usan la contraseña **`Gaaldadi2026`**.

| Rol | Correo |
|---|---|
| Gerente | `gerente@gaaldadi.com` |
| Administración | `admin@gaaldadi.com` |
| Almacenero | `almacen@gaaldadi.com` |
| Operario | `operario1@gaaldadi.com` |
| Conductor | `conductor1@gaaldadi.com` |
| Mecánico | `mecanico@gaaldadi.com` |

> `operario1` tiene el consentimiento pendiente (Ley 29733): al entrar aparece la
> pantalla "Consentimiento de datos" y debe aceptar para continuar.

> La demo necesita Internet: el acceso valida contra Firebase Auth y el perfil se
> lee de Firestore. Si el aula no tiene red, entra antes de presentar y no cierres
> sesión.

## Arquitectura en una frase

La app guarda todo en SQLite en el equipo (funciona sin señal) y usa Firebase para
autenticación y para sincronizar la asistencia a Firestore; los registros marcados
sin conexión quedan en cola y se envían al recuperar la señal.

- **Firebase Auth**: correo y contraseña.
- **Firestore**: `users/{uid}` (perfil y rol) y `attendance/{uid_userId_fecha}`.
- **Reglas**: cada usuario lee perfiles y solo crea/lee su propia asistencia.
- Proyecto: `gaaldadi-a8b83` (Android e iOS configurados).

## Los 6 flujos (orden sugerido, ~7 minutos)

### 1. Acceso por rol
- Entrar como **gerente**: el inicio muestra Dashboard, Aprobaciones, Compras,
  Requerimiento, Almacén, Control de Activo, Personal, Finanzas, Ventas y
  Mantenimiento.
- Cerrar sesión y entrar como **operario1**: primero el consentimiento, luego solo
  Requerimiento y Personal.
- Mensaje clave: autenticación real con Firebase y cada rol ve solo lo que necesita.

### 2. Asistencia sin conexión
- Como **operario1** (o gerente), tocar "Marcar asistencia".
- Activar "Simular sin conexión" y marcar ingreso.
- Ver el aviso "Guardado en el equipo" y el contador de pendientes.
- Desactivar el modo offline y pulsar "Sincronizar": el registro pasa a sincronizado.
- Opcional: abrir la consola de Firestore y mostrar el documento en `attendance`.
- Mensaje clave: la hora se guarda local y se envía a Firebase al volver la señal.

### 3. Requerimiento (solicitar → aprobar → entregar)
1. Como **operario1**: Inicio → Nuevo requerimiento.
2. Elegir categoría EPP, agregar productos con el stepper, Siguiente.
3. Completar área/prioridad y enviar. Se genera `REQ-000X`.
4. Cerrar sesión, entrar como **gerente** → Aprobaciones → aprobar el requerimiento.
5. Cerrar sesión, entrar como **almacen** → Almacén → atender el requerimiento.
6. Ajustar cantidades, "Entregar y actualizar stock". El stock baja y el
   requerimiento queda Entregado.
- Mensaje clave: trazabilidad completa y stock actualizado automáticamente.

### 4. Compra (registrar → aprobar → recibir)
1. Como **admin** o **almacen**: Compras → Nueva compra.
2. Proveedor, comprobante, propietario, gestionado por → Siguiente.
3. Agregar productos y precios → Siguiente. Se muestra subtotal, IGV 18% y total.
4. Enviar a aprobación. Se genera `COM-0000X`.
5. Como **gerente** → Aprobaciones → aprobar la compra.
6. Como **almacen** → Almacén → Recepción de compras → confirmar cantidades. El
   stock sube.
- Mensaje clave: compra formal con IGV, aprobación y entrada de almacén.

### 5. Vehículo (salida → retorno → combustible)
1. Como **conductor1**: Control de Activo → vehículo `ABC-123` → Salida.
2. Completar destino, km inicial y checklist de seguridad → Iniciar viaje.
3. El vehículo pasa a "En ruta". Registrar retorno con km final.
4. Registrar combustible (galones, monto, grifo): la app calcula km/gal y alerta si
   baja >10%.
- Mensaje clave: control de flota y consumo en el móvil.

### 6. Dashboard gerencial
1. Entrar como **gerente** → Dashboard.
2. KPIs: asistencia, exactitud de inventario, desviación de consumo, adopción digital.
3. Aprobaciones pendientes, alertas de stock bajo, documentos por vencer y consumo.
4. Notificaciones con badge y "marcar todas como leídas".
- Mensaje clave: el gerente decide desde el celular con datos al día.

## Datos sembrados útiles
- `REQ-0002`: urgente, pendiente de aprobación.
- `REQ-0003`: autorizado, listo para que Almacén lo atienda.
- `COM-00001`: pendiente de aprobación.
- `COM-00002`: aprobada, pendiente de recepción.
- Stock bajo: lentes de seguridad (8 vs mínimo 10).
- Asistencia de los últimos días y viaje de 180 km con 6 galones (30 km/gal).

## Reiniciar la demo
Perfil → Restablecer datos de demo. Vuelve a los datos iniciales sin reinstalar y
deja nuevamente pendiente el consentimiento de `operario1`.

## Si algo falla en vivo
- **Login**: verificar Internet y que la contraseña sea `Gaaldadi2026`.
- **Firestore**: los datos locales siguen funcionando; la asistencia queda en cola.
- **Datos raros**: Perfil → Restablecer datos de demo y volver a entrar.
