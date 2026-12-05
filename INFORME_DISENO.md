# Documento 1. Informe detallado de diseño UX/UI y prototipado

- **Proyecto final:** GAALDADI — Gestión integrada para operaciones mineras
- **Curso:** Herramientas de Prototipado (`100000S73T`) · 2026, Ciclo 2 Agosto
- **Carrera:** Ingeniería de Sistemas e Informática · Universidad Tecnológica del Perú
- **Versión analizada:** GAALDADI 1.0.1 (`1.0.1+2`), aplicación móvil para Android e iOS
- **Integrantes:** [Completar] · **Docente:** [Completar] · **Sección:** [Completar]

## 1. Introducción y alcance

### 1.1 Problema y propósito

GAALDADI reúne en una aplicación móvil procesos operativos que, en el escenario de partida del proyecto, se llevan en papel y hojas de cálculo. La dificultad de diseño aparece en los traspasos entre personas: quien solicita un repuesto necesita saber si fue autorizado; quien lo entrega necesita conocer el stock y la cantidad aprobada; y quien supervisa la operación necesita distinguir lo pendiente de lo ya resuelto. Si cada área conserva su propio registro, la gestión depende de comparar versiones y seguir el trámite por otras vías. En asistencia hay una condición adicional: perder la señal no debe impedir registrar la hora de llegada o salida.

El objetivo del prototipo es **hacer reconocible la siguiente acción de cada rol y visible el efecto de esa acción**. Por ejemplo, un requerimiento conserva su número al pasar de la solicitud a la autorización y al movimiento de almacén. En asistencia, la interfaz distingue el momento del registro del momento en que se envía. Estas decisiones permiten demostrar cómo la aplicación podría reducir consultas y retrabajo; esa reducción todavía no se ha medido con usuarios.

### 1.2 Público objetivo y contexto de uso

Los perfiles que siguen corresponden a los roles de la aplicación. Sus necesidades se deducen de las tareas representadas y son hipótesis de diseño; no provienen de entrevistas documentadas.

| Perfil | Tarea que modela el prototipo | Necesidad de interacción |
|---|---|---|
| Gerente | Consultar indicadores, aprobar requerimientos y compras, consultar Ventas, Finanzas y Mantenimiento. | Localizar excepciones y llegar al documento sin revisar toda la operación. |
| Administración | Preparar compras y registrar pagos o cobros. | Revisar proveedor, documento, montos y consecuencias antes de confirmar. |
| Almacenero | Atender requerimientos, recibir compras y consultar inventario. | Comparar lo solicitado con lo entregado o recibido y comprobar el movimiento resultante. |
| Operario | Marcar asistencia, solicitar materiales y consultar su seguimiento. | Acceder desde Inicio con pocos pasos y entender si el registro quedó en el equipo o fue enviado. |
| Conductor | Registrar salida, retorno y combustible. | Identificar el vehículo y saber qué campos y controles faltan para avanzar. |
| Mecánico | Iniciar y completar órdenes de mantenimiento. | Distinguir órdenes abiertas de completadas y reconocer el efecto sobre la disponibilidad del activo. |

El contexto de uso previsto combina oficina, almacén y trabajo en campo. La interfaz utiliza controles táctiles, textos en español, importes en soles y un acceso directo para asistencia. El ruido, el uso con guantes y la iluminación de campo son condiciones que conviene comprobar en una prueba situada; el prototipo no acredita que pueda utilizarse en todas ellas.

### 1.3 Qué se puede demostrar

La cuenta de Gerencia muestra **diez módulos**: **Dashboard**, **Aprobaciones**, **Compras**, **Requerimiento**, **Almacén**, **Control de Activo**, **Personal**, **Finanzas**, **Ventas** y **Mantenimiento**. El acceso y el consentimiento anteceden a estos módulos. **Inicio**, **Pendientes**, **Notificaciones** y **Perfil** son destinos de navegación general; **Pendientes** es una pestaña y **Aprobaciones** es una bandeja gerencial, aunque coinciden en parte para ese rol.

La entrega es un **prototipo funcional de alta fidelidad**: las acciones principales cambian estados y datos, y los registros operativos pueden verse en otro dispositivo después de la sincronización. La asistencia es el único flujo diseñado explícitamente para continuar sin conexión, con guardado local y cola visible. Las boletas PDF y las solicitudes de permiso son simulaciones; las referencias a fotografías, ubicación y escaneo no corresponden a funciones operativas en esta versión. Los pagos y cobros registran movimientos internos y no ejecutan transferencias. Los indicadores se calculan con datos de la demo; no representan resultados de una operación minera observada.

## 2. Fundamentación teórica y aplicación del sílabo

### 2.1 Unidad 1 · Baja y media fidelidad: modelar antes de detallar

Un prototipo es una representación que permite examinar una solución antes de comprometerse con su implementación definitiva. La fidelidad depende de **qué se quiere validar**: estructura, navegación, apariencia o comportamiento. Para GAALDADI, definir quién inicia, autoriza y cierra un requerimiento es un problema de arquitectura de información; decidir el color del estado es un problema visual posterior. En cambio, distinguir guardado local de sincronización completada requiere probar comportamiento, no solo composición.

| Representación | Aplicación al caso GAALDADI | Qué habría permitido comprobar |
|---|---|---|
| *Sketching*, wireframe en papel o maqueta de cartón/papel interactivo | Ensayar la ubicación de **Marcar asistencia** y **Nuevo requerimiento**. En una maqueta de papel interactivo, se sustituye la tarjeta de asistencia tras cada toque para representar ingreso, salida y registro completo. | Primer clic, interpretación del rótulo y orden de lectura, sin invertir tiempo en branding ni servicios de datos. |
| Storyboard o storyboard digital | Representar el pedido de lentes desde Planta hasta la entrega física. El contexto y el cambio de actor quedan fuera de lo que se ve en una sola pantalla. | Quién necesita el número de solicitud, en qué momento cambia la responsabilidad y dónde se requiere retroalimentación. |
| Wireframe estático en un medio digital | Esquematizar encabezado, accesos rápidos, lista de módulos y barra inferior de **Inicio**. | Densidad visual y diferencia entre navegación principal, atajos y módulos. |
| Wireframe interactivo de media fidelidad | Enlazar **Categoría → Productos → Datos → ¿Enviar requerimiento? → Requerimiento enviado**, incluyendo volver y cancelar. | Si el usuario entiende el orden, si encuentra cómo corregir una cantidad y si sabe dónde consultar el estado después de enviar. |
| Diagrama de flujo | Incorporar condiciones: consentimiento pendiente, aprobación o rechazo, disponibilidad de stock y conexión. | Detectar ramas sin salida, acciones que no pertenecen al rol y estados transitorios que necesitan un mensaje. |

El repositorio e historial revisados no contienen bocetos, maquetas tempranas ni un archivo de una herramienta visual que permitan atribuirles una autoría o fecha. El siguiente storyboard y el mapa de la sección 4 son **reconstrucciones de análisis de la versión implementada**. El guion y la pauta de observación documentan cómo se aplican las técnicas del sílabo sin dar por realizadas pruebas ni etapas sin evidencia.

**Storyboard reconstruido: pedido de lentes de seguridad**

| Escena | Contexto y objetivo | Interfaz y señal que permiten avanzar |
|---|---|---|
| 1. Falta de material en Planta | Un operario necesita lentes para continuar una tarea. | En **Inicio**, identifica **Nuevo requerimiento** como entrada directa y elige **EPP**. |
| 2. Preparación del pedido | Debe indicar cantidad, destino y prioridad. | **Productos** muestra la cantidad elegida; **Datos** reúne el contexto y presenta el resumen antes de enviar. |
| 3. Traspaso a Gerencia | El operario necesita una referencia y Gerencia debe tomar una decisión. | **Requerimiento enviado** entrega un número `REQ-…`; **Aprobaciones** muestra el documento mientras está **Solicitado**. |
| 4. Entrega en Almacén | El almacenero comprueba cuánto puede entregar. | **Atender requerimiento** pone la cantidad y el stock en la misma vista; la confirmación anticipa el descuento. |
| 5. Cierre verificable | Se necesita comprobar el resultado desde cada área. | **Detalle de requerimiento** muestra el estado y **Ficha de producto** vincula la salida con el número del requerimiento. En otro equipo, se comprueba tras refrescar. |

