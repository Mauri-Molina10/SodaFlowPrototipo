# SodaFlow 0.9.0 — Rediseño funcional de demostración

Esta entrega parte del proyecto v0.6.2 y reorganiza los módulos operativos con una interfaz comercial nueva.

## Módulos rediseñados
- **Pedidos:** catálogo visual, carrito de múltiples productos, cantidades, subtotales, descuento, observaciones y confirmación. El pedido confirmado actualiza la cuenta corriente del cliente.
- **Clientes:** tarjetas de clientes y ficha con pedidos, pagos, deuda, direcciones y movimientos de envases. Permite registrar cobranzas parciales y actualiza el saldo.
- **Productos:** catálogo con precio de venta, costo, margen, estado y stock de demostración. Combos de ejemplo y creación de combos.
- **Finanzas:** billetera, saldos netos por método de pago, ventas registradas vs. deuda pendiente, historial de ingresos y egresos.
- **Envases:** registro de entregas, devoluciones y ajustes con historial por cliente.
- **Repartos:** inicio de jornada, selección de empleado y vehículo, carga inicial de productos, pedidos asignados, pedidos especiales/eventos con registro de entregado/usado/devuelto, navegación con Google Maps, carga y recuperación de envases retornables, registro de devoluciones de productos y cierre. La carga descuenta stock demo y las devoluciones lo reintegran.
- **Personal y vehículos:** vistas separadas, asignación de vehículos y gestión mediante formularios existentes.

## Ejecutar localmente
Requiere Node.js LTS.
```bash
npm install
npm run dev
```
Para generar la versión de despliegue:
```bash
npm run build
```

## Datos y limitaciones
Todos los datos son ficticios y se guardan localmente en el navegador. No hay base de datos central, autenticación real, sincronización entre dispositivos ni separación multiempresa garantizada. No usar para operaciones comerciales reales.

La navegación de reparto abre Google Maps con las direcciones cargadas; el orden sugerido y la optimización geográfica avanzada requieren geocodificación y validación posterior. Los mapas no tienen integración de ubicación GPS en vivo. El resumen de reparto puede imprimirse/guardarse como PDF desde el diálogo de impresión del navegador.

WhatsApp e IA no están incluidos. La conexión de base de datos queda para la etapa final acordada.


## v0.9.1 — Ajustes operativos
- Alta de cliente desde el creador de pedidos; queda seleccionado automáticamente y permite continuar el pedido sin salir de la pantalla.
- Alta de cliente con observaciones de acceso/entrega.
- Creación de combos mediante tarjetas visuales de productos, selección múltiple y cantidades por producto.
- Cambio de estado de pedidos reversible: Pendiente → En reparto → Entregado → En reparto.
- Al cerrar un reparto, los campos de carga y devoluciones se reinician a cero.
- Eliminación de empleados, vehículos y usuarios, separada de la desactivación.
- Filtro del dashboard: hoy, 7, 30, 90 días y todo el historial; las ventas y cobros del gráfico se calculan con el período.
- Filtro de clientes: todos, adeuda, al día y vencido. Vencido se calcula a partir de 30 días desde la entrega de pedidos impagos.
- Los empleados pueden consultar la ficha de todos los clientes; los pedidos siguen sujetos a asignación.
