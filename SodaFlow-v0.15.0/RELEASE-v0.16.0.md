# SodaFlow v0.16.0

Cambios incorporados sobre la base v0.15.0:

- Selector de método de pago con estilo visual consistente.
- Imágenes de producto en carga de camioneta y devolución al depósito.
- Programación de entregas con sucursal/evento y ubicación específica.
- Conversión de agenda a pedido pendiente conservando fecha, sucursal y ubicación.
- Comprobante imprimible por pedido entregado, con detalle, importes, estado de pago y firma opcional si fue capturada.
- Acciones para generar comprobante y abrir WhatsApp desde el historial de pedidos del cliente.
- Resumen de cuenta semanal, mensual, anual y por rango personalizado desde la ficha del cliente.
- Iconografía para métodos de pago en la billetera financiera.

## Notas importantes

- El comprobante se abre en una vista imprimible del navegador; desde el diálogo de impresión se puede guardar como PDF.
- WhatsApp se abre con un mensaje preparado. Por las limitaciones del enlace wa.me, el PDF debe adjuntarse manualmente al chat.
- La firma se incorpora al comprobante cuando se solicitó y guardó al confirmar la entrega.
- No se modificó el esquema de Supabase: los campos nuevos de agenda/pedido se guardan dentro de los registros JSON ya existentes (`app_records`).
- No se pudo ejecutar `npm run build` en este entorno porque `npm install` agotó el tiempo disponible. Verificar en un entorno con dependencias instaladas antes de publicar.