### 2.2 Unidad 2 · Alta fidelidad: jerarquía, Gestalt y usabilidad

La alta fidelidad visual se materializa en la identidad GAALDADI, la escala Poppins, los iconos Material y las superficies, estados y formularios del tema. La fidelidad de interacción añade navegación funcional, selectores, confirmaciones, validaciones y persistencia. Flutter es el medio verificable con el que se construyó esa interfaz: los bloques, estilos, iconos y recursos gráficos se componen en las vistas reales. La identidad visual se integra mediante PNG del proyecto; no se atribuye su elaboración a una herramienta de diseño específica.

| Principio de Gestalt | Aplicación observable | Riesgo que ayuda a detectar |
|---|---|---|
| Proximidad | **Ficha de producto** agrupa stock, mínimo y máximo cerca de la identificación del producto. En **Nueva compra**, subtotal, IGV y total se leen como un bloque. | Separar una cifra de su etiqueta o unidad obliga a reconstruir su significado. |
| Semejanza | Los accesos de **Módulos** usan la misma estructura; las etiquetas de estado conservan su forma de píldora. | Dar a una etiqueta informativa el mismo aspecto y comportamiento que a un filtro seleccionable puede confundir. |
| Región común | `AppCard` delimita zonas como **Acceso al sistema**, el resumen de pedido y los indicadores del Dashboard. | Anidar muchas superficies similares o sin separación reduce la capacidad de escaneo. |
| Continuidad | `StepIndicator` une pasos numerados; `StatusTimeline` alinea los hitos en vertical. | Si se muestran etapas alcanzadas y etapa actual con la misma señal, la posición exacta puede perder claridad. |
| Figura y fondo | El cuadro de confirmación concentra la decisión y atenúa la pantalla que le da contexto. El encabezado blanco sobre azul marino separa la orientación del contenido. | Una acción destructiva con la misma prioridad visual que su alternativa aumenta el riesgo de confirmación involuntaria. |

La interfaz emplea **reconocimiento antes que recuerdo**: los nombres de los módulos, los números de documento y las etiquetas de estado mantienen el contexto al cambiar de pantalla. El **control del usuario** se apoya en **Atrás**, los botones de cancelación y los cuadros de confirmación. La **prevención de errores** se evidencia en el checklist que condiciona la salida de un vehículo y en la validación de cantidades de recepción. La **visibilidad del estado** se apoya en etiquetas persistentes, contadores y mensajes situados cerca de la tarea. Los casos donde esos principios no se cumplen del todo se registran en las secciones 5 y 6.

### 2.3 Unidad 3 · Interacción, Atomic Design y sistema de diseño

El sistema de diseño del prototipo tiene tres niveles identificables: **tokens** para valores compartidos, **componentes** reutilizables y **patrones de uso** que les dan significado. Un *UI Kit* proporciona piezas listas para componer, como los controles Material; el sistema de diseño se completa al indicar cuándo y por qué usar cada pieza. En GAALDADI, por ejemplo, el mismo lenguaje visual distingue avance de formulario, estado del negocio y carga. Son señales diferentes aunque puedan compartir colores.

**Atomic Design** se usa aquí como marco para describir la composición existente. Etiqueta, icono y botón son unidades pequeñas; el contador de cantidad y la fila de datos son composiciones; una lista de acciones o un bloque gerencial reúne varias piezas; `AppPage` funciona como plantilla que da lugar a pantallas concretas. No es una estructura de carpetas llamada «átomos» o «moléculas». Material 3 es la referencia empleada en el tema; este informe complementa aquella base con el significado específico de los patrones GAALDADI.

La microinteracción se documenta por **disparador, regla, retroalimentación y cambio de estado**. Así, al pulsar `+` se actualiza una cantidad, el control respeta sus límites y el resumen refleja el conjunto elegido. La misma pauta permite evaluar un cambio no visible de inmediato, como el envío de asistencia. Los tiempos observables en el código y la ausencia de curvas personalizadas se explican en la sección 5.

### 2.4 Unidad 4 · Documentación, evaluación y presentación

Este informe combina mapa de navegación, inventario de componentes, pies de captura y referencias al código. El objetivo es que otro integrante pueda ubicar una decisión, reproducir el estado que la demuestra y discutir una mejora con el mismo vocabulario. La historia del proyecto se sustenta en cambios del repositorio; las propuestas de prueba distinguen observaciones cualitativas, mediciones cuantitativas y verificaciones funcionales. Para la defensa se propone presentar una historia de trabajo completa —pedido, decisión y entrega— y luego una excepción —asistencia sin conexión—, en lugar de recorrer la lista de módulos sin contexto.

## 3. Sistema de diseño de GAALDADI

### 3.1 Identidad y paleta

La marca utiliza el azul marino `#14305C` con el símbolo blanco en el ícono y la pantalla de arranque. El nombre visible en el lanzador es **GAALDADI**. En acceso, `BrandLogo` usa la variante horizontal para fondo oscuro en el encabezado (36 de alto) y la vertical para fondo claro en el cuerpo (156). En el pie de **Perfil** muestra solo el símbolo para fondo claro —el recurso `symbol_on_light.png`— a 44 de alto. Los tamaños corresponden a píxeles lógicos de la interfaz. `BrandLogo` conserva la proporción de la imagen y declara «GAALDADI» como etiqueta semántica.

[INSERTAR CAPTURA DE: GAALDADI — ícono en el lanzador y pantalla de arranque]

*Figura 1. Composición de dos momentos: el nombre y el ícono en el lanzador, y el símbolo blanco durante el arranque. La repetición del símbolo sobre azul marino da continuidad visual al paso del sistema operativo a la aplicación.*

**Tokens base y semánticos**, tal como se declaran en `AppColors`:

| Token | HEX | Función y uso observado |
|---|---|---|
| `navy` | `#14305C` | Identidad: encabezados, arranque y fondo de mensajes informativos transitorios. |
| `primary` | `#1E4E9C` | Acción principal por defecto, focos, selecciones y ciertos estados del proceso. |
| `primarySoft` | `#E3ECFA` | Superficies de énfasis suave, como la fecha de Inicio y fondos de elementos informativos. |
| `accent` | `#F2B705` | Énfasis de marca: franja de la tarjeta de acceso y avatar de encabezado con texto oscuro. |
| `success` | `#1E7B4A` | Confirmación y estados favorables: **Autorizado**, **Recibido**, **Disponible**, entre otros. |
| `error` | `#C62828` | Errores de entrada, estados adversos, alertas y acciones destructivas con esa variante. |
| `warning` | `#B35F12` | Atención, espera o actividad: **Pendiente**, **Programado**, **En ruta**, entre otros. |
| `background` | `#F3F5F9` | Fondo claro general sobre el que se separan las tarjetas. |
| `text` | `#1D2B36` | Texto principal y cifras. |
| `textSecondary` | `#55687A` | Dato auxiliar, pistas de campo y etiquetas secundarias. |
| `border` | `#D5DEEA` | Contornos y separadores; algunos usos aplican opacidad. |
| `white` | `#FFFFFF` | Superficies, texto de encabezado y botones sobre fondos oscuros. |

**Identificación visual de módulos y accesos en Inicio** (`_moduleInfo`):

| Módulo | Token y HEX | Icono (`Icons`) |
|---|---|---|
| Dashboard | `dashboard` · `#AD1457` | `insights` |
| Aprobaciones | `primary` · `#1E4E9C` | `fact_check_outlined` |
| Compras | `compras` · `#1E4E9C` | `shopping_cart_outlined` |
| Requerimiento | `requerimiento` · `#0E7C86` | `assignment_outlined` |
| Almacén | `almacen` · `#1E7B4A` | `warehouse_outlined` |
| Control de Activo | `activo` · `#B35F12` | `local_shipping_outlined` |
| Personal | `personal` · `#2E6DA4` | `badge_outlined` |
| Finanzas | `finanzas` · `#8A6510` | `account_balance_outlined` |
| Ventas | `ventas` · `#6C4BA0` | `trending_up` |
| Mantenimiento | `mantenimiento` · `#5E6B76` | `build_outlined` |

