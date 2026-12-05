# Documento 2. Manual de usuario detallado — GAALDADI

- **Aplicación:** GAALDADI · Gestión integrada para operaciones mineras
- **Versión:** 1.0.1 · Android e iOS
- **Entrega académica:** Herramientas de Prototipado (`100000S73T`) · Universidad Tecnológica del Perú
- **Integrantes:** [Completar] · **Docente:** [Completar] · **Sección:** [Completar]

## 1. Propósito y alcance

Este manual explica cómo instalar y usar GAALDADI. Está dirigido a Gerencia, Administración, Almacén, operarios, conductores y personal de Mantenimiento, así como a quienes evalúan la demostración. Elige la cuenta del rol que realiza la tarea. Cuando un proceso pasa a otra persona —por ejemplo, de quien pide materiales a quien los aprueba—, la guía indica dónde continuar y cómo reconocer el mismo documento.

Los registros de prueba están en un entorno compartido. Los números que se usan como ejemplo pueden haber cambiado de estado si alguien ya practicó. Si esto ocurre, usa un documento equivalente y anota su número. Los importes y marcas son de demostración: el sistema no hace transferencias, no emite comprobantes tributarios y las boletas de personal son vistas simuladas. La asistencia es el único flujo preparado para registrar sin conexión y enviar después.

