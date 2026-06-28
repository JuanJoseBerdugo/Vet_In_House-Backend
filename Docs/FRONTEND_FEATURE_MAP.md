# Vet-In-House - mapa de features del dashboard

## Estado actual

Las pestanas nuevas de Paseos, Veterinaria y Peluqueria son front-end y reutilizan el flujo funcional existente:

- `servicios`: reserva de paseo, veterinaria y peluqueria.
- `pagos`: pago asociado a servicio o pedido.
- `mascotas`: perfil de mascota.
- `vacunas_mascotas`: carnet de vacunas.
- `historial_medico_mascotas`: historia clinica.
- `pedidos`, `pedido_items`, `productos`: petshop.

No se requiere ejecutar SQL adicional para probar la version actual.

## Mejoras futuras que si pedirian SQL

Estas tablas no son obligatorias ahora; solo son el siguiente paso si se quiere que el contenido visual deje de ser estatico.

1. `aliados_servicio`
   - Unifica paseadores, veterinarios y peluqueros.
   - Campos sugeridos: `user_id`, `tipo`, `bio`, `rating`, `reviews`, `disponible`, `precio_base`, `foto_url`.

2. `disponibilidad_aliados`
   - Agenda real por aliado.
   - Campos sugeridos: `aliado_id`, `dia_semana`, `hora_inicio`, `hora_fin`, `activo`.

3. `resenas_servicios`
   - Calificaciones reales despues de cada servicio.
   - Campos sugeridos: `servicio_id`, `cliente_id`, `aliado_id`, `rating`, `comentario`.

4. `servicio_extras`
   - Extras dinamicos por tipo de servicio.
   - Campos sugeridos: `tipo_servicio`, `nombre`, `descripcion`, `precio`, `activo`.

5. `planes_premium`
   - Ventajas del club premium parametrizadas.
   - Campos sugeridos: `nombre`, `precio_mensual`, `beneficios`, `activo`.

6. `promociones_petshop`
   - Banners y descuentos de tienda.
   - Campos sugeridos: `titulo`, `descripcion`, `imagen_url`, `producto_id`, `activo`, `fecha_inicio`, `fecha_fin`.

## Recomendacion

Primero prueba el flujo actual de dashboard. Si se ve bien, el siguiente salto natural es crear `aliados_servicio`, `disponibilidad_aliados` y `resenas_servicios`, porque eso reemplazaria los datos mock del front con datos reales desde Supabase.