Los colores tienen un papel contextual. El azul estabiliza la orientación y la acción principal; el verde sugiere resultado favorable y el rojo atrae atención hacia un problema o una acción crítica. Estas asociaciones son convenciones de interfaz, no efectos psicológicos medidos. Como varios módulos y estados comparten colores, **el nombre y el icono identifican el módulo; el texto de la etiqueta identifica su estado**. Un acento verde de **Almacén** no significa que el trámite esté completado.

### 3.2 Tipografía, composición y contraste

La familia declarada y empaquetada localmente es **Poppins**, con archivos TTF para los pesos 400 (Regular), 500 (Medium), 600 (SemiBold) y 700 (Bold). La siguiente escala documenta `AppText` y dos reglas del tema. Las pantallas también tienen tamaños locales —por ejemplo, navegación inferior de 11 y etiquetas de gráfico de 9.5–10—, de modo que la tabla es una base de jerarquía y no una regla aplicada a todo el producto.

| Estilo | Tamaño lógico / peso | Intención |
|---|---|---|
| `AppText.header` | 22 / 600 | Título de pantalla blanco sobre azul marino. |
| `AppText.section` | 18 / 600 | Agrupación visible de una sección, como **Accesos rápidos**. |
| `AppText.body` | 16 / 400 | Lectura principal. |
| `AppText.bodySmall` | 14 / 400 | Descripción o información secundaria. |
| `AppText.label` | 13 / 500 | Etiqueta de formulario o dato auxiliar. |
| `AppText.amount` | 22 / 600 | Destacar montos o cifras; `KpiCard` compone su propio estilo de valor. |
| `AppText.caption` | 12 / 400 | Contexto breve. |
| Botones del tema | 16 / 500 | Texto de acción. |
| Pista y etiqueta de entrada | 14 / 400 y 13 / 500 | Distinguir ejemplo de entrada y nombre del dato. `FieldLabel` conserva la etiqueta visible. |

La composición es móvil: muchas vistas usan margen lateral de 16; `AppCard` redondea a 12; los campos y botones del tema a 8; los `StatusChip` a 20. El paso de categorías del requerimiento usa una rejilla de dos columnas con separaciones de 10. Los indicadores de Almacén y Dashboard se disponen por pares con ancho compartido. Son reglas verificables de composición; espaciados, radios y escalas aún combinan valores compartidos con decisiones locales.

**Revisión puntual de contraste.** Se estimaron relaciones a partir de los HEX declarados, con la fórmula de luminancia relativa de WCAG. Para un fondo teñido se compuso el color al 12 % sobre blanco, como en etiquetas sobre `AppCard`. El criterio AA para texto normal de WCAG 2.2 (4.5:1) sirve aquí como referencia de revisión visual; el cálculo no sustituye una auditoría en dispositivos ni la evaluación con tecnologías de asistencia.

| Combinación de la interfaz | Contraste aprox. | Lectura de diseño |
|---|---:|---|
| Blanco `#FFFFFF` sobre `navy` | 13.07:1 | Diferencia clara en el encabezado. |
| Blanco sobre `primary` | 8.00:1 | Texto de la acción principal legible en su estado activo. |
| `text` sobre `background` | 13.26:1 | Jerarquía clara para contenido principal. |
| `textSecondary` sobre `background` | 5.27:1 | Cumple el umbral de referencia de contraste; el tamaño pequeño sigue siendo un riesgo independiente. |
| `text` sobre `accent` | 7.96:1 | Conveniente para las iniciales oscuras del avatar. Blanco sobre el mismo amarillo daría 1.82:1. |
| `warning` sobre el tinte de `StatusChip` | 3.95:1 | Por debajo del umbral para texto normal. Priorizar esta variante para ajustes y nueva medición. |
| `success` sobre el tinte de `StatusChip` | 4.47:1 | Ligeramente por debajo de 4.5:1 en esta combinación; no asumir que el verde cumple por defecto. |
| `border` sobre blanco | 1.36:1 | Útil como separador suave, pero insuficiente como única señal de un control cuando el contorno sea necesario para identificarlo. Revisar foco y borde en contexto. |

En iconografía, los accesos principales combinan imagen y rótulo: casa para **Inicio**, campana para **Notificaciones**, camión para **Control de Activo**, herramienta para **Mantenimiento**. Los controles sin texto se deben revisar de forma individual. `AppHeader` declara `Regresar` y `Menú` como ayudas; el ojo de contraseña cambia de glifo pero no declara un `tooltip` propio. El icono de huella en **Personal** representa asistencia y no una validación biométrica.

[INSERTAR CAPTURA DE: Inicio — Accesos rápidos, Módulos y barra inferior]

*Figura 2. El saludo y el rol orientan; los tres accesos rápidos priorizan tareas frecuentes; las filas de módulos repiten icono, título y subtítulo, y la navegación inferior permanece separada. La composición muestra proximidad, semejanza y reconocimiento por texto e icono.*

### 3.3 Catálogo de componentes reutilizables

| Componente | Nivel de composición y función | Variantes o reglas reales |
|---|---|---|
| `BrandLogo`, `AvatarCircle` | Identidad de producto y persona, respectivamente. | Logo horizontal, vertical o símbolo, para fondo claro u oscuro; avatar con iniciales. |
| `FieldLabel`, `SectionTitle` | Etiquetado de controles y encabezado de sección. | `FieldLabel` puede señalar obligatoriedad; `SectionTitle` admite una acción o contador a la derecha. |
| `PrimaryButton`, `SecondaryButton` | Acción dominante y acción complementaria. | Elevado relleno por defecto y contorneado respectivamente. El primario tiene mínimo de 52 de alto en el tema; el secundario reutilizable configura mínimo de 44. El primario puede bloquear el toque y mostrar carga. |
| `AppTextField`, `AppDropdown<T>`, `AppDateField` | Entradas etiquetadas para texto/número, selección y fecha. | Teclado contextual, pista o icono según configuración; borde primario de foco y variante de error en campos temados. La etiqueta de obligatorio no demuestra por sí sola validación ni persistencia. |
| `StatusChip` | Etiqueta de estado, no control de navegación. | Texto de 11 o 12 con fondo al 12 %. Azul para **Solicitud** o **Listo**; verde para **Entregado** o **Disponible**; rojo para **Rechazado** o **Vencido**; ámbar para **Pendiente** o **En mantenimiento**. |
| `QuantityStepper`, `InfoRow` | Bloques pequeños de edición y lectura. | `−`, valor y `+`, con límites configurables; pareja etiqueta–valor para detalles y resúmenes. |
| `AppCard`, `ModuleTile`, `KpiCard` | Superficies y bloques compuestos. | Tarjeta blanca con opción de franja de color o toque; fila de módulo con icono, subtítulo, contador opcional y chevrón; indicador con icono, cifra, etiqueta y pista opcional. |
| `StepIndicator`, `StatusTimeline` | Patrón de progreso en formulario y seguimiento del trámite. | El primero numera pasos y marca los alcanzados; la segunda usa hitos verticales y marcas verdes. Son informativos, no botones de salto. |
| `EmptyState`, `OfflineBanner` | Estados sin contenido y condición de conexión de la demo. | Mensaje e icono, con acción opcional en el vacío; aviso en franja con opción de sincronizar cuando se le proporciona esa acción. |
| `showConfirmDialog`, `showToast` | Patrones compartidos de decisión y respuesta. | Diálogo con confirmación verde o roja según la variante y cancelación; `SnackBar` flotante azul marino o rojo según el caso. |
| `AppHeader`, `AppPage` | Encabezado y plantilla de pantalla. | Título, usuario, menú o regreso según el nivel y acción de cabecera opcional; cuerpo flexible y posible barra inferior de pantalla. |

La guía de uso que se deriva de este catálogo es: reservar la acción de mayor peso para la tarea actual; confirmar cambios con consecuencias sobre stock, caja o disponibilidad; usar `StatusChip` para información y filtros o pestañas para selección; mostrar un siguiente paso en un estado vacío cuando exista. Para mantener la consistencia en nuevas versiones, conviene registrar qué token o componente cambia, revisar sus pantallas consumidoras y actualizar las capturas con la versión correspondiente. En el repositorio, el tema y los widgets se versionan con el producto; no hay una librería de diseño publicada con versionado independiente.

## 4. Arquitectura de información y flujos de usuario

### 4.1 Mapa de navegación

