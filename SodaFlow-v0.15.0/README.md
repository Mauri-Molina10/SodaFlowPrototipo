SodaFlow v0.16.0

Cambios: flujo de reparto simplificado para móvil, carga inicial opcional, pedidos rápidos con estado de entrega y pago, auditoría de creador/entregador/cobrador, sincronización en tiempo real de registros compartidos y acceso de solo lectura al nombre/logo de distribuidora para repartidores.

**Migración Supabase adicional:** ejecutar `supabase/migrations/20261221_delivery_company_profile.sql` en SQL Editor para que el rol repartidor pueda leer únicamente el registro de nombre/logo de su empresa.

# SodaFlow v0.13.0

Aplicación web de gestión para distribuidoras/soderías. React + Vite + Supabase Auth + PostgreSQL. Desde v0.10.0 los módulos persistentes se sincronizan con Supabase por distribuidora; el almacenamiento local queda como caché/respaldo del navegador.

## Ejecutar localmente

Requisitos: Node.js 20 o superior.

```bash
npm install
npm run dev
```

Para compilar:

```bash
npm run build
npm run preview
```

## Publicar en Vercel

1. Subí **el contenido de esta carpeta** al nivel raíz del repositorio GitHub. `package.json`, `index.html`, `src/`, `public/` y `vercel.json` deben quedar directamente en la raíz, no dentro de una subcarpeta adicional.
2. En Vercel importá ese repositorio.
3. Framework Preset: Vite (o dejar detección automática).
4. Root Directory: `./` (raíz del repositorio).
5. Build Command: `npm run build`.
6. Output Directory: `dist`.
7. Install Command: `npm install`.

Si el proyecto se configuró antes apuntando a una subcarpeta, corregí Root Directory a `./` y volvé a desplegar.

## Cambios v0.9.5

- Cancelar pedido cambia el estado a `Cancelado`, muestra el estado rojo y descuenta el saldo pendiente no pagado de la cuenta del cliente.
- Se quitó la carga inicial separada de envases retornables en el reparto: Soda y Bidón de agua ya se contabilizan en la carga de productos. El cierre conserva el registro de producto lleno sobrante y envases vacíos recuperados.
- La ficha de cliente distingue el saldo de Soda chica y Bidon 20L, además del total mostrado en el módulo Envases.
- Al confirmar un pedido se muestra una confirmación verde y se limpian los campos del pedido para empezar uno nuevo.

## Supabase

La estructura de autenticación está preparada en `supabase/schema.sql`. Para activar el login, configurar `VITE_SUPABASE_URL` y `VITE_SUPABASE_PUBLISHABLE_KEY` en las variables de entorno de Vercel y completar la configuración de proveedores y políticas. La demo sin variables permite continuar con el versión actual.

No cargar claves `service_role` en el frontend.


## Cambios de la versión 0.9.8
- Sesiones de autenticación ubicadas junto al perfil de usuario en la barra lateral.
- Selector de fecha interactivo en la barra superior.
- Confirmación de correo redirigida al dominio actual de la aplicación.
- Datos locales separados por usuario autenticado; la cuenta de demostración `mauri.molina1025@gmail.com` conserva los datos de muestra.
- Cancelación de pedidos disponible desde Pedidos y reflejada como estado Cancelado; los pedidos cancelados se excluyen de los totales de ventas.

**Nota:** la separación de datos de esta versión se realiza en el almacenamiento local del navegador. Para sincronizar datos entre dispositivos y ofrecer aislamiento multiempresa seguro, todavía se debe conectar la capa de datos a Supabase con políticas RLS.


## Ajustes v0.9.8
- La identidad de cada distribuidora inicia sin logotipo precargado; se puede agregar, previsualizar en un recuadro cuadrado o quitar desde Configuración.
- El botón de cerrar sesión solicita confirmación antes de cerrar la sesión de Supabase.
- El acceso de empleados mediante DNI + PIN todavía requiere autenticación propia en servidor, asociación de cuenta y políticas RLS por distribuidora; no se simula con validaciones locales inseguras.


