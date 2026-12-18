# SodaFlow — versión integrada 1.0.0 (prototipo funcional)

Esta entrega reúne en una sola versión las etapas comerciales v0.7, v0.8 y v0.9:
- Pedidos, catálogo de productos, clientes y navegación.
- Finanzas, cobranzas, saldos de clientes y movimientos de envases retornables.
- Personal, vehículos, asignación de pedidos y pantallas de reparto existentes en el prototipo.

## Ejecutar
1. Instalar Node.js LTS.
2. En esta carpeta ejecutar `npm install`.
3. Ejecutar `npm run dev`.
4. Abrir la dirección local que informa Vite.

Para compilar: `npm run build`.

## Datos de demostración
Los datos son ficticios. Se guardan en `localStorage` del navegador para poder probar y conservar cambios localmente. No hay base de datos central, autenticación real, sincronización entre dispositivos ni aislamiento multiempresa real. No utilizar para operaciones comerciales reales.

## Alcance y pendientes
Esta versión parte del prototipo 0.6.2 e integra las pantallas y flujos disponibles de las etapas 0.7, 0.8 y 0.9. Se agregó persistencia local para movimientos de envases, empleados y vehículos, y se corrigió la generación secuencial de pedidos y el uso de fechas actuales en cobranzas y reportes.

Es una versión de pruebas para validar el flujo de trabajo. Antes de producción requiere QA funcional en navegador y completar/validar procesos avanzados de reparto, carga y descarga por vehículo, conciliación de caja, combos/alquileres y optimización de rutas. La conexión de base de datos y autenticación queda expresamente para la etapa final.

## Marca
SodaFlow mantiene su identidad de producto. El nombre y logo de la distribuidora son independientes y configurables.