`RootGate` selecciona `LoginScreen`, `ConsentScreen` o `HomeShell` según exista un usuario y haya aceptado. `HomeShell` mantiene las cuatro pestañas en un `IndexedStack`. Desde **Inicio**, el módulo se abre mediante una ruta hacia la vista correspondiente; el encabezado de una subpantalla ofrece **Regresar**. El cambio entre pestañas conserva sus subárboles; el ingreso en un módulo es un recorrido de mayor profundidad. La arquitectura combina un nivel permanente de orientación y otro de decisión por contexto.

```text
Acceso al sistema
 ├─ ¿Olvidaste tu contraseña? → Revisa tu correo (si se acepta la solicitud)
 └─ Ingresar → ¿Consentimiento pendiente?
              ├─ Sí → Consentimiento de datos → Acepto y continúo
              └─ No → Inicio

Inicio
 ├─ Accesos rápidos → Marcar asistencia | Nuevo requerimiento | Pendientes
 ├─ Módulos de Gerencia
 │   ├─ Dashboard → Aprobaciones | Alertas | Finanzas | detalles
 │   ├─ Aprobaciones → Detalle de requerimiento | Detalle de compra
 │   ├─ Requerimiento → Nuevo requerimiento | Detalle de requerimiento
 │   ├─ Compras → Registro de compras → Nueva compra | Detalle de compra
 │   ├─ Almacén → Inventario → Ficha de producto → Solicitar compra
 │   │          → Requerimientos por atender → Atender requerimiento
 │   │          → Recepción de compras → Compras por recibir → Recepción de compra
 │   ├─ Control de Activo → Vehículos | Equipos → Ficha del activo
 │   │                   → Salida de vehículo | Retorno de vehículo | Registro de combustible
 │   ├─ Personal → Marcar asistencia | Mis horas | Mis boletas
 │   ├─ Finanzas → Por pagar | Por cobrar + Movimientos de caja
 │   ├─ Ventas → Pendientes | Despachadas | Cobradas
 │   └─ Mantenimiento → Órdenes abiertas | Historial
 └─ Barra inferior → Inicio | Pendientes | Notificaciones | Perfil
```

| Rol y cuentas de ejemplo | Módulos visibles en Inicio |
|---|---|
| Gerente · `gerente` | Los diez del mapa. |
| Administración · `admin` | Compras, Requerimiento, Personal, Finanzas. |
| Almacenero · `almacen` | Almacén, Requerimiento, Personal. |
| Operario · `operario1`, `operario2`, `operario3` | Requerimiento, Personal. |
| Conductor · `conductor1`, `conductor2` | Control de Activo, Requerimiento, Personal. |
| Mecánico · `mecanico` | Mantenimiento, Control de Activo, Requerimiento, Personal. |

La personalización reduce opciones según la actividad de cada perfil. No equivale a autorización granular en la nube: las reglas del prototipo dan acceso a los datos de negocio a usuarios autenticados. El mapa muestra entradas principales; por ejemplo, **Solicitar compra** desde una ficha de producto también abre el formulario con ese producto precargado, aunque **Compras** no figure como módulo del almacenero. En **Pendientes**, Gerencia ve solicitudes por aprobar y Almacén ve trabajo por atender o recibir. Para los demás perfiles esta pestaña puede quedar vacía aunque sus requerimientos se puedan consultar en el módulo correspondiente.

### 4.2 Acceso, consentimiento, orientación y salida

1. En **Acceso al sistema**, el usuario identifica el formulario por su título, las etiquetas **Correo electrónico** y **Contraseña**, y el botón **Ingresar**. Hay un control para revelar u ocultar la contraseña, un enlace de recuperación y mensajes en la misma tarjeta si faltan datos o el ingreso falla.
2. Si el consentimiento está pendiente —por ejemplo, en `operario1` con su perfil inicial— se abre **Consentimiento de datos**. El contenido usa iconos y bloques para separar las finalidades, y **Acepto y continúo** permanece deshabilitado hasta que se marca la casilla. La referencia a la Ley 29733 forma parte del diseño mostrado; no constituye una auditoría de cumplimiento. El texto menciona fotografía y ubicación, capacidades que esta demo no registra de forma operativa.
3. En **Inicio**, el saludo, el rol, el área y la fecha contextualizan la sesión. Los módulos cambian por rol y los accesos rápidos ofrecen rutas más cortas a tareas comunes. **Perfil** conserva nombre, usuario y área; las opciones de ayuda y credenciales abren información. **Cerrar sesión** solicita confirmación.

[INSERTAR CAPTURA DE: Acceso al sistema]

*Figura 3. El logo sobre azul marino y la tarjeta de acceso separan la marca de la acción. Las etiquetas de campo, el ojo de contraseña y la recuperación bajo el botón hacen visible cómo completar el ingreso o recuperarse de un problema.*

[INSERTAR CAPTURA DE: Consentimiento de datos — Acepto y continúo antes y después de marcar la casilla]

*Figura 4. Dos estados del mismo botón muestran la relación directa entre la casilla de tratamiento de datos y la posibilidad de continuar. Permiten examinar la prevención y si la condición se entiende sin depender del cambio de color.*

[INSERTAR CAPTURA DE: Perfil — tarjeta de usuario y pie GAALDADI 1.0.1 · demo]

*Figura 5. Nombre, rol, área y usuario se agrupan en una tarjeta; el símbolo institucional y la versión se sitúan en el pie. La agrupación facilita verificar con qué cuenta se está demostrando un flujo y la versión de la evidencia.*

### 4.3 Personal y asistencia sin conexión

1. **Marcar asistencia** se abre desde **Inicio** o desde **Personal**. La vista muestra reloj y paneles de **Ingreso** y **Salida**. Según el registro del día, ofrece **Marcar ingreso**, **Marcar salida** o **Asistencia completa** sin acción disponible.
2. Al activar **Simular sin conexión**, aparece el aviso de guardado en el equipo. Una marca válida queda registrada con la hora del dispositivo. El aviso, el contador de pendientes y **Últimos registros** permiten reconocer que el trabajo se guardó aunque aún no se envíe.
3. Para la demostración se desactiva el interruptor y se pulsa **Sincronizar** con conexión disponible. El control pasa a **Enviando…**; tras el envío, el contador se recalcula y se oculta la tarjeta de pendientes cuando llega a cero. Si falla, la marca queda para reintentar. La asistencia enviada pertenece a su usuario, y el historial visible se lee del equipo; no es un tablero de asistencia de todas las personas.
4. **Mis horas** organiza días, horas normales, horas extras y detalle por día. **Mis boletas → Ver PDF** abre un diálogo de vista previa simulada. **Solicitar permiso u hora extra** abre una confirmación de ejemplo y no crea un trámite persistente.

[INSERTAR CAPTURA DE: Marcar asistencia — Simular sin conexión, aviso y registro pendiente]

*Figura 6. La franja «Sin señal», la marca del día y la tarjeta de registros pendientes comunican dos hechos distintos: el equipo guardó la hora y el envío está pendiente. El icono y las frases explícitas evitan depender del rojo como única señal.*

[INSERTAR CAPTURA DE: Marcar asistencia — sincronización y Últimos registros]

*Figura 7. Comparación de la acción «Enviando…» con el resultado posterior. La marca sigue visible aunque desaparezca la tarjeta de pendientes; así se verifica el cambio de sincronización sin confundirlo con la eliminación del registro.*

[INSERTAR CAPTURA DE: Mis horas — Detalle por día y Mis boletas — Ver PDF]

*Figura 8. Dos vistas del módulo Personal: el detalle ordena información por fecha, mientras el diálogo de boleta declara la simulación en su contenido. El contraste entre ambas evidencias permite delimitar qué información es consultable y qué interacción solo se representa.*

### 4.4 Requerimiento, aprobación y salida de almacén

