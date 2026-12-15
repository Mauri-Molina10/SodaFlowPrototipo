# SodaFlow — prototipo administrativo

Prototipo navegable de la interfaz web administrativa para una distribuidora argentina de soda, agua en bidones de 20 L y hielo.

## Requisitos
- Node.js 20+
- npm

## Ejecutar localmente
```bash
npm install
npm run dev
```
Abrir la URL local que informa Vite.

## Compilar
```bash
npm run build
```

## Qué incluye esta primera entrega
- Navegación lateral por los módulos principales.
- Dashboard con indicadores, gráfico de ventas, accesos rápidos y alertas.
- Clientes: búsqueda y alta de clientes (estado local del navegador).
- Pedidos: listado, búsqueda, alta de pedidos y avance de estado.
- Productos: Soda, Agua 20 L y Hielo.
- Pantallas iniciales para reparto, calendario, inventario, envases retornables, proveedores, cobranzas, cuentas corrientes, caja, reportes, usuarios y configuración.
- Diseño responsive para escritorio, tablet y móvil.

## Importante
Esta entrega es un prototipo frontend con datos ficticios y estado en memoria. No tiene todavía autenticación real, persistencia, API, cálculos contables definitivos ni conexión con Supabase. Los importes y métricas son ilustrativos y deben reemplazarse por datos reales antes de operar.

## Arquitectura objetivo para producción
- Frontend: React + Vite (JavaScript in this first scaffold; migrate modules to TypeScript) + Tailwind CSS.
- Backend y datos: Supabase (PostgreSQL, Auth, Storage y políticas RLS).
- Hosting: Vercel.
- Integraciones futuras: mapas/ruteo, facturación electrónica/ARCA, WhatsApp y exportaciones.

## Módulos de dominio recomendados
1. Identidad y permisos: organizaciones, usuarios, roles, permisos.
2. Catálogo: productos, unidades, listas de precios, precios por cliente.
3. Clientes: datos fiscales, domicilios, zonas, condiciones comerciales.
4. Pedidos y ventas: cabecera, renglones, estados, descuentos, comprobantes.
5. Inventario: depósitos, movimientos, ajustes y stock por producto.
6. Envases: tipos, entregas, devoluciones, saldos por cliente y movimientos auditables.
7. Reparto: recorridos, paradas, asignaciones, entregas y rendiciones.
8. Finanzas: cuentas corrientes, pagos, caja, gastos y cierres.
9. Compras: proveedores, órdenes y recepciones.
10. Auditoría y configuración: trazabilidad de cambios y parámetros del negocio.

Se incluye un borrador de esquema PostgreSQL en `supabase/migrations/0001_initial_schema.sql`. Es una base de diseño, no debe aplicarse en producción sin revisar las políticas RLS y las reglas del negocio.

## Reglas de negocio a definir antes de producción
- Si los precios incluyen IVA y qué categorías fiscales se manejan.
- Si el stock se descuenta al confirmar el pedido, al cargarlo al vehículo o al entregar.
- Si se permite saldo negativo de envases y cómo se valúan pérdidas/roturas.
- Métodos de pago, pagos parciales, crédito y límites de cuenta corriente.
- Numeración de pedidos/ventas y tratamiento de anulaciones.
- Si habrá una o varias sucursales/depósitos por organización.

## Regla confirmada: envases retornables sin garantía
- Se controla únicamente la cantidad física de sifones y bidones 20 L en poder de cada cliente.
- Entregas y saldos iniciales incrementan el saldo; devoluciones, roturas, pérdidas y ajustes negativos lo reducen.
- No se registra depósito, garantía, cargo ni movimiento de caja por envases.
- La migración `0002_container_tracking_only.sql` incorpora la vista `customer_container_balances` para consultar saldos agregados.

## Entrega de desarrollo 0.2
- Se agregó una pantalla operativa de Envases retornables con resumen, registro de movimientos, saldo por cliente e historial.
- El prototipo conserva los movimientos en el estado de la sesión del navegador; todavía no persiste en Supabase. Los datos iniciales son ilustrativos.


## Actualización de interfaz v0.3
- Logotipo integrado en barra lateral y favicon del navegador.
- Edición de precio, descripción y stock para Soda, Agua 20 L y Hielo.
- Filtro de pedidos por estado y búsqueda.
- Gestión de personal: alta de empleados, estado activo/inactivo, zona y vehículo asignado.
- Gestión de flota: alta de vehículos y datos de identificación/capacidad.
- Vista de reparto con empleados, vehículos, zonas y pedidos.
- Continúa sin conexión a base de datos: los cambios viven en el estado local de la aplicación y se reinician al recargar.
- Empleados, vehículos, precios y operaciones iniciales son datos de demostración editables.