## Roles de usuario (v0.9.9)

La interfaz incluye tres perfiles: **Dueño** (todos los módulos), **Administrativo** (gestión comercial y financiera, sin administración de usuarios ni configuración general) y **Repartidor** (operación de reparto, clientes, pedidos, rutas, calendario, cobranzas y envases). El formulario de usuario permite registrar DNI y asociar repartidores.

**Límite de seguridad actual:** la administración de roles en la interfaz todavía se guarda en el almacenamiento local del navegador. No debe considerarse un control de acceso multiusuario seguro ni habilita por sí sola el inicio de sesión con DNI. Para producción hay que conectar `company_members` y `app_records` de Supabase a la app, cargar el rol desde la base y aplicar políticas RLS por rol. El SQL base usa ahora los roles `owner`, `administrative` y `delivery`.


## Cambios v0.9.10

- Las confirmaciones de cierre de sesión y cancelación de pedidos utilizan un diálogo propio de SodaFlow, centrado y adaptado al diseño de la aplicación; ya no dependen del cuadro nativo del navegador.
- El selector de clientes del creador de pedidos se rediseñó con búsqueda visual, resultados seleccionables y datos de contacto/zona.
- Se retiró el botón **Preparar recambio completo** del formulario de creación de pedidos. La devolución de envases ahora se registra al confirmar la entrega desde el flujo del repartidor.
- Al pasar un pedido de **En reparto** a **Entregado**, se abre un formulario para indicar Soda chica y Bidon 20L devueltos en buen estado o rotos, además de observaciones.
- Al confirmar la entrega, SodaFlow registra los envases llenos entregados con ese pedido y las devoluciones recibidas. Los envases rotos también se descuentan del saldo del cliente y quedan identificados en el historial como **Devuelto roto**. Se valida que la devolución no supere los envases disponibles (saldo previo más los incluidos en el pedido).

### Flujo operativo de envases

1. El pedido se crea normalmente con los productos.
2. El repartidor avanza el pedido de **Pendiente** a **En reparto**.
3. Al llegar al cliente, avanza de **En reparto** a **Entregado**.
4. En el formulario de entrega registra los envases vacíos recibidos, separando los que están en buen estado de los rotos, y agrega una observación si hace falta.
5. SodaFlow registra los envases llenos entregados y descuenta los vacíos recuperados del saldo del cliente. El historial permite identificar las devoluciones rotas.

**Importante:** esta versión conserva el almacenamiento operativo local por usuario/navegador descrito arriba. Los movimientos de envases y los pedidos de esta interfaz no deben considerarse sincronizados con Supabase hasta que la capa de persistencia de esos módulos esté implementada y verificada. La autenticación de Supabase disponible no implica que todos los módulos ya estén guardando en la base de datos.


## SodaFlow v0.10.2 — persistencia en Supabase

Esta versión sincroniza los datos operativos de la aplicación con `public.app_records` en Supabase. Cada conjunto de datos se guarda como un registro JSONB por empresa y clave (`record_key`), con módulos separados para clientes, pedidos, productos, movimientos de envases, defectos, transacciones, personal, vehículos, proveedores y configuración. La clave única por empresa/módulo evita duplicados y el `company_id` aísla cada distribuidora.

### Activación obligatoria

1. En Supabase → SQL Editor, ejecutar una sola vez `supabase/migrations/20261220_cloud_sync.sql`.
2. En Vercel → Settings → Environment Variables, verificar `VITE_SUPABASE_URL` y `VITE_SUPABASE_PUBLISHABLE_KEY`.
3. Hacer un nuevo deployment después de cargar el SQL y las variables.
4. Iniciar sesión con el dueño en el mismo navegador donde están los datos locales. Si la empresa todavía no tiene registros en `app_records`, la app migra automáticamente los datos locales disponibles para esa cuenta. Esperar a que el indicador de sincronización muestre conexión.
5. Abrir SodaFlow en otro dispositivo con la misma cuenta para comprobar que los datos se cargan desde Supabase.