1. En **Nuevo requerimiento → Categoría**, el usuario selecciona **EPP**, **Insumos**, **Repuestos**, **Combustibles** o **Útiles**. La selección lleva a **Productos**. Allí se busca por nombre o código, se ajustan cantidades y se ve el total de productos y unidades elegidos.
2. **Siguiente** exige al menos un producto y lleva a **Datos**. La vista presenta **Área destino**, **Prioridad** (**Normal** o **Urgente**), **Fecha requerida**, **Motivo (opcional)** y resumen. **Atrás** permite revisar los pasos sin perder lo seleccionado. La fecha requerida es editable en el formulario pero no se transmite al guardar en esta versión.
3. **Enviar requerimiento** abre **¿Enviar requerimiento?** con cantidad, área y prioridad. Después de confirmar, **Requerimiento enviado** identifica el número generado y ofrece **Ver estado** o **Volver al inicio**. **Requerimiento → Detalle de requerimiento** muestra el estado y **Seguimiento**.
4. Gerencia encuentra el pedido **Solicitado** en **Aprobaciones** o **Pendientes**. Puede aprobar desde la bandeja o revisar el detalle y decidir allí. El rechazo solicita un motivo y el detalle lo muestra en lugar de la línea normal. Tras aprobar, el estado visible en el detalle es **Autorizado** y la solicitud deja de aparecer en la bandeja gerencial de espera.
5. Almacén abre **Requerimientos por atender → Atender requerimiento**. Puede marcar **En preparación** o **Listo**, o ajustar las cantidades y pulsar **Entregar y actualizar stock**. El diálogo explicita la consecuencia. Una entrega completa deja el estado **Entregado**. La entrega parcial registra la salida disponible sin marcar la solicitud como entregada; la versión actual no acredita acumulación correcta de entregas sucesivas sobre una misma línea.
6. En **Ficha de producto → Últimos movimientos**, la salida se asocia al mismo número de requerimiento. En otro equipo, el solicitante o el almacenero puede comprobar el estado operativo tras un nuevo acceso o un refresco. Las notificaciones de entrega se generan localmente, por lo que no deben usarse como prueba del traspaso entre dispositivos.

[INSERTAR CAPTURA DE: Nuevo requerimiento — Categoría, Productos y Datos]

*Figura 9. Tríptico de los pasos del formulario. La cuadrícula responde «qué necesito»; el contador acota la selección; y el último paso pone prioridad, destino y resumen cerca de la acción de enviar. Se evidencia divulgación progresiva y continuidad.*

[INSERTAR CAPTURA DE: Requerimiento enviado y Detalle de requerimiento — Seguimiento]

*Figura 10. El mismo número de documento aparece tras el envío y al abrir el detalle. El cierre con referencia persistente y la línea de seguimiento reducen la necesidad de recordar el trámite o repetir la consulta con otro rol.*

[INSERTAR CAPTURA DE: Aprobaciones — Requerimientos y Compras]

*Figura 11. Las dos secciones reúnen documentos accionables sin perder su tipo ni número. «Ver detalle» conserva la posibilidad de revisar evidencia antes de aprobar; se aprecia la arquitectura por tarea y la separación de acciones.*

[INSERTAR CAPTURA DE: Atender requerimiento — Productos a entregar y ¿Entregar requerimiento?]

*Figura 12. La cantidad editable, el stock a la vista y la confirmación del descuento muestran cómo se previene un movimiento involuntario. La misma evidencia permite comprobar que el botón describe el efecto que tendrá sobre el inventario.*

### 4.5 Compras, recepción e inventario

1. **Compras → Registro de compras** permite buscar por número, proveedor o comprobante y filtrar por estado. En **Nueva compra → Datos** se presentan proveedor, comprobante, propietario y responsable de gestión. **Fecha de emisión** es seleccionable en pantalla, pero no se envía al guardar; el selector de moneda muestra **Dólares**, aunque el valor real permanece en **Soles**.
2. En **Productos**, las líneas reúnen cantidad y precio unitario. **Revisar** presenta el proveedor, las líneas y la separación de subtotal, IGV (18 % según la regla de la demo) y total antes de confirmar. **Enviar a aprobación** produce una **Solicitud**; **Guardar borrador** guarda un **Borrador** como ruta alternativa.
3. En **Aprobaciones → Detalle de compra**, Gerencia revisa y aprueba o rechaza. En Almacén, **Recepción de compras** abre la hoja inferior **Compras por recibir**, con documentos aprobados. En **Recepción de compra** se ingresan cantidades y **Confirmar recepción** actualiza el stock solo con lo recibido, crea las entradas y deja la compra **Recibido**, aun si las cantidades fueron menores a las pedidas.
4. **Inventario** combina búsqueda por nombre o código, categorías y el interruptor **Solo stock bajo**. El punto y la cifra usan rojo para stock en o por debajo del mínimo, ámbar por encima del mínimo hasta 1.5 veces ese mínimo y verde por encima de ese tramo. Además del color se muestran cantidad, unidad y mínimo. **Ficha de producto** añade ubicación, límites, precio y hasta ocho movimientos recientes. **Solicitar compra** enlaza al registro de compras con ese producto precargado.

[INSERTAR CAPTURA DE: Nueva compra — Revisar]

*Figura 13. El resumen de productos, subtotal, IGV y total presenta el importe antes de registrar. «Enviar a aprobación» y «Guardar borrador» distinguen el compromiso inmediato de guardar un estado intermedio.*

[INSERTAR CAPTURA DE: Compras por recibir y Recepción de compra — Cantidades recibidas]

*Figura 14. La hoja inferior limita la selección a las compras aprobadas; el formulario compara cantidades antes de afectar stock. Se evidencia el patrón de selección contextual seguido de una decisión explícita sobre el registro.*

[INSERTAR CAPTURA DE: Inventario — Solo stock bajo y Ficha de producto — Últimos movimientos]

*Figura 15. El filtro y el semáforo facilitan encontrar productos que requieren atención; las cantidades y el mínimo explican la señal. Abrir la ficha permite seguir el número de documento hasta una entrada o salida, pasando del panorama al detalle.*

### 4.6 Control de Activo: salida, retorno y combustible

1. **Control de Activo** separa **Vehículos** y **Equipos**. En la tarjeta o **Ficha del activo** se reconoce el activo por placa o código, marca, modelo y estado. Las acciones cambian según la disponibilidad del vehículo.
2. En **Salida de vehículo**, se indica **Destino o despacho vinculado** como texto y **Km inicial**. **Checklist de seguridad** contempla llantas, luces y señalización, frenos, documentos vigentes y vehículo detenido. **Iniciar viaje** queda deshabilitado mientras falte el destino o algún ítem. El kilometraje se valida al intentar avanzar; la confirmación reúne placa, km y destino.
3. El inicio actualiza el viaje y el vehículo a **En ruta**, y habilita **Retorno**. En **Retorno de vehículo** se registran **Km final**, **Incidencias** y **Observaciones**. El kilometraje final no puede ser inferior al inicial. Si la incidencia es **Ninguna**, el activo vuelve a **Disponible**; si se reporta otra, queda **Fuera de servicio**.
4. **Registro de combustible** solicita **Km actual**, **Galones**, **Monto (S/)** y **Grifo**. Con una carga anterior y kilometraje superior, **Guardar y calcular rendimiento** muestra km/gal y puede generar una alerta local si cae más del 10 % frente al promedio del activo. Las leyendas de fotografía se presentan como simuladas; no hay captura de odómetro, comprobante ni seguimiento GPS en el flujo.

[INSERTAR CAPTURA DE: Salida de vehículo — Checklist de seguridad]

*Figura 16. Comparación con una casilla pendiente y con el checklist completo y destino ingresado. La diferencia de habilitación y el texto de ayuda muestran una restricción de interfaz que incorpora un requisito del negocio.*

[INSERTAR CAPTURA DE: Ficha del activo — En ruta y Retorno de vehículo]

*Figura 17. Estado y acción de retorno aparecen después de iniciar el viaje. El cambio contextual de la acción ayuda a identificar el siguiente paso sin mostrar a la vez operaciones que corresponden a momentos distintos.*

[INSERTAR CAPTURA DE: Registro de combustible y Combustible registrado]

*Figura 18. Campos con unidades y diálogo de resultado para un vehículo con carga previa. Comparar entrada y salida ayuda a entender qué datos alimentan el rendimiento y a distinguir un cálculo disponible de una carga sin referencia previa.*

### 4.7 Ventas, Finanzas y Mantenimiento