- Clientes: filtro por zona y edición de nombre, teléfono, zona y estado.


## SodaFlow v0.4 — catálogo, finanzas y agenda

### Catálogo
- Alta de productos adicionales con nombre, descripción, precio, stock, unidad y categoría.
- Edición de nombre, descripción, precio, stock, unidad y fotografía.
- Selector de imágenes desde el equipo y vista previa antes de guardar.
- Fotografías de referencia integradas para Soda (sifón), Bidón de agua 20 L y Bolsa de hielo 5 kg.
- Las tres imágenes de producto están recortadas y exportadas como PNG con transparencia.

### Finanzas y cobranzas
- Panel de ingresos, egresos, resultado y cantidad de movimientos.
- Filtros: hoy, últimos 7, 30 y 90 días, y todo el historial.
- Gráfico comparativo de movimientos y resumen de composición.
- Historial de movimientos y alta de ingresos/egresos.
- Estado de clientes: verde (pagado), amarillo (adeuda) y rojo (deuda vencida).
- Registro de cobros que descuenta el saldo del cliente y agrega un ingreso al historial.

### Calendario
- Calendario mensual completo con navegación entre meses.
- Programación de entregas por fecha, hora, cliente y detalle.
- Listado de entregas programadas.

### Configuración
- Activación/desactivación de módulos: envases, calendario, finanzas, proveedores, reportes y alertas de stock.
- Los módulos desactivados se ocultan del menú lateral.

### Persistencia y despliegue
- No se conecta a Supabase ni a ninguna base de datos.
- Los cambios de productos, clientes, pedidos, movimientos financieros, agenda y configuración se guardan en el almacenamiento local del navegador (localStorage) de ese dispositivo/navegador.
- Los datos de ejemplo son demostrativos. localStorage no sincroniza entre computadoras ni usuarios.
- Proyecto Vite: en Vercel usar Root Directory `./`, Build Command `npm run build` y Output Directory `dist`.


## SodaFlow v0.5 — roles, proveedores y estadísticas

### Menú financiero simplificado
- El apartado Finanzas contiene únicamente Finanzas y Cobranzas.
- Se quitaron del menú Cuenta corriente, Caja y Reportes.
- Inventario se retiró del menú de operaciones.

### Usuarios y permisos
- Roles de demostración: Administrador y Empleado.
- El administrador ve todos los módulos y los datos globales de ventas, costos, ingresos, egresos, proveedores y estadísticas.
- El empleado ve únicamente Dashboard operativo, Clientes de su zona, Pedidos asignados, Rutas y reparto, Calendario, Cobranzas y Envases retornables.
- Se puede asociar un usuario con un repartidor existente.
- Los pedidos y entregas pueden asignarse a un repartidor. La vista de empleado filtra sus pedidos y agenda por asociación/zona.
- El selector de usuario permite probar los perfiles en la demostración. No es autenticación real ni un control de seguridad de producción.

### Proveedores
- Contactos de ejemplo: producción propia de soda, Aguas del Centro y Hielo Polar.
- Alta y baja de contactos con empresa, contacto, teléfono, email, dirección y observaciones.
- Registro de compras con proveedor, producto, cantidad, costo unitario, importe, fecha, método de pago (efectivo, transferencia, cheque u otro), estado y observaciones.
- Las compras pagadas se reflejan como egreso en Finanzas.
- La compra actualiza el costo del producto, su proveedor y el stock.

### Listas de precios
- Cada producto conserva precio de costo/proveedor y precio de venta al cliente.
- Se visualiza margen bruto unitario.
- La ficha del producto muestra el precio de venta al cliente; la lista de precios muestra costo y venta.

### Estadísticas
- Panel independiente del Dashboard.
- Indicadores de ventas, ingresos, egresos, resultado, pedidos, clientes, deuda pendiente y agenda.
- Gráficos de actividad financiera, ventas por pedido y estados de pedidos.
- Tablas de rendimiento de empleados y compras a proveedores.
- Dashboard queda reservado para indicadores principales y accesos rápidos.

### Datos de demostración
- Se amplió el conjunto inicial con clientes, pedidos, proveedores, compras, empleados, vehículos, usuarios y entregas de ejemplo.
- Los datos siguen guardándose en localStorage. Para una instalación nueva, el navegador carga los datos iniciales de demostración; una instalación que ya tenga datos locales conserva sus datos guardados.

### Próxima versión
- La integración con WhatsApp y la recepción de pedidos/presupuestos mediante IA quedan fuera de esta versión, tal como se acordó. Se podrán incorporar después para alimentar Pedidos, Calendario, Clientes y el flujo operativo.
