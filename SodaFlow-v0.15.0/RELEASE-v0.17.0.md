# SodaFlow v0.17.0

## Cambios
- Al confirmar una entrega, se pregunta si se desea generar el comprobante y abrir WhatsApp.
- La opción «Ahora no» cierra el aviso y conserva el pedido entregado.
- La vista imprimible incorpora controles visibles para volver a SodaFlow e imprimir/guardar como PDF.
- La vista del comprobante incorpora viewport móvil, tabla adaptable y espaciado optimizado para pantallas pequeñas.
- Ajustes responsive de ficha de cliente, acciones, historial, modales y desbordamientos horizontales en celular.

## Limitación conocida
WhatsApp Web/wa.me solo recibe el texto prearmado. Esta versión todavía no adjunta el PDF automáticamente; el usuario debe adjuntarlo. Para compartir el archivo como adjunto desde el menú nativo hace falta generar un Blob PDF real e integrar Web Share API con fallback, pendiente de implementación y pruebas en dispositivos.

## Verificación
ZIP validado estructuralmente. No se pudo ejecutar build de Vite porque la instalación de dependencias no finalizó en el entorno de trabajo.