1. **Ventas** agrupa registros en **Pendientes**, **Despachadas** y **Cobradas**. Una venta pendiente como `VEN-0004` ofrece **Despachar** y pide confirmación. Se conserva su cuenta por cobrar `FIN-0008`; si una venta no tiene cuenta vinculada, el despacho puede crearla. **Cobrar** está disponible al estar despachada y, tras confirmarse, el registro pasa al conjunto **Cobradas**.
2. **Finanzas** presenta **Por pagar**, **Por cobrar**, **Saldo de caja** y **Documentos vencidos**. En la lista correspondiente, **Registrar pago** o **Registrar cobro** abre el diálogo de confirmación. Tras registrar un cobro se agrega un ingreso a **Movimientos de caja** y, si hay una venta vinculada, esta queda cobrada. El pago genera un egreso. El cambio de estado y el movimiento forman la evidencia de resultado.
3. **Mantenimiento** organiza **Órdenes abiertas** e **Historial**, con **Programados**, **En proceso** y **Costo del mes**. **Iniciar** cambia de **Programado** a **En proceso** y marca el activo **En mantenimiento**. **Completar** permite introducir costo y observaciones; la orden pasa a **Completado**. El activo vuelve a **Disponible** cuando no quedan órdenes abiertas para él. Un ejemplo útil es `MNT-0001` en `DEF-456`, que comparte activo con `MNT-0004`: completar una sola orden no debería tomarse como evidencia de que el vehículo ya está disponible.

[INSERTAR CAPTURA DE: Ventas — Pendientes, Despachadas y Cobradas]

*Figura 19. El mismo registro se observa en sus tres etapas, con «Despachar» solo en la primera y «Cobrar» en la segunda. La agrupación por estado y los verbos de acción permiten reconocer qué puede hacerse en cada momento.*

[INSERTAR CAPTURA DE: Finanzas — Por cobrar y Movimientos de caja]

*Figura 20. La cuenta vinculada aparece como cobrada y el movimiento de ingreso conserva un número de referencia. Mostrar ambos bloques comprueba la continuidad entre módulos y la trazabilidad tras una acción financiera.*

[INSERTAR CAPTURA DE: Mantenimiento — Órdenes abiertas, Completar mantenimiento e Historial]

*Figura 21. La orden abierta, el diálogo con costo y observaciones y la orden completada forman una secuencia de evidencia. El historial conserva el resultado y permite diferenciar el cierre de la orden de la disponibilidad del activo.*

### 4.8 Lectura gerencial, notificaciones y actualización entre dispositivos

1. **Dashboard → Panel gerencial** presenta cuatro tarjetas: **Asistencia registrada**, **Exactitud inventario**, **Vehículos con desviación** y **Adopción digital**. Debajo se muestran el gráfico **Compras vs. requerimientos**, el resumen de stock y compras, **Aprobaciones pendientes**, **Finanzas** y **Alertas**. Las listas ofrecen enlaces hacia las bandejas completas o los detalles.
2. **Ver todas las alertas** conduce a **Alertas** con secciones de stock, consumo, documentos y pagos/cobros. En la barra inferior, **Notificaciones** tiene un contador de no leídas. Tocar una tarjeta abre el mensaje y marca esa notificación como leída; **Marcar todas como leídas** actúa sobre la lista del usuario en ese equipo.
3. Para probar continuidad entre dispositivos, Gerencia aprueba un requerimiento en el equipo A. Tras completarse el envío, Almacén entra con su cuenta o desliza para refrescar en **Inicio** del equipo B y verifica el mismo número en **Requerimientos por atender**, con estado **Autorizado**. El gesto de refresco se implementó en vistas concretas; no es global ni implica actualizaciones en tiempo real. Las notificaciones y las métricas derivadas del historial local pueden diferir entre equipos.

El panel es un resumen de demostración. **Asistencia registrada** se calcula sobre datos locales, **Exactitud inventario** parte de conteos de ejemplo, **Adopción digital** usa volumen de registros respecto de una base fija de 80 y **Vehículos con desviación** toma avisos de consumo sin leer y muestra un denominador de 6. Ninguno es una métrica de usabilidad. En el gráfico, compras usa soles y requerimientos usa conteos, con normalización de altura por serie y una altura visual mínima incluso para cero. La leyenda orienta la lectura, pero las alturas no representan magnitudes comparables entre series. El resumen superior **Por pagar** suma compras aprobadas o recibidas; **Finanzas** muestra el saldo de documentos por pagar. Las etiquetas similares podrían inducir a interpretar dos cifras distintas como equivalentes.

[INSERTAR CAPTURA DE: Dashboard — Panel gerencial y Compras vs. requerimientos]

*Figura 22. Las tarjetas priorizan cifras y el gráfico muestra las dos series con su leyenda y aclaración. La captura sirve para discutir jerarquía visual y lectura de tendencias; no permite deducir equivalencia entre soles y número de requerimientos.*

[INSERTAR CAPTURA DE: Notificaciones — contador y Marcar todas como leídas]

*Figura 23. Vista antes y después de marcar como leídas, conservando las tarjetas. El contador representa atención pendiente, no el total de mensajes. Su cambio permite comprobar qué efecto tuvo la operación.*

[INSERTAR CAPTURA DE: Detalle de requerimiento y Almacén — Requerimientos por atender en dos dispositivos]

*Figura 24. Montaje con el detalle del pedido ya autorizado en Gerencia y ese mismo número en la lista de Almacén después de refrescar. Se evidencia continuidad entre perfiles y dispositivos, no sincronización instantánea.*

## 5. Prototipado interactivo, estados y microinteracciones

### 5.1 Disparadores, reglas y retroalimentación

| Interacción y disparador | Regla y cambio observable | Principio y punto de revisión |
|---|---|---|
| Ojo de **Contraseña** | El toque invierte el ocultamiento y cambia el glifo; el valor del campo se conserva. | Control reversible. Verificar que lector de pantalla y ayuda indiquen «mostrar» u «ocultar» según el estado. |
| **Ingresar** con campos vacíos o credenciales inválidas | Texto e icono rojos bajo los campos; se diferencian datos faltantes, credenciales inválidas y algunos problemas de red. | El mensaje indica cómo recuperarse. **Ingresar** no conecta el estado de carga de `PrimaryButton`; revisar la espera y las pulsaciones repetidas. |
| Selección de **Categoría** y ajuste con `QuantityStepper` | El toque en la categoría cambia de paso. El valor y el resumen cambian al ajustar cantidades; el control deshabilita los extremos. Un intento de avanzar sin productos muestra «Agrega al menos un producto». | Restricción y respuesta inmediata. El indicador numera, pero no permite saltar de paso. |
| Regresar de **Datos** a **Productos** | El cambio del índice mantiene las vistas del formulario y conserva las selecciones en curso. | Exploración con posibilidad de corregir. Salir del formulario y volver a abrirlo no equivale a conservar el borrador en memoria. |
| Confirmar el envío de un requerimiento o compra | El diálogo presenta el resumen; al confirmar, el primario en carga se deshabilita y reemplaza el contenido por un indicador circular. La vista de confirmación reemplaza al formulario una vez completado. | Prevención de duplicados durante la espera y cierre de tarea con número de documento. La pantalla de éxito no acredita por sí sola el envío a otro equipo. |
| Cambiar filtro o pestaña | La opción seleccionada cambia de aspecto y se filtra la lista. Si el resultado queda vacío, aparece una explicación; en algunos contextos hay acción de recuperación. | Visibilidad de la selección y diferencia entre estado vacío y fallo. Comprobar legibilidad al aumentar el tamaño del texto. |
| Deslizar para actualizar en **Inicio** | `RefreshIndicator` señala la operación y después se reconstruye la vista con los datos disponibles. | Control sobre la actualización. Al terminar, Inicio no expone una hora de última sincronización ni muestra el error de refresco en su propio cuerpo. |
| Confirmar recepción con una cantidad mayor a la pedida | Se detiene el flujo y aparece una barra roja con el mensaje de cantidad. | Validación de una regla de negocio. Un error junto a la línea afectada ayudaría a recuperar el contexto en compras largas. |
| Cambio de asistencia: listo, local, enviando o pendiente por error | La acción cambia según la marca del día; un aviso efímero complementa el estado visible, y la cola permite reintentar. | Guardado local y envío son estados distintos. El texto «Se enviará al volver la señal» no debe interpretarse como garantía de sincronización automática al reconectar. |
| **Restablecer datos de demo** | Diálogo con confirmación roja; si se confirma, la acción reinicia datos locales, intenta limpiar datos operativos compartidos y cierra la sesión. | La confirmación previene activación accidental, pero el texto actual no aclara suficientemente el alcance sobre otros dispositivos. |

