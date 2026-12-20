# SodaFlow v0.9.5

Prototipo web de gestión para distribuidoras/soderías. React + Vite. Usa datos ficticios y almacenamiento local del navegador; no es todavía un sistema multiempresa conectado a base de datos.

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
- La ficha de cliente distingue el saldo de sifones y bidones, además del total mostrado en el módulo Envases.
- Al confirmar un pedido se muestra una confirmación verde y se limpian los campos del pedido para empezar uno nuevo.

## Supabase

La estructura de autenticación está preparada en `supabase/schema.sql`. Para activar el login, configurar `VITE_SUPABASE_URL` y `VITE_SUPABASE_PUBLISHABLE_KEY` en las variables de entorno de Vercel y completar la configuración de proveedores y políticas. La demo sin variables permite continuar con el prototipo.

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