### Seguridad y alcance

- RLS limita los registros al `company_id` de la sesión autenticada.
- Dueño y administrativo pueden leer y modificar los módulos de la empresa. El rol repartidor puede consultar clientes, productos, pedidos, vehículos, personal y envases; puede modificar pedidos y movimientos operativos permitidos por las políticas.
- Los accesos de empleados se crean mediante Edge Functions y quedan asociados a una fila en `company_members`; el rol se valida también en Supabase RLS.
- Los datos se guardan como JSONB por módulo para facilitar esta migración sin reescribir las pantallas. Una futura etapa puede normalizar cada entidad en tablas relacionales.
- No se ejecuta automáticamente ningún SQL ni Edge Function desde Vercel: las migraciones y funciones deben aplicarse/desplegarse en Supabase por separado.
- La sincronización inicial ahora migra cada clave local que todavía no exista en la nube, incluso cuando otros módulos ya tienen registros. Los datos existentes en Supabase prevalecen y no se sobrescriben durante esa migración.
- La migración local se realiza desde el navegador que contiene esos datos; datos guardados en otros navegadores/dispositivos no se pueden recuperar desde Supabase y deben exportarse/importarse aparte.
- No se migran datos de demostración de otros navegadores automáticamente ni se mezclan empresas.


## Acceso de empleados por DNI + PIN (v0.10.2)

La pantalla de acceso incorpora una pestaña **Empleado asignado**. El dueño crea el acceso desde Usuarios y permisos indicando nombre, DNI, rol y empleado asociado. El PIN inicial es `0000` y se exige cambiarlo en el primer ingreso. Los PIN no se guardan en texto plano ni son visibles para el dueño: Supabase Auth almacena el hash de una contraseña derivada mediante HMAC y un secreto del servidor. El dueño puede desactivar/reactivar, restablecer el PIN a `0000` y eliminar definitivamente el acceso del empleado desde Usuarios y permisos; no puede consultar la clave personal.

### Configuración adicional obligatoria en Supabase

1. Ejecutar `supabase/migrations/20261220_employee_pin_login.sql` en SQL Editor.
2. Configurar el secreto `EMPLOYEE_PIN_PEPPER` en Edge Functions con un valor aleatorio largo (mínimo 32 caracteres). No agregarlo a Vercel ni al frontend.
3. Desplegar las funciones `create-employee`, `employee-login`, `change-employee-pin` y `reset-employee-pin` junto con `_shared/cors.ts`. Con Supabase CLI: `supabase functions deploy create-employee`; `supabase functions deploy employee-login`; `supabase functions deploy change-employee-pin`; `supabase functions deploy reset-employee-pin`; `supabase functions deploy delete-employee`.
4. Configurar el secreto desde Supabase CLI: `supabase secrets set EMPLOYEE_PIN_PEPPER="un-secreto-aleatorio-largo-y-unico"`. Supabase ya provee `SUPABASE_URL`, `SUPABASE_ANON_KEY` y `SUPABASE_SERVICE_ROLE_KEY` en el entorno de Edge Functions.
5. Volver a desplegar el frontend en Vercel.

Para generar el secreto, usar un generador criptográfico (por ejemplo `openssl rand -hex 32`) y cargar el resultado directamente con `supabase secrets set EMPLOYEE_PIN_PEPPER="VALOR_GENERADO"`. No compartirlo ni guardarlo en GitHub.

El DNI es único entre distribuidoras para que el empleado pueda iniciar sesión sin elegir empresa. Si el mismo DNI ya está registrado en otra distribuidora, el alta se rechazará. El PIN admite de 4 a 8 dígitos; el PIN inicial `0000` se debe cambiar al primer ingreso y no se acepta como PIN personal nuevo. No se almacena ni se muestra el PIN original.