[INSERTAR CAPTURA DE: Acceso al sistema — Correo o contraseña incorrectos]

*Figura 25. El error queda dentro de la tarjeta junto al formulario; icono y texto comunican qué se debe revisar. Comparar con el estado normal permite evaluar orientación y recuperación sin depender solo del rojo.*

[INSERTAR CAPTURA DE: Inventario — No se encontraron productos.]

*Figura 26. Una consulta sin coincidencias muestra un mensaje y un icono de búsqueda sin resultado. Conservar el campo y los filtros evita confundir un estado vacío con un fallo y permite reformular la consulta.*

[INSERTAR CAPTURA DE: Perfil — ¿Restablecer datos?]

*Figura 27. La confirmación destaca «Restablecer» con la variante roja y ofrece cancelar. La captura permite justificar el uso de una confirmación y señalar la necesidad de explicar de forma explícita su alcance compartido. Basta abrir y cancelar el cuadro para documentarlo.*

[INSERTAR CAPTURA DE: Pendientes — bandeja del Gerente y bandeja del Almacenero]

*Figura 28. La misma pestaña muestra solicitudes por decidir para Gerencia y documentos por atender o recibir para Almacén. Conservar la estructura y cambiar el contenido según la tarea aplica consistencia y pertinencia contextual.*

[INSERTAR CAPTURA DE: Alertas — Stock bajo, Consumo de combustible, Documentos por vencer y Pagos y cobros]

*Figura 29. Las secciones clasifican excepciones por tipo, con textos de estado vacío cuando corresponda. El agrupamiento permite comparar la vista resumida del Dashboard con una vista dedicada a decidir qué requiere revisión.*

### 5.2 Transiciones, tiempos y estados del prototipo

- **Navegación.** La mayoría de los módulos, fichas y formularios se abren con `MaterialPageRoute`. Requerimientos y compras sustituyen el formulario por su pantalla de resultado mediante `pushReplacement`. Las pestañas inferiores y los pasos del formulario cambian por índice con `IndexedStack`; sus indicadores muestran progreso sin una transición de pasos programada a medida.
- **Capas temporales.** `AlertDialog` interrumpe de manera deliberada cuando se requiere una decisión; `showModalBottomSheet` mantiene el contexto para elegir una compra por recibir o abrir el menú. `SnackBar` informa sin bloquear ni sustituir el resultado persistente. En caso de datos que tardan en cargar, **Últimos movimientos** muestra un indicador circular mientras espera la consulta.
- **Ritmo de respuesta.** Las selecciones de categoría, filtros, checkboxes y cantidad actualizan el estado al toque; diálogos, navegación y controles Material usan sus transiciones predeterminadas. No se localizaron curvas ni duraciones personalizadas de animación de pantallas. Los **700 ms** configurados en el envío manual de asistencia son una espera previa que hace visible **Enviando…**, no una duración de transición ni un tiempo medido de Firestore. El reloj de asistencia actualiza su visualización cada segundo.
- **Estados diferenciados.** El foco de formulario tiene contorno azul de mayor grosor; el tema prevé contorno rojo para error. El estado seleccionado se distingue mediante relleno, borde, icono o peso según el control. El deshabilitado aparece cuando falta consentimiento, no se satisface el checklist, se alcanzan límites o una operación está en curso. Los errores y la ausencia de datos tienen mensajes diferentes. En pantallas móviles, la prioridad de revisión es toque, foco, selección y bloqueo, sin exigir un estado *hover* para descubrir acciones.

## 6. Evaluación, iteración y defensa del prototipo

### 6.1 Evidencia disponible y registro de decisiones

El informe se sustenta en revisión de código, rutas, recursos e historial, y en cálculos puntuales de contraste. `test/widget_test.dart` solo contiene una comprobación aritmética básica; no mide uso de la interfaz. No se localizaron registros de participantes, resultados de usabilidad ni experimentos A/B en el repositorio. Las figuras indican la evidencia visual a incorporar y los criterios siguientes son un **protocolo propuesto**, no resultados.

| Evidencia de evolución | Cambio verificable | Decisión que se puede defender |
|---|---|---|
| `f3c758d` · demo local funcional | Primera integración registrada de módulos y recorridos con datos iniciales. | Priorizar un recorrido operable para revisar el traspaso entre roles. |
| `b734015`, `35006b3` · acceso y ampliación operativa | Autenticación y asistencia en Firebase; incorporación de Finanzas, Ventas y Mantenimiento. | Comprobar si los patrones existentes sirven para nuevos estados y consecuencias entre módulos. |
| `bb62048`, `012daca` · datos operativos compartidos | Envío de cambios, descarga al entrar o refrescar y carga inicial desde datos de ejemplo. | Mantener continuidad del documento entre equipos y explicitar cuándo se actualiza. |
| `4f187d4` · identidad GAALDADI 1.0.1 | Ícono, arranque, nombre y recursos de marca en acceso y perfil. | Dar continuidad visual del lanzador al uso habitual sin reemplazar los rótulos de tarea. |
| `8b30e06` · guion de alcance completo | `DEMO.md` documenta roles, recorridos y limitaciones. | Hacer reproducibles la demostración y la revisión sin depender de explicaciones orales. |

### 6.2 Protocolo de pruebas de usabilidad

- **Evaluación formativa de baja y media fidelidad.** Usar un wireframe reconstruido de **Inicio** y un recorrido enlazado del formulario. Plantear una tarea sin nombrar el botón («necesitas lentes para tu área») y pedir que la persona piense en voz alta. Registrar su primer toque, las dudas de vocabulario y dónde busca corregir una cantidad. La retroalimentación guía cambios baratos antes de modificar el código.
- **Prueba moderada de alta fidelidad.** Proponer sesiones con personas que representen los roles, repartir tareas por perfil y usar teléfonos con datos de demo. Pedir que expliquen qué ocurrió después de enviar o registrar. El moderador observa antes de ayudar y anota qué ayuda fue necesaria. Para conexión, probar tanto el interruptor de demo como la pérdida real de red con una sesión ya iniciada, que responde a otra condición de uso.
- **Prueba no moderada.** Entregar consigna, rol, número de ejemplo y estado inicial, sin anticipar el camino; recoger resultado, tiempo y una pregunta breve de facilidad de 1 a 7. Usar distintas referencias de prueba o secuenciar sesiones para que unos participantes no alteren el estado inicial de otros en el entorno compartido.
- **Prueba A/B propuesta.** Comparar dos variantes del mensaje de asistencia en estado pendiente: A, texto actual «Guardado en el equipo. Se enviará al volver la señal.»; B, «Guardado en este equipo. Cuando tengas señal, toca Sincronizar». Mantener iguales el estado, diseño y tarea; asignar cada variante antes de la prueba para evitar aprendizaje por repetición. Medir si la persona explica correctamente qué se guardó y si recupera el envío sin ayuda. Una muestra académica pequeña permite identificar problemas y formular una hipótesis, no afirmar significancia ni impacto de negocio.

| Tarea sin nombrar los controles | Criterio de éxito observable | Qué registrar |
|---|---|---|
| «Necesitas dos lentes para Planta; solicítalos y encuentra cómo va el pedido». | Crea un pedido con los datos correctos y encuentra el número y el estado sin ayuda. | Primer toque, tiempo hasta el detalle, retrocesos, errores de cantidad y comprensión del seguimiento. |
| «No hay señal al llegar; registra tu ingreso y envíalo cuando vuelva». | Conserva la marca con la hora de origen, identifica el pendiente y sincroniza sin volver a marcar. | Éxito por fase, intentos, interpretación del contador y diferencia entre guardado y enviado. |
| «Autoriza el pedido y confirma en el otro equipo que Almacén puede atenderlo». | Ambos roles identifican el mismo número y Almacén localiza el estado **Autorizado**. | Descubrimiento del refresco, tiempo hasta que la persona encuentra el registro y confusión con alertas locales. Registrar aparte la espera de red. |
| «Recibe menos unidades de las pedidas y verifica el stock resultante». | Introduce la cantidad real y comprueba la entrada en la ficha sin interpretar que ingresó lo que faltaba. | Errores de cantidad, lectura de **Recibido** y explicación del efecto sobre el saldo de stock. |
| «Comprueba si el vehículo puede salir y registra la partida». | Identifica el activo, completa destino y checklist, y reconoce **En ruta**. | Causas de bloqueo detectadas, omisiones, tiempo y lectura del cambio de estado. |