**Rutas rápidas:** [Instalar y acceder](#2-requisitos-instalación-y-acceso) · [Navegar](#3-navegación-general) · [Personal](#41-personal) · [Requerimiento](#42-requerimiento) · [Aprobaciones](#43-aprobaciones) · [Compras](#44-compras) · [Almacén](#45-almacén) · [Control de Activo](#46-control-de-activo) · [Finanzas](#47-finanzas) · [Ventas](#48-ventas) · [Mantenimiento](#49-mantenimiento) · [Dashboard](#410-dashboard) · [Resolver problemas](#6-preguntas-frecuentes-y-solución-de-problemas).

## 2. Requisitos, instalación y acceso

### 2.1 Qué necesitas

- Un teléfono **Android 7.0 o posterior** o un **iPhone con iOS 15 o posterior**. Para una primera demostración, Android permite instalar directamente el APK. En iOS el archivo debe firmarse para el dispositivo.
- Internet para descargar, iniciar sesión y actualizar los datos compartidos. Para probar asistencia sin señal, inicia sesión primero.
- Una cuenta de prueba de la tabla siguiente. La app **no se usa en el navegador**: el navegador solo sirve para abrir la página de descarga.

### 2.2 Instalar en Android

1. Abre la [publicación GAALDADI 1.0.1](https://github.com/ezzADJG/Proto/releases/tag/v1.0.1-demo) o [descarga directamente el APK](https://github.com/ezzADJG/Proto/releases/download/v1.0.1-demo/gaaldadi-1.0.1-demo.apk).
2. En **Descargas**, abre `gaaldadi-1.0.1-demo.apk`. Si Android pide autorización para instalar desde el navegador o el gestor de archivos, permite la instalación desde esa aplicación.
3. Toca **Instalar**. Al terminar, toca **Abrir** o busca **GAALDADI** en la lista de aplicaciones. La pantalla de arranque azul da paso a **Acceso al sistema**.

[INSERTAR CAPTURA DE: Instalador de Android — GAALDADI y Abrir]

*Figura 1. Instalación del APK oficial de la demo. El nombre GAALDADI identifica el archivo que se acaba de instalar; «Abrir» inicia la aplicación.*

### 2.3 Instalar en iPhone

1. Descarga en una computadora el [IPA de GAALDADI 1.0.1 sin firma](https://github.com/ezzADJG/Proto/releases/download/v1.0.1-demo/gaaldadi-1.0.1-unsigned.ipa). Abrir el enlace en el iPhone, por sí solo, no instala la aplicación.
2. Conecta el iPhone y firma el archivo con tu cuenta de Apple y un perfil válido para ese equipo. El repositorio documenta opciones para [firmar e instalar el IPA](README.md#firmarlo-e-instalarlo). Si otra persona prepara la instalación, verifica que esté habilitada para tu iPhone.
3. Cuando finalice la instalación, busca **GAALDADI** y ábrela. Si el sistema no permite abrirla o funcionó antes y dejó de hacerlo, comprueba la confianza del desarrollador y la vigencia de la firma. Esta copia es para un iPhone real: no se abre en un simulador ni se instala desde App Store.

[INSERTAR CAPTURA DE: GAALDADI — ícono en la pantalla de inicio de iPhone]

*Figura 2. El ícono GAALDADI en el iPhone identifica la instalación. Al tocarlo, el punto de llegada esperado es «Acceso al sistema».*

### 2.4 Elegir una cuenta

Todas las cuentas de la demo usan **`Gaaldadi2026`** como contraseña inicial. Escribe el correo completo.

| Correo | Rol | Módulos visibles en Inicio |
|---|---|---|
| `gerente@gaaldadi.com` | Gerente | Dashboard, Aprobaciones, Compras, Requerimiento, Almacén, Control de Activo, Personal, Finanzas, Ventas y Mantenimiento. |
| `admin@gaaldadi.com` | Administración | Compras, Requerimiento, Personal y Finanzas. |
| `almacen@gaaldadi.com` | Almacenero | Almacén, Requerimiento y Personal. |
| `operario1@gaaldadi.com` | Operario | Requerimiento y Personal. |
| `operario2@gaaldadi.com` | Operario | Requerimiento y Personal. |
| `operario3@gaaldadi.com` | Operario | Requerimiento y Personal. |
| `conductor1@gaaldadi.com` | Conductor | Control de Activo, Requerimiento y Personal. |
| `conductor2@gaaldadi.com` | Conductor | Control de Activo, Requerimiento y Personal. |
| `mecanico@gaaldadi.com` | Mecánico | Mantenimiento, Control de Activo, Requerimiento y Personal. |

### 2.5 Iniciar sesión y continuar

1. Abre **GAALDADI** con Internet. En **Acceso al sistema** toca **Correo electrónico** y escribe el correo de tu cuenta.
2. Escribe **Contraseña**. Si necesitas revisar lo escrito, toca el icono del ojo; vuelve a tocarlo para ocultarla. Pulsa **Ingresar**.
3. Si aparece **Consentimiento de datos**, lee la información. Si decides aceptar, marca **Acepto el tratamiento de mis datos personales** y toca **Acepto y continúo**. En la configuración inicial, `operario1` tiene la aceptación pendiente. Si esa cuenta ya aceptó, normalmente pasa a **Inicio** directamente.
4. En **Inicio**, comprueba que el saludo y la línea de **rol · área** correspondan a la cuenta que querías usar.

[INSERTAR CAPTURA DE: Acceso al sistema — Correo electrónico, Contraseña e Ingresar]

*Figura 3. El formulario muestra dónde escribir el correo completo y la contraseña y qué botón inicia la sesión. Mantén la contraseña oculta en la evidencia.*

[INSERTAR CAPTURA DE: Consentimiento de datos — Acepto el tratamiento de mis datos personales]

*Figura 4. La casilla está debajo de la información. Una vez marcada, se habilita «Acepto y continúo»; al confirmar se llega a Inicio.*

Para recuperar acceso, escribe el correo y toca **¿Olvidaste tu contraseña?**. Si aparece **Revisa tu correo**, pulsa **Entendido** y comprueba la bandeja, incluido correo no deseado, si tienes acceso a esa dirección. Si usas una cuenta de prueba cuyo buzón no controlas, consulta con quien coordina la demo.

[INSERTAR CAPTURA DE: Acceso al sistema — ¿Olvidaste tu contraseña? y Revisa tu correo]

*Figura 5. El enlace pide usar el correo escrito en el formulario. El diálogo confirma la solicitud del enlace; no cambia la contraseña en la pantalla.*

## 3. Navegación general

### 3.1 Inicio, menú y regreso

1. En **Inicio**, usa **Accesos rápidos** para **Marcar asistencia**, **Nuevo requerimiento** o **Pendientes**. Desliza hacia arriba para recorrer **Módulos** y toca la fila que necesitas.
2. Desde una ficha o formulario, toca la flecha **Regresar** de arriba a la izquierda para volver a la pantalla anterior. Si ves un botón **Atrás** dentro de un formulario, ese botón regresa al paso anterior del mismo formulario. Cerrar el formulario con **Regresar** puede descartar datos que aún no guardaste.
3. En la barra inferior, toca **Inicio**, **Pendientes**, **Notificaciones** o **Perfil**. Si estás dentro de un módulo y no ves la barra, regresa hasta una de esas pantallas. Desde **Inicio**, **Menú** también da acceso a **Perfil**, **Notificaciones**, **Ayuda** y **Cerrar sesión**.
4. Cuando quieras traer cambios de otros equipos, ve a **Inicio** con Internet y arrastra la lista hacia abajo desde el comienzo hasta que aparezca el indicador de actualización. Suelta y espera a que termine. Luego abre el módulo.

[INSERTAR CAPTURA DE: Inicio — Menú, Accesos rápidos, Módulos y barra inferior]

*Figura 6. Los accesos rápidos abren tareas frecuentes. La lista central depende del rol y la barra inferior permite cambiar de sección. El icono de menú está arriba a la izquierda.*

[INSERTAR CAPTURA DE: Inicio — indicador al deslizar para actualizar]

*Figura 7. El indicador aparece al arrastrar la lista hacia abajo desde el inicio. Cuando desaparece, abre el módulo y verifica el número y el estado del documento esperado.*

### 3.2 Pendientes

1. En **Inicio**, toca el atajo **Pendientes** o la pestaña inferior con el mismo nombre.
2. Como Gerente, toca una solicitud en **Requerimientos** o **Compras** para entrar al detalle y revisar si corresponde aprobarla. Como Almacenero, toca un requerimiento preparado para atención o una compra aprobada para abrir directamente la entrega o la recepción.
3. Si aparece **No tienes pendientes por ahora.**, prueba **Inicio → Requerimiento** para ver tus solicitudes. **Pendientes** no es el historial de todas las operaciones y puede estar vacío en otros roles.

[INSERTAR CAPTURA DE: Pendientes — Requerimientos y Compras]

*Figura 8. El número y el estado ayudan a elegir el documento. Una tarjeta lleva al detalle de la decisión para Gerencia o a la tarea de almacén para el Almacenero.*

### 3.3 Notificaciones

1. Toca **Notificaciones** en la barra inferior. El número sobre la campana indica cuántos avisos no has leído en ese equipo.
2. Toca una tarjeta para abrir el mensaje. Pulsa **Cerrar**; ese aviso queda leído.
3. Si quieres limpiar el contador, toca el icono de doble marca (**Marcar todas como leídas**) en el encabezado. Los mensajes siguen en la lista. Para comprobar lo que hizo otro equipo, consulta el documento actualizado: la lista de notificaciones se maneja en cada dispositivo.

[INSERTAR CAPTURA DE: Notificaciones — detalle de aviso y Marcar todas como leídas]

*Figura 9. Tocar una tarjeta abre su mensaje. El icono de doble marca cambia el estado de lectura de la lista sin borrar las tarjetas.*

### 3.4 Perfil, ayuda y cambio de cuenta

1. En **Perfil**, revisa nombre, rol, área y usuario. Al final aparece **GAALDADI 1.0.1 · demo**.
2. **Cambiar contraseña o PIN** abre un mensaje que remite a Administración. La opción **Ayuda y videos cortos** abre la guía escrita **Ayuda**.
3. Para cambiar de rol, toca **Cerrar sesión** en **Perfil** y confirma **Cerrar sesión**. Vuelve a entrar con el otro correo. Si hay asistencia pendiente, sincronízala con la cuenta que la registró antes de cerrar sesión, siempre que tengas conexión.
4. **Restablecer datos de demo** es una acción aparte que afecta a los datos de prueba; no la uses para cambiar de rol. Consulta [cómo restablecer la demo](#62-restablecer-datos-de-demo).

[INSERTAR CAPTURA DE: Perfil — cuenta, Ayuda y videos cortos y Cerrar sesión]

*Figura 10. La tarjeta confirma qué cuenta está activa. Debajo están la ayuda y la salida; «Restablecer datos de demo» es una operación distinta.*

[INSERTAR CAPTURA DE: Perfil — ¿Cerrar sesión?]

*Figura 11. El cuadro permite confirmar la salida o cancelar y mantener la sesión actual. Al confirmar se vuelve a «Acceso al sistema».*

## 4. Guía de uso por módulo

### 4.1 Personal

#### Marcar ingreso o salida

1. Abre **Inicio → Marcar asistencia** o **Inicio → Personal** y toca la acción de **Asistencia de hoy** para abrir la pantalla de marcado.
2. Verifica la fecha y la hora mostradas. En **Marcar asistencia**, toca **Marcar ingreso** si todavía no hay ingreso. Si ves un ingreso y la salida sigue pendiente, toca **Marcar salida** cuando corresponda. La marca se registra al pulsar el botón: abrir la pantalla no marca asistencia.
3. Confirma que aparece la hora en **Ingreso** o **Salida** y revisa **Últimos registros**. Después de ambas marcas, el botón indica **Asistencia completa** y queda deshabilitado.

[INSERTAR CAPTURA DE: Personal — Asistencia de hoy y Marcar asistencia — Ingreso y Salida]

*Figura 12. La tarjeta de Personal muestra la situación del día; en la pantalla de marcado, los paneles de ingreso y salida permiten verificar la hora registrada y cuál es la siguiente acción.*

#### Registrar sin conexión y sincronizar después

1. Con sesión iniciada, abre **Marcar asistencia**. Para practicar, usa una cuenta que aún tenga una marca disponible ese día.
2. Activa **Simular sin conexión**. Toca la marca que corresponda y espera el aviso de guardado. Comprueba que la hora aparece y que hay una tarjeta con registro pendiente de sincronizar.
3. Para completar la práctica, desactiva **Simular sin conexión**, comprueba que tienes Internet y toca **Sincronizar**. Si se perdió la conexión de verdad, vuelve a conectarte y usa la misma acción; no es necesario volver a marcar.
4. Durante el envío verás **Enviando…**. Cuando no queden pendientes, la tarjeta desaparece y la hora permanece en **Últimos registros**. Si aparece un error, conserva los datos de la app e inténtalo con conexión estable y con la misma cuenta.

[INSERTAR CAPTURA DE: Marcar asistencia — Simular sin conexión y registro pendiente]

*Figura 13. La marca ya tiene hora en el dispositivo; el aviso «Sin señal» y el contador indican que todavía falta enviarla.*

[INSERTAR CAPTURA DE: Marcar asistencia — Sincronizar, Enviando… y Últimos registros]

*Figura 14. La secuencia va de «Sincronizar» al envío. La comprobación final es que el pendiente desaparece y la marca sigue en el historial con la hora original.*

#### Consultar horas, boletas y permisos

1. En **Personal**, toca **Mis horas**. Revisa **Días trabajados**, **Horas extras** y **Detalle por día**. El detalle usa las marcas del equipo. La cifra de horas extras es una estimación de la demo; no es una liquidación de planilla.
2. Regresa y abre **Mis boletas**. Toca **Ver PDF** en la fila del mes y luego **Cerrar**. Solo se abre el mensaje de vista previa; no se descarga un archivo.
3. Si quieres revisar el ejemplo de permisos, toca **Solicitar permiso u hora extra** y lee **Solicitud enviada**. Toca **Entendido**. El mensaje simula el cierre de la acción y no envía una solicitud real al jefe de área.

[INSERTAR CAPTURA DE: Mis horas — Días trabajados, Horas extras y Detalle por día]

*Figura 15. Las tarjetas resumen la información de la demo y las filas muestran las marcas por fecha. Si falta una salida, el detalle no representa una jornada cerrada.*

[INSERTAR CAPTURA DE: Mis boletas — Ver PDF y Personal — Solicitud enviada]

*Figura 16. Los dos diálogos muestran las respuestas de ejemplo. «Ver PDF» no genera un archivo y «Solicitud enviada» no crea un trámite de permiso.*

### 4.2 Requerimiento

#### Pedir materiales

1. Toca **Inicio → Nuevo requerimiento**, o abre **Requerimiento** y toca el icono `+` (**Nuevo requerimiento**) del encabezado.
2. En **Categoría**, elige **EPP**, **Insumos**, **Repuestos**, **Combustibles** o **Útiles**. Para practicar, selecciona **EPP** y busca `EPP-003` (**Lentes de seguridad transparentes**) en **Productos**.
3. Ajusta las unidades con `+` y `−`. Comprueba el resumen al pie y toca **Siguiente**. Si quieres cambiar la categoría, usa **Atrás**. La búsqueda acepta nombre o código; el icono de escaneo es visual y no abre la cámara.
4. En **Datos**, elige **Área destino** y **Prioridad** (**Normal** o **Urgente**). Puedes añadir **Motivo (opcional)**. **Fecha requerida** se puede seleccionar en pantalla, pero no queda registrada al enviar en esta versión.
5. Revisa el resumen y toca **Enviar requerimiento**. En **¿Enviar requerimiento?**, revisa unidades, área y prioridad. Toca **Confirmar envío** o **Cancelar** para volver y corregir.
6. En **Requerimiento enviado**, anota el número `REQ-…` que aparece. Toca **Ver estado** para abrir el detalle, o **Volver al inicio**. La solicitud comienza en estado **Solicitado**.

[INSERTAR CAPTURA DE: Nuevo requerimiento — Categoría]

*Figura 17. Las categorías están agrupadas en tarjetas. Tocar «EPP» abre la selección de productos de esa categoría.*

[INSERTAR CAPTURA DE: Nuevo requerimiento — Productos, cantidad y Siguiente]

*Figura 18. El buscador localiza el artículo y los botones menos y más ajustan la cantidad. Revisa el total de unidades antes de continuar.*

[INSERTAR CAPTURA DE: Nuevo requerimiento — Datos y ¿Enviar requerimiento?]

*Figura 19. El formulario reúne destino, prioridad y motivo. El cuadro final permite cotejar el resumen y cancelar antes de registrar.*

[INSERTAR CAPTURA DE: Requerimiento enviado — número y Ver estado]

*Figura 20. El número de la solicitud es la referencia para el seguimiento, la aprobación y la entrega. «Ver estado» abre el detalle sin buscarla de nuevo.*

#### Consultar o cancelar una solicitud

1. En **Inicio → Requerimiento**, selecciona **Todos** o un filtro como **Solicitado**, **Autorizado** o **Entregado**.
2. Toca la tarjeta con tu número `REQ-…`. En **Detalle de requerimiento**, revisa el estado, **Seguimiento** y las cantidades pedida, aprobada y entregada. Si fue rechazada, lee el motivo en el seguimiento.
3. Si tú creaste la solicitud y todavía está **Solicitado**, puedes tocar **Cancelar requerimiento** y confirmar con el botón del mismo nombre. El estado pasa a **Cancelado** y el mismo pedido no se recupera. Si era solo una consulta, cierra el cuadro con **Cancelar**.

[INSERTAR CAPTURA DE: Detalle de requerimiento — Seguimiento y cantidades]

*Figura 21. El número y la etiqueta indican qué documento estás viendo. El seguimiento y las cantidades permiten comprobar qué parte del trámite se completó.*

[INSERTAR CAPTURA DE: Detalle de requerimiento — ¿Cancelar requerimiento?]

*Figura 22. El cuadro distingue cerrar el diálogo de anular definitivamente la solicitud. La acción solo aparece al solicitante mientras el pedido está «Solicitado».*

### 4.3 Aprobaciones

1. Como **Gerente**, abre **Inicio → Aprobaciones** o **Dashboard → Ver todas las aprobaciones** cuando el panel muestre pendientes. Separa **Requerimientos** (**Solicitado**) y **Compras** (**Solicitud**).
2. Identifica el número. Toca **Ver detalle** para comprobar solicitante y productos, o proveedor, comprobante y total. Si ya verificaste la solicitud, la tarjeta de la bandeja también ofrece **Aprobar**.
3. Desde el detalle, para autorizar pulsa **Aprobar requerimiento** o **Aprobar compra** y luego **Aprobar**. El requerimiento queda **Autorizado** o la compra **Aprobado**. El documento deja de aparecer como pendiente de decisión y queda disponible para Almacén.
4. Para rechazar, desde el detalle toca **Rechazar**, escribe el **Motivo obligatorio** y confirma **Rechazar**. Comprueba **Rechazado** en el detalle. La decisión se puede verificar consultando el documento; no dependas de que llegue una notificación a otro equipo.

[INSERTAR CAPTURA DE: Aprobaciones — Requerimientos, Compras y Ver detalle]

*Figura 23. Cada sección reúne documentos pendientes. «Ver detalle» abre el documento exacto; «Aprobar» inicia la confirmación de la tarjeta elegida.*

[INSERTAR CAPTURA DE: Detalle de requerimiento — ¿Aprobar requerimiento? y Rechazar requerimiento]

*Figura 24. La aprobación pide confirmar el número. La alternativa de rechazo requiere un motivo que puede revisarse en el detalle después de decidir.*

[INSERTAR CAPTURA DE: Detalle de compra — ¿Aprobar compra? y Rechazar compra]

*Figura 25. El detalle conserva el registro y su total al tomar una decisión. Antes de continuar, comprueba si corresponde autorizar la recepción o dejar el motivo de rechazo.*

### 4.4 Compras

#### Buscar y consultar

1. Como **Administración** o **Gerente**, abre **Inicio → Compras**. En **Registro de compras**, busca por proveedor, número de registro o número de comprobante.
2. Elige **Todos**, **Solicitud**, **Aprobado**, **Rechazado** o **Recibido**. Para buscar un borrador, usa **Todos** y el número que anotaste.
3. Abre la tarjeta. **Detalle de compra** muestra datos del proveedor, productos, precios, subtotal, IGV, total e **Historial** con fechas registradas.

[INSERTAR CAPTURA DE: Registro de compras — búsqueda y filtros; Detalle de compra — Historial]

*Figura 26. La búsqueda admite referencias alternativas. El detalle confirma el número y muestra las etapas registradas de la compra.*

#### Registrar una compra para aprobación

1. En **Registro de compras**, toca **Nueva compra**. En el paso **Datos**, selecciona **Proveedor** y **Comprobante**, y escribe **N.° comprobante** si corresponde. Revisa **Propietario** y **Gestionado por**: deben estar completos para avanzar. Pulsa **Siguiente**.
2. La compra se guarda en **Soles**. La opción **Dólares** no cambia el registro. Si eliges una **Fecha de emisión**, el valor se muestra al revisar, pero el detalle guardado usa la fecha de registro. El número `COM-…` se genera al guardar.
3. En **Productos**, busca un artículo por nombre o código y toca su `+` para agregarlo. En **Productos agregados**, ajusta la cantidad con `+` o `−`, escribe el precio unitario sin `S/` ni separadores de miles y usa la papelera si necesitas retirar una línea. Pulsa **Siguiente** con al menos un producto.
4. En **Revisar compra**, compara proveedor, productos, cantidades y precio, **Subtotal**, **IGV (18%)** aplicado por la demo y **Total**. Si detectas un error aquí, no confirmes: este último paso no muestra el botón **Atrás** del formulario. Si sales con **Regresar**, vuelve a preparar la compra.
5. Toca **Enviar a aprobación** y confirma en **¿Registrar la compra? → Confirmar**. En **Compra registrada**, anota el número y pulsa **Ver compra** para comprobar el estado **Solicitud**, o **Volver a la lista**. Para continuar, el Gerente usa [Aprobaciones](#43-aprobaciones) y el Almacenero usa [Almacén](#45-almacén).

[INSERTAR CAPTURA DE: Nueva compra — Datos de la compra]

*Figura 27. Proveedor, documento y responsables identifican la compra antes de agregar líneas. El número de registro todavía aparece como automático.*

[INSERTAR CAPTURA DE: Nueva compra — Productos agregados y edición de precio]

*Figura 28. Cada línea contiene el producto, cantidad y precio unitario. El resumen cambia al modificar esos valores; la papelera retira una línea antes del envío.*

[INSERTAR CAPTURA DE: Nueva compra — Revisar compra y ¿Registrar la compra?]

*Figura 29. El desglose separa subtotal, impuesto y total. La confirmación permite revisar proveedor e importe antes de crear la solicitud.*

[INSERTAR CAPTURA DE: Compra registrada — número y Ver compra]

*Figura 30. El resultado da el número `COM-…`. «Ver compra» permite confirmar si quedó en estado «Solicitud» y usar el mismo número en Aprobaciones.*

#### Guardar un borrador

1. En **Revisar compra**, toca **Guardar borrador** y confirma con **Guardar**. Anota el número de **Borrador guardado**.
2. Puedes encontrarlo en **Registro de compras → Todos** por su número. El borrador no llega a Gerencia y esta versión no ofrece un botón para editarlo y enviarlo desde su detalle. Para probar la aprobación, registra una **Nueva compra** y usa **Enviar a aprobación**.

[INSERTAR CAPTURA DE: Nueva compra — ¿Guardar borrador? y Borrador guardado]

*Figura 31. El cuadro y la pantalla de resultado distinguen guardar un borrador de enviar una solicitud a Gerencia.*

### 4.5 Almacén

Entra como **Almacenero** para practicar entregas y recepciones. En **Almacén**, las tarjetas **Por atender**, **Urgentes**, **Stock bajo** y **Entradas por registrar** ayudan a orientarte. Desde allí puedes abrir **Inventario**, **Recepción de compras** o la lista **Requerimientos por atender**.

[INSERTAR CAPTURA DE: Almacén — Inventario, Recepción de compras y Requerimientos por atender]

*Figura 32. La vista reúne los accesos de consulta y trabajo. Los contadores orientan, pero la referencia para confirmar la operación es el número del documento que abras.*

#### Consultar inventario y movimientos

1. Toca **Inventario**. Escribe parte del nombre o el código del producto; si buscas un artículo que no aparece, vuelve a **Todas** y desactiva **Solo stock bajo**.
2. Elige una categoría o activa **Solo stock bajo**. Lee la cantidad y el **mín.** en la misma fila. El punto rojo señala stock en el mínimo o por debajo, el ámbar stock próximo al mínimo y el verde stock por encima de esa zona.
3. Toca el producto para abrir **Ficha de producto**. Revisa **Stock actual**, **Mínimo / máximo**, **Ubicación**, **Precio referencial** y **Estado**. En **Últimos movimientos**, identifica **Entrada** o **Salida**, cantidad y referencia del documento.
4. Si corresponde pedir reposición, toca **Solicitar compra**. Se abre **Nueva compra** con ese producto ya agregado; completa los datos y usa los pasos de [Compras](#44-compras). La app no registra conteos físicos ni escanea códigos QR en esta versión.

[INSERTAR CAPTURA DE: Inventario — búsqueda, categoría y Solo stock bajo]

*Figura 33. El filtro reduce la lista. Compara la cantidad con el mínimo escrito junto al semáforo para decidir si hace falta revisar el producto.*

[INSERTAR CAPTURA DE: Ficha de producto — Stock actual, Últimos movimientos y Solicitar compra]

*Figura 34. La ficha permite comprobar las existencias y rastrear el ingreso o la salida por número de documento. «Solicitar compra» lleva al formulario con el artículo seleccionado.*

#### Entregar un requerimiento aprobado

1. En **Almacén → Requerimientos por atender**, toca el número `REQ-…`. Si acabas de recibir la aprobación de otro equipo y no lo ves, regresa a **Inicio** y actualiza primero. También puedes abrir el pedido desde la pestaña **Pendientes**.
2. En **Atender requerimiento → Productos a entregar**, compara **Aprobado** con **Stock**. Los campos tienen una cantidad sugerida. Escribe la cantidad no negativa que realmente entregas, sin superar lo aprobado. Si aún no entregas el material, usa **En preparación** o **Listo**, según corresponda; esos dos botones cambian el estado sin descontar unidades.
3. Para registrar la salida, toca **Entregar y actualizar stock**. En **¿Entregar requerimiento?**, verifica que es la acción deseada y toca **Entregar**.
4. Lee **Entrega completa** o **Entrega parcial** y toca **Entendido**. Una entrega completa queda **Entregado**. En una parcial se descuenta lo que se entregó. Verifica el saldo en **Últimos movimientos** antes de intentar una segunda entrega: la demo no lleva de manera fiable un saldo acumulado por línea en entregas sucesivas.

[INSERTAR CAPTURA DE: Atender requerimiento — Productos a entregar, En preparación y Listo]

*Figura 35. La cantidad aprobada, el stock y el campo de entrega se comparan antes de mover inventario. Los botones de preparación y disponibilidad no registran una salida.*

[INSERTAR CAPTURA DE: ¿Entregar requerimiento? y Entrega completa]

*Figura 36. El cuadro avisa del descuento de stock; la respuesta confirma que el pedido quedó «Entregado». Para una entrega parcial, documenta el mensaje que aparece y la salida realmente registrada.*

#### Recibir una compra aprobada

1. Abre **Almacén → Recepción de compras**. En **Compras por recibir**, selecciona el número `COM-…`. Si aparece **No hay compras aprobadas pendientes de recepción.**, verifica primero la aprobación en Gerencia. También puedes abrir una compra aprobada desde **Pendientes**.
2. En **Recepción de compra**, verifica proveedor, comprobante y total. En **Cantidades recibidas**, compara **Pedido** con **Recibido** y reemplaza el valor propuesto por las unidades efectivamente recibidas. Escribe `0` si no recibiste esa línea. No ingreses una cantidad mayor que la pedida.
3. Toca **Confirmar recepción** y después **Confirmar**. En **Recepción registrada**, pulsa **Entendido**. La compra queda **Recibido** y el inventario aumenta solo por las cantidades recibidas.
4. Revisa la **Entrada** con ese número en **Inventario → Ficha de producto → Últimos movimientos**. Si hubo faltantes, anótalos antes de confirmar: la compra sale de la lista por recibir incluso si registraste menos unidades.

[INSERTAR CAPTURA DE: Compras por recibir — selección por número]

*Figura 37. La hoja muestra compras aprobadas para recepción. El número y el proveedor permiten confirmar qué documento estás abriendo.*

[INSERTAR CAPTURA DE: Recepción de compra — Cantidades recibidas y ¿Confirmar recepción?]

*Figura 38. La cantidad pedida sirve de referencia al escribir lo recibido. El cuadro confirma que esas cantidades, y no las originales del pedido, actualizarán el stock.*

[INSERTAR CAPTURA DE: Recepción registrada y Ficha de producto — movimiento de Entrada]

*Figura 39. La respuesta confirma el registro de la recepción. En la ficha, la entrada con el mismo número permite comprobar las unidades que se sumaron.*

### 4.6 Control de Activo

#### Consultar un vehículo o equipo

1. Como **Conductor**, **Mecánico** o **Gerente**, abre **Control de Activo**. Elige **Vehículos** o **Equipos**.
2. Toca la tarjeta para abrir **Ficha del activo**. Verifica placa o código, estado, kilometraje y datos de vencimiento. Para un vehículo con actividad, consulta **Últimos viajes** y **Últimos combustibles**.
3. Para practicar con un vehículo, puedes usar `ABC-123` si está libre para la demo. Busca el estado **Disponible** para iniciar un viaje o **En ruta** para reportar el retorno. La ficha y la lista muestran las acciones según el estado.

[INSERTAR CAPTURA DE: Control de Activo — Vehículos y Equipos; Ficha del activo]

*Figura 40. El selector separa los tipos de activo. La ficha confirma placa o código y estado antes de usar los botones de viaje o combustible.*

#### Registrar salida

1. En la tarjeta del vehículo disponible toca **Salida**, o **Registrar salida** en su ficha. En **Salida de vehículo**, completa **Destino o despacho vinculado** y **Km inicial**. Verifica el kilometraje propuesto antes de iniciar.
2. Marca los cinco puntos del **Checklist de seguridad** a medida que los compruebas: **Llantas en buen estado**, **Luces y señalización**, **Frenos**, **Documentos vigentes** y **Vehículo detenido**.
3. Toca **Iniciar viaje**. Revisa placa, kilometraje y destino en **¿Iniciar viaje?** y pulsa **Iniciar**. El activo cambia a **En ruta** y queda disponible la acción **Retorno**.

[INSERTAR CAPTURA DE: Salida de vehículo — Checklist de seguridad y ¿Iniciar viaje?]

*Figura 41. El botón se habilita al completar destino y checklist. El cuadro muestra qué vehículo inicia el viaje y con qué kilometraje.*

#### Registrar retorno

1. En el vehículo **En ruta**, toca **Retorno** o **Registrar retorno**.
2. Escribe **Km final** igual o mayor que **Km inicial**. En **Incidencias**, elige **Ninguna**, **Falla mecánica** o **Accidente**, y agrega **Observaciones** si corresponde.
3. Toca **Finalizar viaje**. En **¿Finalizar viaje?**, verifica distancia e incidencia y toca **Finalizar**. Si elegiste **Ninguna**, vuelve a **Disponible**. Si registraste otra opción, queda **Fuera de servicio**.

[INSERTAR CAPTURA DE: Retorno de vehículo — Km final, Incidencias y ¿Finalizar viaje?]

*Figura 42. El kilometraje inicial y el final permiten comprobar la distancia. La incidencia elegida determina el estado del vehículo al cerrar el viaje.*

#### Registrar combustible

1. En la tarjeta toca **Combustible** o, en la ficha, **Registrar combustible** cuando esté disponible.
2. En **Registro de combustible**, verifica **Km actual** y completa **Galones**, **Monto (S/)** y **Grifo**. Los galones deben ser mayores a cero.
3. Toca **Guardar y calcular rendimiento**. En **Combustible registrado**, lee el resultado y pulsa **Entendido**. Si hay una carga anterior con un kilometraje menor, se muestra el rendimiento en km/gal; si no, se registra la carga sin ese cálculo.
4. Para comprobarlo, abre **Ficha del activo → Últimos combustibles**. Las leyendas de foto en salida, retorno y combustible son simuladas; no tienes que adjuntar una imagen.

[INSERTAR CAPTURA DE: Registro de combustible y Combustible registrado]

*Figura 43. La primera vista muestra las unidades de cada campo. El mensaje posterior indica si se calculó el rendimiento o si se registró la carga sin cálculo.*

### 4.7 Finanzas

1. Como **Gerente** o **Administración**, abre **Finanzas**. Lee **Por pagar**, **Por cobrar**, **Saldo de caja** y **Documentos vencidos** en la parte superior.
2. Toca **Por pagar** o **Por cobrar**. Busca visualmente la tarjeta por número `FIN-…`, proveedor o cliente. Revisa importe, fecha de vencimiento y estado antes de tocar una acción. Por ejemplo, `FIN-0005` sirve para practicar un cobro si sigue pendiente.
3. Para un pago, toca **Registrar pago → Pagar**. Para un cobro, toca **Registrar cobro → Cobrar**. Si el importe o la referencia no corresponden, pulsa **Cancelar** en el diálogo. Las acciones se muestran para documentos no liquidados.
4. Comprueba **Pagado** o **Cobrado** en la tarjeta. Desliza hasta **Movimientos de caja** y busca el **Egreso** o **Ingreso** con el mismo número. Si la cuenta por cobrar está vinculada a una venta, también podrás verificarla en **Ventas → Cobradas** con la cuenta de Gerencia.

[INSERTAR CAPTURA DE: Finanzas — Por pagar, Por cobrar y Documentos vencidos]

*Figura 44. El resumen da una vista general. Las pestañas separan pagos de cobros, y el estado de la tarjeta ayuda a identificar qué registros requieren atención.*

[INSERTAR CAPTURA DE: ¿Registrar pago? y ¿Registrar cobro?]

*Figura 45. Cada cuadro muestra la referencia y el importe. «Pagar» registra un egreso y «Cobrar» un ingreso; cancelar conserva el estado anterior.*

[INSERTAR CAPTURA DE: Finanzas — documento Cobrado y Movimientos de caja]

*Figura 46. La tarjeta cobrada y el ingreso con el mismo número permiten verificar el resultado sin confundirlo con una transferencia real.*

### 4.8 Ventas

1. Como **Gerente**, entra en **Ventas**. Revisa **Ventas del mes** y **Por despachar**. Usa **Pendientes**, **Despachadas** y **Cobradas** para encontrar la venta.
2. En **Pendientes**, identifica el número, cliente, servicio e importe. Toca **Despachar** y confirma **Despachar**. Comprueba que la venta aparece en **Despachadas**. Para una práctica con los datos iniciales, `VEN-0004` tiene como referencia de cobro `FIN-0008`.
3. En **Despachadas**, toca **Cobrar** en la venta correcta. En **¿Registrar cobro?**, revisa el importe y confirma **Cobrar**.
4. Abre **Cobradas** para verificar el estado. Revisa **Finanzas → Movimientos de caja** para encontrar el ingreso. Si existe una cuenta vinculada, también queda **Cobrado** en **Por cobrar**. No repitas el cobro en Finanzas: basta comprobar su estado allí.

[INSERTAR CAPTURA DE: Ventas — Pendientes y ¿Despachar venta?]

*Figura 47. El número y el cliente identifican el servicio antes de confirmar su despacho. Tras la acción, la tarjeta se busca en «Despachadas».*

[INSERTAR CAPTURA DE: Ventas — Despachadas, ¿Registrar cobro? y Cobradas]

*Figura 48. «Cobrar» aparece después del despacho. La última vista muestra dónde verificar que el mismo registro ya quedó cobrado.*

### 4.9 Mantenimiento

1. Como **Mecánico** o **Gerente**, abre **Mantenimiento → Órdenes abiertas**. Revisa los resúmenes **Programados**, **En proceso** y **Costo del mes**. Identifica la orden por número `MNT-…` y verifica el activo y su descripción.
2. Si la orden está **Programado**, pulsa **Iniciar**. En **¿Iniciar mantenimiento?**, verifica el número y confirma **Iniciar**. Comprueba **En proceso** en la orden y **En mantenimiento** en **Control de Activo**.
3. En la orden **En proceso**, pulsa **Completar**. Escribe **Costo (S/)** y **Observaciones** cuando corresponda, y confirma **Completar**.
4. Ve a **Historial** para comprobar que quedó **Completado**. Abre la **Ficha del activo** para verificar la disponibilidad por separado: si quedan órdenes abiertas para el mismo activo, el mensaje de cierre puede decir que volvió a disponible, aunque siga **En mantenimiento**. Con los datos iniciales, `MNT-0001` y `MNT-0004` comparten `DEF-456`.

[INSERTAR CAPTURA DE: Mantenimiento — Órdenes abiertas y ¿Iniciar mantenimiento?]

*Figura 49. El número de orden y el activo permiten comprobar qué trabajo se inicia. La confirmación avisa que el activo pasará a «En mantenimiento».*

[INSERTAR CAPTURA DE: Completar mantenimiento — Costo (S/) y Observaciones; Mantenimiento — Historial]

*Figura 50. El cuadro reúne los datos del cierre. «Historial» permite verificar la orden completada; la disponibilidad real del activo se comprueba en su ficha.*

### 4.10 Dashboard

1. Como **Gerente**, abre **Dashboard**. En **Panel gerencial**, revisa **Asistencia registrada**, **Exactitud inventario**, **Vehículos con desviación** y **Adopción digital**. Son indicadores de la demo; la asistencia mostrada se basa en datos del dispositivo.
2. Desliza hacia **Compras vs. requerimientos** para ver las últimas cuatro semanas. Las compras están en soles y los requerimientos se cuentan; las barras muestran actividad relativa dentro de cada serie. No leas dos barras de igual altura como cantidades equivalentes.
3. Revisa **Aprobaciones pendientes** y toca una tarjeta para ver el detalle o **Ver todas las aprobaciones** para abrir la bandeja. En la sección **Finanzas**, usa **Ver todo** para abrir el módulo. La tarjeta superior **Por pagar** del panel resume compras aprobadas o recibidas; para conocer el saldo de cuentas usa **Finanzas**.
4. En **Alertas**, toca **Ver todas las alertas** cuando aparezca. **Stock bajo** lleva a fichas de producto; **Documentos por vencer** permite abrir la ficha del activo; en **Consumo de combustible**, toca **Revisado** si el aviso está sin leer. Para revisar importes de pagos y cobros, consulta el módulo **Finanzas**, ya que parte del resumen de **Alertas** es ilustrativo.

[INSERTAR CAPTURA DE: Dashboard — Panel gerencial, Compras vs. requerimientos y Aprobaciones pendientes]

*Figura 51. El panel separa indicadores, gráfico y tareas que requieren decisión. La leyenda del gráfico distingue importes de compras y cantidades de requerimientos.*

[INSERTAR CAPTURA DE: Alertas — Stock bajo, Consumo de combustible y Documentos por vencer]

*Figura 52. Las alertas se agrupan por tema. Abre una ficha si necesitas comprobar el producto o activo, o usa «Revisado» para marcar como leído un aviso de consumo pendiente.*

## 5. Continuar un proceso en otro equipo

1. Abre GAALDADI con la misma versión en dos dispositivos conectados. En el **equipo A**, entra como **Gerente** y aprueba un pedido **Solicitado** en **Aprobaciones**. Anota su número. Mantén la aplicación conectada para que se envíe el cambio.
2. En el **equipo B**, entra como **Almacenero**. Si ya estabas en la app, vuelve a **Inicio**, arrastra hacia abajo para actualizar y espera a que termine el indicador.
3. En el equipo B, abre **Almacén → Requerimientos por atender** y verifica el mismo número. En el equipo A puedes abrir **Requerimiento → Detalle de requerimiento** para comprobar el estado **Autorizado**.
4. Si quieres demostrar la entrega, hazla en el equipo B y verifica el estado después de actualizar en A. Haz una operación a la vez. La pantalla de éxito confirma la acción en el equipo que la registró; la comprobación de que llegó al otro equipo es encontrar el documento allí tras actualizar.

[INSERTAR CAPTURA DE: Detalle de requerimiento — Autorizado y Almacén — Requerimientos por atender en dos dispositivos]

*Figura 53. Los dos equipos muestran el mismo número después de actualizar. La lista de Almacén verifica que el segundo rol puede continuar el trámite.*

## 6. Preguntas frecuentes y solución de problemas

### 6.1 Acceso, navegación y tareas

| Situación | Qué hacer |
|---|---|
| **No puedo instalar el APK.** | Verifica que el archivo termina en `.apk`, corresponde a `v1.0.1-demo` y se descargó completo. Si Android bloqueó el origen, revisa el permiso de instalación para la aplicación de la que abriste el archivo. Si hay una versión instalada con firma distinta y el sistema pide desinstalar, comprueba primero que no quede asistencia pendiente. |
| **El IPA no abre o la app dejó de abrir en iPhone.** | El IPA original está sin firmar. Comprueba que tu iPhone está incluido en la firma y que esta sigue vigente; vuelve a firmar e instalar si venció. |
| **Veo “Correo o contraseña incorrectos”.** | Escribe el correo completo, revisa mayúsculas en la contraseña y usa el ojo solo para comprobarla en privado. Si aparece un mensaje de red, recupera la conexión y vuelve a intentar. |
| **No veo Consentimiento de datos.** | Si la cuenta ya aceptó, pasa directamente a Inicio. La demostración inicial usa `operario1` cuando aún está pendiente. Reinstalar en un equipo no cambia por sí solo lo que ya se aceptó en la cuenta compartida. |
| **No veo un módulo o un botón.** | Comprueba la cuenta en **Perfil**, el estado del documento y el rol indicado en la sección de esa tarea. Por ejemplo, **Aprobar** se ofrece a Gerencia para solicitudes pendientes; **Retorno** exige un viaje activo. |
| **Perdí la barra inferior o quiero empezar otra práctica.** | Toca **Regresar** hasta llegar a la pantalla general. Para repetir, abre un formulario nuevo, usa otro documento pendiente o cambia de cuenta según el rol. Eso no borra los registros previos. |
| **Pendientes está vacío, pero hice un pedido.** | La pestaña reúne tareas de Gerencia y Almacén. Para el solicitante, abre **Requerimiento → Todos** y busca el número. |
| **Un pedido o una compra no aparece en el otro equipo.** | Verifica Internet, versión, número y estado. Espera el envío en el equipo que cambió el registro, arrastra hacia abajo en **Inicio** del segundo equipo y vuelve a abrir el módulo. Una compra en **Borrador** no aparece en **Aprobaciones**. |
| **No veo el mismo historial de asistencia o las mismas notificaciones en dos teléfonos.** | Esas vistas se consultan desde el equipo. Los flujos que debes comparar entre equipos son los documentos operativos, como un requerimiento o compra. |
| **La asistencia está pendiente o no se puede enviar.** | Verifica la conexión, desactiva **Simular sin conexión** y pulsa **Sincronizar** con la cuenta que hizo la marca. Si falla, no desinstales ni borres los datos: vuelve a intentar con señal estable. |
| **Ya las marqué y quiero repetir ingreso y salida.** | **Asistencia completa** significa que el día ya tiene ambas marcas. Usa otra cuenta con una marca disponible para la práctica. |
| **No aparecen resultados en Inventario.** | Borra el buscador, toca **Todas** y apaga **Solo stock bajo**. Después escribe el nombre o el código; no necesitas usar el icono de escaneo. |
| **No aparece el rendimiento de combustible.** | Se necesitan dos cargas para el mismo vehículo y un kilometraje superior al de la anterior. La carga sin rendimiento se puede verificar en la ficha. |
| **Una orden se completó, pero el activo sigue en mantenimiento.** | Busca otras órdenes abiertas para ese activo. El cierre de una sola orden no siempre lo deja disponible. Comprueba el estado en **Ficha del activo**. |
| **El botón Ver PDF no descarga nada o no veo una solicitud de permiso.** | Las dos acciones son de demostración y terminan en un diálogo. La app no genera una boleta ni crea un trámite real. |

### 6.2 Restablecer datos de demo

Usa esta función solo cuando el grupo haya acordado reiniciar la práctica: intenta limpiar datos operativos **compartidos**, vuelve a cargar los ejemplos en el equipo y cierra sesión. También se intenta restablecer el consentimiento de la cuenta que ejecuta la acción; las marcas de asistencia ya enviadas se conservan en la nube. Las marcas que solo estaban en ese dispositivo pueden perderse.

1. Antes de empezar, avisa a quienes usan el entorno, evita que otros equipos sigan registrando cambios y sincroniza las marcas pendientes que quieras conservar.
2. Ve a **Perfil → Restablecer datos de demo**. En **¿Restablecer datos?**, toca **Cancelar** si solo querías ver el cuadro. Si el grupo decidió reiniciar, toca **Restablecer**.
3. Una vez que la app vuelva a **Acceso al sistema**, entra con Internet primero en el equipo restablecido. Si los datos operativos compartidos quedaron vacíos, ese equipo vuelve a cargar los ejemplos.
4. Comprueba un documento de ejemplo en ese equipo y luego en otro tras iniciar sesión o actualizar **Inicio**. Si ambos siguen viendo registros anteriores, no repitas el restablecimiento sin comprobar qué sigue compartido; consulta al responsable de la demo. Borrar los datos locales o reinstalar solo afecta al teléfono y, al entrar de nuevo, puede volver a descargar los registros compartidos existentes.

[INSERTAR CAPTURA DE: Perfil — Restablecer datos de demo y ¿Restablecer datos?]

*Figura 54. El cuadro distingue «Cancelar» de «Restablecer». Para documentar la acción basta abrir el diálogo y cancelarlo si el entorno sigue en uso.*

### 6.3 Comprobación corta para la entrega

Si estás evaluando la demo, recorre una tarea completa en vez de abrir módulos aislados. Por ejemplo: crea un pedido de materiales, anota el número, apruébalo con Gerencia, búscalo con Almacén en el segundo equipo y verifica la salida en inventario. En asistencia, comprueba que la marca existe mientras está pendiente y sigue visible tras el envío. Registra la cuenta, el número y el estado observado. Si un paso no coincide con el manual, anota en qué pantalla ocurrió y qué texto mostró la app; eso permite reproducir el caso sin repetir operaciones innecesarias.