## Corrección v0.10.3
- Corregido conflicto entre el ícono `Map` de Lucide y el constructor nativo `Map` utilizado al hidratar registros desde Supabase.
- La sincronización inicial ahora captura errores inesperados y muestra el detalle en el estado de conexión, evitando dejar el indicador indefinidamente en “Conectando”.


## SodaFlow v0.10.5 — pedidos compartidos y pagos flexibles
- Se elimina la asignación fija de pedidos a un repartidor: todos los repartidores ven los pedidos no cancelados, ordenados por zona.
- Los pedidos registran quién los creó y quién los entregó/cobró.
- El repartidor inicia la jornada con su nombre de cuenta, no con un empleado de demostración asociado por error.
- El catálogo de productos conserva una lista de respaldo si la distribuidora aún no publicó su directorio en Supabase.
- En reparto se pueden registrar pagos parciales y pagos superiores al saldo; el excedente queda como saldo a favor del cliente.


## v0.10.9 — Catálogo compartido por distribuidora

- Se incorpora `public.company_products`, catálogo central por `company_id`.
- Dueño/administrativo pueden crear, editar y desactivar productos.
- Repartidores pueden leer el mismo catálogo de su distribuidora, sin usar productos de demostración.
- Los cambios del catálogo se actualizan en tiempo real entre sesiones.
- Ejecutar `supabase/migrations/20261222_company_products.sql` en Supabase SQL Editor antes de desplegar.


### v0.10.9 — catálogo compartido
- El catálogo de `company_products` queda como fuente autoritativa para dueño, administrativo y repartidor.
- Se evita que snapshots antiguos de `app_records` sobrescriban los productos recién cargados desde Supabase.
- Las actualizaciones en tiempo real del catálogo se procesan únicamente desde `company_products`.


## v0.10.9
- Logo completo oscuro en el acceso sobre fondo claro.
- Importación de clientes desde Excel, CSV y fotos mediante OCR en el navegador, con vista previa editable y omisión de nombres duplicados.
- Formulario de pago del pedido con importe parcial, método de pago y detalle de saldo restante, adaptado a pantallas móviles.


## v0.10.9
- Logo completo oscuro en el acceso sobre fondo claro.
- Importación de clientes desde Excel, CSV y fotos mediante OCR en el navegador, con vista previa editable y omisión de nombres duplicados.
- Formulario de pago del pedido con importe parcial, método de pago y detalle de saldo restante, adaptado a pantallas móviles.


## v0.10.9 — Control de stock
- Renombrado el módulo Envases retornables a Control de stock.
- Catálogo de productos con existencias editables desde tarjetas y actualización en lote; los campos se reinician al guardar.
- Descuento automático del inventario al confirmar una entrega, tanto desde el flujo de reparto como desde la acción directa de entrega.
- Consulta por cliente de Soda chica y Bidon 20L que permanecen en la calle, con filtros.
- Se conserva el registro de desperfectos por cliente, producto, cantidad y motivo.
- Diseño responsive para carga y consulta desde celular.

### SQL adicional para v0.10.9
Ejecutar una vez en Supabase SQL Editor el contenido de `supabase/migrations/20261221_update_company_product_stock.sql`. Esta función permite sincronizar solamente el campo `stock` desde la cuenta repartidor; no habilita cambios de precios ni de otros datos del catálogo. Sin esta migración, el descuento de stock se verá localmente en el dispositivo, pero no se sincronizará de forma centralizada entre celulares y PC.

## Actualización de Control de stock

El catálogo permite marcar individualmente qué productos controlan unidades en la calle. El stock del depósito se descuenta al confirmar entregas; las devoluciones en buen estado vuelven a sumar al depósito. Los movimientos manuales de productos retornables también actualizan ambos saldos y conservan el historial por cliente.

Si la base Supabase ya estaba creada antes de esta versión, ejecutar una sola vez en el SQL Editor:

```sql
alter table public.company_products
add column if not exists returnable boolean not null default false;
```

