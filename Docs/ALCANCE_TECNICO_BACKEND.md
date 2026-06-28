# Alcance tecnico backend - Vet In House

## Estado del proyecto

Backend ASP.NET Core con Supabase para autenticacion, persistencia y datos de negocio. El proyecto ya tenia controladores, servicios y entidades para usuarios, mascotas, paseos, tracking, tienda, pedidos y pagos.

## Ajustes aplicados

- Proyecto alineado a `net9.0`, porque el SDK instalado localmente es `.NET 9.0.301`.
- Healthcheck agregado en `GET /api/health`.
- Servicios ampliados para soportar `paseo`, `veterinaria` y `peluqueria`.
- Pagos corregidos para calcular monto real desde servicio o pedido.
- Pedidos protegidos para que el usuario no pueda cambiar pedidos de otros usuarios.
- Tracking protegido para que solo participantes puedan consultar y solo el paseador asignado pueda reportar ubicacion.
- Carnet de vacunas e historial medico agregado por mascota.
- Migracion SQL creada en `Database/migration.sql`.

## API principal

- `POST /api/auth/registro`
- `POST /api/auth/login`
- `GET /api/usuarios/perfil`
- `PUT /api/usuarios/perfil`
- `POST /api/paseadores/verificacion`
- `PATCH /api/paseadores/disponibilidad`
- `GET/POST/PUT/DELETE /api/mascotas`
- `GET/POST /api/mascotas/{mascotaId}/vacunas`
- `GET/POST /api/mascotas/{mascotaId}/historial-medico`
- `POST /api/servicios/solicitar`
- `GET /api/servicios/disponibles`
- `PATCH /api/servicios/{id}/aceptar`
- `PATCH /api/servicios/{id}/estado`
- `GET /api/servicios/historial`
- `POST/GET /api/tracking/{servicioId}`
- `GET /api/productos`
- `GET /api/productos/{id}`
- `POST /api/pedidos`
- `GET /api/pedidos/mis-ordenes`
- `PATCH /api/pedidos/{id}/estado`
- `POST /api/pagos/procesar`

## SQL Supabase

Ejecutar en este orden:

1. `Database/migration.sql`
2. `Database/seed.sql` si quieres datos de prueba

## Brechas para siguiente fase

- Integrar pasarela real de pagos y webhooks.
- Crear roles/admin real para aprobar paseadores y gestionar catalogo.
- Separar proveedores por tipo: paseador, veterinario, peluquero.
- Agregar disponibilidad/calendario por proveedor.
- Mejorar stock con operacion atomica en SQL para evitar carreras en compras simultaneas.
- Agregar tests automatizados.