**Interpretación.** La tasa de éxito sin ayuda se calcula como tareas completadas sin intervención entre intentos válidos; separar los casos completados con ayuda y los fallidos. Para el tiempo, reportar la mediana de los éxitos y explicar cuántos intentos no llegaron a término. Registrar errores que cambian datos o bloquean el flujo aparte de toques exploratorios. Las citas o comentarios permiten explicar por qué se produjo la dificultad; los conteos permiten estimar su recurrencia en la muestra. Registrar versión, rol, dispositivo, conectividad y estado inicial para distinguir problemas de diseño y condiciones de prueba. La comprobación visual debe incluir tamaño de texto ampliado, lector de pantalla, contraste de los chips y objetivos táctiles compactos.

### 6.3 Prioridades de iteración a partir de la revisión

| Hallazgo verificable | Mejora propuesta | Condición para aceptar la iteración |
|---|---|---|
| Se muestra **escaneo**, captura de fotos, ubicación o descarga de boletas sin esa capacidad operativa; el texto «Ayuda y videos cortos» abre ayuda escrita. | Ajustar rótulos, símbolos y ayudas a lo realmente disponible o etiquetar la simulación junto al disparador. | Una persona puede anticipar el resultado antes de tocar. |
| Algunos campos aparentan ser operativos sin persistir: **Fecha requerida**, **Fecha de emisión** y selección de **Dólares**. | Implementar guardado y revisión del valor o retirar/deshabilitar las alternativas sin respaldo. | El dato coincide en formulario, confirmación y consulta posterior, o se explica su indisponibilidad antes de editar. |
| El aviso de asistencia anticipa envío al volver la señal, pero la recuperación demostrable es **Sincronizar**. El refresco de negocio no muestra última actualización en Inicio. | Hacer explícito el siguiente paso y el estado resultante de conexión o descarga. | Se distingue sin ayuda entre guardado local, envío pendiente, error recuperable y actualización completada. |
| Las variantes ámbar y verde de `StatusChip` quedan por debajo de 4.5:1 sobre sus tintes en la revisión; algunos controles tienen texto pequeño. | Ajustar tonos o fondos, revisar estados y probar escalado y tamaño de objetivos táctiles. | Alcanzar el contraste de referencia en las combinaciones revisadas y conservar legibilidad y acción con texto ampliado. |
| **Entrega parcial** no demuestra acumulación fiable; una recepción con diferencia se etiqueta **Recibido**. | Aclarar el ciclo de cantidades y mostrar qué quedó pendiente de forma persistente antes de ampliar esos recorridos. | El usuario distingue pedido, cantidad efectiva y saldo; una siguiente operación no oculta ni sustituye lo ya realizado. |
| Dashboard usa rótulos parecidos para cifras con bases distintas o aproximadas. | Aclarar unidades, alcance y fuente en cada indicador; evaluar el gráfico con ceros, distintos volúmenes y lectores de pantalla. | Gerencia explica qué mide cada cifra y no confunde valores de compras con cuentas por pagar ni avisos con vehículos únicos. |

### 6.4 Storytelling para la sustentación

**Apertura.** «Un operario de Planta necesita material. ¿Cómo sabe que su pedido avanzó y quién debe actuar ahora?». Mostrar **Inicio** con el rol de operario y el pedido de EPP. **Desarrollo.** Seguir el mismo número en **Requerimiento enviado**, **Aprobaciones** y **Atender requerimiento**; cerrar con **Últimos movimientos**. Usar dos equipos para evidenciar el traspaso y decir en voz alta que se espera el envío y luego se refresca. **Excepción.** Demostrar asistencia con señal simulada como ausente y explicar qué se conserva y cómo se reintenta. **Cierre.** Mostrar Dashboard y relacionar una cifra con su origen; terminar con un hallazgo de diseño verificable y explicar cómo se evaluaría su mejora.

Ante un panel, la justificación debe unir una necesidad, una decisión y una evidencia. Por ejemplo: el formulario se divide para que la persona resuelva primero qué pedir, luego cuánto y finalmente para dónde y con qué prioridad; la comparación sería tiempo, correcciones y éxito frente a un formulario único. La bandeja de Gerencia y el acceso de Almacén se justifican por sus tareas distintas, no como prueba de seguridad granular. Si se pide demostrar mejora de productividad, corresponde presentar el protocolo y el dato que falta, en vez de usar «Adopción digital» como sustituto de una medición con personas.

Para la entrega a desarrollo y la presentación, cada figura debe reproducirse con datos de prueba de la versión indicada. En comparaciones de estado se conserva el mismo documento, filtro y dispositivo, salvo cuando se verifica el traspaso entre equipos. Una lámina puede reunir las capturas que comparten un pie; para mostrar una transición o el estado fugaz **Enviando…**, una grabación corta facilita elegir el fotograma. En la revisión con el equipo se acuerda la prioridad de los cambios a partir de su efecto en la tarea: primero integridad y claridad de lo registrado, luego barreras de acceso y, por último, los ajustes cosméticos que no modifican el recorrido.

## 7. Conclusión y fuentes

GAALDADI demuestra que una interfaz móvil puede mantener la identidad de un documento a través de distintos perfiles y representar el resultado de las decisiones sobre almacén, activos y caja. La aportación de diseño más clara es **dar contexto y una siguiente acción a cada rol**, con un tratamiento explícito de la asistencia sin conexión. La siguiente iteración más valiosa es mejorar la correspondencia entre lo que la UI promete y lo que se registra, verificar accesibilidad visual y táctil, y probar con personas si el seguimiento y la recuperación se entienden sin ayuda.

**Trazabilidad del repositorio.** La estructura de acceso y pantalla se verificó en [`lib/main.dart`](lib/main.dart), [`lib/screens/auth.dart`](lib/screens/auth.dart) y [`lib/screens/home.dart`](lib/screens/home.dart). Los tokens, recursos y componentes en [`lib/theme.dart`](lib/theme.dart), [`lib/widgets.dart`](lib/widgets.dart), [`pubspec.yaml`](pubspec.yaml), [`assets/logos/`](assets/logos/) y [`assets/fonts/`](assets/fonts/). Los recorridos y textos se contrastaron con [`lib/screens/`](lib/screens/), los estados y persistencia con [`lib/state.dart`](lib/state.dart), [`lib/db.dart`](lib/db.dart) y [`lib/firebase_sync.dart`](lib/firebase_sync.dart), y el alcance de acceso a datos con [`firestore.rules`](firestore.rules). La guía de demostración basada en la misma versión está en [`DEMO.md`](DEMO.md). La distribución e identidad de plataforma están en [`README.md`](README.md) y en el [release 1.0.1](https://github.com/ezzADJG/Proto/releases/tag/v1.0.1-demo).

**Referencias académicas y de diseño**

- Universidad Tecnológica del Perú. (2026). *Sílabo de Herramientas de Prototipado (100000S73T), 2026 – Ciclo 2 Agosto*. Unidades 1–4 y cronograma.
- Granollers i Saltiveri, T. (s. f.). *Diseño de sistemas interactivos centrados en el usuario*. Editorial UOC. Bibliografía base del sílabo.
- Harari, I., Díaz, J. y Amadeo, A. P. (2013). *Guía de recomendaciones para diseño de software centrado en el usuario*. Editorial de la Universidad Nacional de La Plata. Bibliografía base del sílabo.
- Frost, B. (2016). [*Atomic Design*](https://atomicdesign.bradfrost.com/).
- Google. (s. f.). [*Material Design 3*](https://m3.material.io/).
- World Wide Web Consortium. (2024). [*Web Content Accessibility Guidelines (WCAG) 2.2*](https://www.w3.org/TR/WCAG22/), criterios [1.4.3 Contraste mínimo](https://www.w3.org/TR/WCAG22/#contrast-minimum) y [1.4.11 Contraste no textual](https://www.w3.org/TR/WCAG22/#non-text-contrast).