Después publicar la versión actualizada. SodaFlow reconoce como retornables por defecto **Soda chica** y **Bidon 20L**; el resto de los productos queda sin seguimiento en la calle hasta que se active en Control de stock.


## Versión 0.12.0 — mejoras operativas

### Cuenta corriente y cobranzas
- Se separa la deuda pendiente del saldo a favor del cliente (`creditBalance`).
- Los pagos superiores a la deuda registran el excedente como crédito disponible.
- El crédito no se aplica automáticamente: el dueño o administrativo puede aplicarlo manualmente desde Cobranzas.
- La aplicación manual de crédito actualiza los pedidos entregados pendientes de cobro cuando existen pedidos asociados.

### Calendario
- Las entregas programadas admiten varios productos, cantidades, precios y total estimado.
- Al llegar la fecha, la programación se convierte en un pedido pendiente una sola vez.
- La programación no descuenta stock; el inventario se actualiza al confirmar la entrega.
- La programación convertida conserva su vínculo con el pedido generado.

### Productos y control de stock
- Se utiliza la propiedad `returnable` del catálogo para decidir qué productos generan movimientos de circulación.
- Los movimientos automáticos de entrega se generan para todos los productos retornables del pedido, sin limitarse a nombres fijos.
- Se agregaron controles desplegables y búsqueda por cliente/producto en tablas de circulación, movimientos y desperfectos.
- El alta y edición de productos incluye la casilla «Producto retornable».

### Repartos y personal
- Los pedidos entregados dejan de aparecer en la lista operativa de pedidos del reparto, pero permanecen en el historial general.
- Se incorporó una marca de procesamiento para evitar repetir descuentos de stock al confirmar una entrega.
- El alta desde Personal y vehículos solicita DNI y crea el acceso mediante la Edge Function `create-employee`, además de vincular el registro operativo.

### Datos y actualización
- No se requiere una migración SQL nueva: `company_products.returnable` ya está contemplada en `supabase/schema.sql`; los créditos y detalles de calendario se guardan en los registros JSON existentes de `app_records`.
- Antes de reemplazar el proyecto, conservar una copia del ZIP anterior y no borrar los datos de Supabase ni el almacenamiento local.
- Para el alta automática de empleados, la Edge Function `create-employee` debe estar desplegada y las variables/secretos de Supabase deben estar configurados.

### Verificación
- Parseo JSX/JavaScript con TypeScript transpileModule: sin diagnósticos sintácticos.
- Balance de llaves CSS: correcto.
- La compilación completa de Vite no pudo ejecutarse en este entorno porque la instalación de dependencias no terminó; validar `npm install` y `npm run build` antes de publicar.

## v0.14.0 — Flujo unificado de pedidos, entregas y cobros

Cambios de esta versión, basados en v0.13.0:
- El catálogo de pedidos permite indicar si la entrega se realiza en el momento y si el cliente paga en ese mismo acto.
- La confirmación de entrega muestra el detalle de productos, cantidades, precios y el saldo de envases del cliente.
- La confirmación de entrega permite registrar pago total/parcial, medio de pago y aplicación manual del saldo a favor.
- Los pagos en efectivo/transferencia/otros medios se registran como ingresos en la billetera; el crédito aplicado no se registra como ingreso de caja.
- El pago de un pedido permite aplicar saldo a favor y combinarlo con un pago recibido.
- Las cobranzas aceptan importes superiores a la deuda y registran el excedente como saldo a favor.
- Los saldos negativos antiguos se normalizan como crédito positivo del cliente al hidratar los datos.
- Los estados de pago (Pagado, Pago parcial o Adeuda) se muestran junto al estado de entrega.
- Se elimina el acceso independiente a Ventas del menú; los indicadores y el análisis de ventas permanecen en Estadísticas.
- Se elimina la etiqueta «Datos de prueba» del constructor de pedidos.

Nota de validación: se verificó el parseo/transpilación JSX con TypeScript. No se pudo completar `npm install` en este entorno, por lo que no se declara un build de Vite ni una prueba de integración contra Supabase.
