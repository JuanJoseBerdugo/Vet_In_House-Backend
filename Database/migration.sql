-- Vet In House - Supabase migration
-- Ejecutar primero este archivo en Supabase SQL Editor.
-- Luego puedes ejecutar Database/seed.sql si quieres datos de prueba.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  nombre text not null,
  email text not null unique,
  telefono text,
  foto_url text,
  rol text not null default 'cliente' check (rol in ('cliente', 'paseador', 'veterinario', 'peluquero', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.paseadores (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  documento_url text,
  biografia text,
  estado_verificacion text not null default 'pendiente'
    check (estado_verificacion in ('pendiente', 'aprobado', 'rechazado')),
  disponible boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.mascotas (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  nombre text not null,
  raza text not null,
  peso numeric(8, 2),
  edad integer,
  foto_url text,
  indicaciones_medicas text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.tarifas (
  id uuid primary key default gen_random_uuid(),
  tipo_servicio text not null check (tipo_servicio in ('paseo', 'veterinaria', 'peluqueria', 'paseo_grupal', 'paseo_premium', 'paseo_nocturno')),
  precio_por_hora numeric(12, 2) not null check (precio_por_hora >= 0),
  precio_base numeric(12, 2) not null default 0 check (precio_base >= 0),
  activa boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.servicios (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references auth.users(id) on delete cascade,
  paseador_id uuid references auth.users(id) on delete set null,
  mascota_id uuid not null references public.mascotas(id) on delete cascade,
  tipo_servicio text not null default 'paseo' check (tipo_servicio in ('paseo', 'veterinaria', 'peluqueria')),
  horas numeric(5, 2) not null check (horas > 0),
  tarifa_por_hora numeric(12, 2) not null check (tarifa_por_hora >= 0),
  tarifa_total numeric(12, 2) not null check (tarifa_total >= 0),
  estado text not null default 'buscando'
    check (estado in ('buscando', 'aceptado', 'en_progreso', 'finalizado', 'cancelado')),
  ubicacion_lat numeric(10, 7),
  ubicacion_lng numeric(10, 7),
  direccion text,
  notas text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.tracking (
  id uuid primary key default gen_random_uuid(),
  servicio_id uuid not null references public.servicios(id) on delete cascade,
  latitud numeric(10, 7) not null,
  longitud numeric(10, 7) not null,
  timestamp timestamptz not null default now()
);

create table if not exists public.productos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  descripcion text,
  precio numeric(12, 2) not null check (precio >= 0),
  categoria text not null,
  foto_url text,
  stock integer not null default 0 check (stock >= 0),
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pedidos (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references auth.users(id) on delete cascade,
  total numeric(12, 2) not null check (total >= 0),
  estado text not null default 'pendiente'
    check (estado in ('pendiente', 'pagado', 'enviado', 'entregado', 'cancelado')),
  direccion_envio text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pedido_items (
  id uuid primary key default gen_random_uuid(),
  pedido_id uuid not null references public.pedidos(id) on delete cascade,
  producto_id uuid not null references public.productos(id),
  cantidad integer not null check (cantidad > 0),
  precio_unitario numeric(12, 2) not null check (precio_unitario >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.pagos (
  id uuid primary key default gen_random_uuid(),
  servicio_id uuid references public.servicios(id) on delete cascade,
  pedido_id uuid references public.pedidos(id) on delete cascade,
  cliente_id uuid references auth.users(id) on delete cascade,
  monto numeric(12, 2) not null check (monto > 0),
  metodo text not null check (metodo in ('tarjeta', 'pse', 'nequi', 'daviplata')),
  estado text not null default 'pendiente'
    check (estado in ('pendiente', 'completado', 'rechazado', 'cancelado', 'reembolsado')),
  referencia_externa text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint pagos_un_solo_objetivo check (
    (servicio_id is not null and pedido_id is null)
    or (servicio_id is null and pedido_id is not null)
  )
);

create table if not exists public.vacunas_mascotas (
  id uuid primary key default gen_random_uuid(),
  mascota_id uuid not null references public.mascotas(id) on delete cascade,
  nombre text not null,
  fecha_aplicacion date not null,
  fecha_proxima date,
  veterinario text,
  lote text,
  notas text,
  documento_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.historial_medico_mascotas (
  id uuid primary key default gen_random_uuid(),
  mascota_id uuid not null references public.mascotas(id) on delete cascade,
  tipo text not null default 'consulta',
  titulo text not null,
  descripcion text not null,
  fecha timestamptz not null default now(),
  profesional text,
  documento_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.servicios
  add column if not exists tipo_servicio text not null default 'paseo',
  add column if not exists direccion text;

alter table public.pagos
  add column if not exists cliente_id uuid references auth.users(id) on delete cascade;

alter table public.profiles
  add column if not exists updated_at timestamptz not null default now();

alter table public.paseadores
  add column if not exists updated_at timestamptz not null default now();

alter table public.mascotas
  add column if not exists updated_at timestamptz not null default now();

alter table public.tarifas
  add column if not exists updated_at timestamptz not null default now();

alter table public.productos
  add column if not exists updated_at timestamptz not null default now();

alter table public.pedidos
  add column if not exists updated_at timestamptz not null default now();

alter table public.pagos
  add column if not exists updated_at timestamptz not null default now();

create index if not exists profiles_user_id_idx on public.profiles(user_id);
create index if not exists paseadores_user_id_idx on public.paseadores(user_id);
create index if not exists mascotas_owner_id_idx on public.mascotas(owner_id);
create index if not exists servicios_cliente_id_idx on public.servicios(cliente_id);
create index if not exists servicios_paseador_id_idx on public.servicios(paseador_id);
create index if not exists servicios_mascota_id_idx on public.servicios(mascota_id);
create index if not exists servicios_estado_idx on public.servicios(estado);
create index if not exists tracking_servicio_id_timestamp_idx on public.tracking(servicio_id, timestamp desc);
create index if not exists productos_activo_categoria_idx on public.productos(activo, categoria);
create index if not exists pedidos_cliente_id_idx on public.pedidos(cliente_id);
create index if not exists pedido_items_pedido_id_idx on public.pedido_items(pedido_id);
create index if not exists pagos_cliente_id_idx on public.pagos(cliente_id);
create index if not exists vacunas_mascotas_mascota_id_idx on public.vacunas_mascotas(mascota_id);
create index if not exists historial_medico_mascotas_mascota_id_idx on public.historial_medico_mascotas(mascota_id);

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_paseadores_updated_at on public.paseadores;
create trigger set_paseadores_updated_at before update on public.paseadores
for each row execute function public.set_updated_at();

drop trigger if exists set_mascotas_updated_at on public.mascotas;
create trigger set_mascotas_updated_at before update on public.mascotas
for each row execute function public.set_updated_at();

drop trigger if exists set_tarifas_updated_at on public.tarifas;
create trigger set_tarifas_updated_at before update on public.tarifas
for each row execute function public.set_updated_at();

drop trigger if exists set_servicios_updated_at on public.servicios;
create trigger set_servicios_updated_at before update on public.servicios
for each row execute function public.set_updated_at();

drop trigger if exists set_productos_updated_at on public.productos;
create trigger set_productos_updated_at before update on public.productos
for each row execute function public.set_updated_at();

drop trigger if exists set_pedidos_updated_at on public.pedidos;
create trigger set_pedidos_updated_at before update on public.pedidos
for each row execute function public.set_updated_at();

drop trigger if exists set_pagos_updated_at on public.pagos;
create trigger set_pagos_updated_at before update on public.pagos
for each row execute function public.set_updated_at();

drop trigger if exists set_vacunas_mascotas_updated_at on public.vacunas_mascotas;
create trigger set_vacunas_mascotas_updated_at before update on public.vacunas_mascotas
for each row execute function public.set_updated_at();

drop trigger if exists set_historial_medico_mascotas_updated_at on public.historial_medico_mascotas;
create trigger set_historial_medico_mascotas_updated_at before update on public.historial_medico_mascotas
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.paseadores enable row level security;
alter table public.mascotas enable row level security;
alter table public.tarifas enable row level security;
alter table public.servicios enable row level security;
alter table public.tracking enable row level security;
alter table public.productos enable row level security;
alter table public.pedidos enable row level security;
alter table public.pedido_items enable row level security;
alter table public.pagos enable row level security;
alter table public.vacunas_mascotas enable row level security;
alter table public.historial_medico_mascotas enable row level security;

drop policy if exists profiles_own_read on public.profiles;
create policy profiles_own_read on public.profiles
for select to authenticated using (user_id = auth.uid());

drop policy if exists profiles_own_insert on public.profiles;
create policy profiles_own_insert on public.profiles
for insert to authenticated with check (user_id = auth.uid());

drop policy if exists profiles_own_update on public.profiles;
create policy profiles_own_update on public.profiles
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists paseadores_public_read on public.paseadores;
create policy paseadores_public_read on public.paseadores
for select to anon, authenticated using (estado_verificacion = 'aprobado' or user_id = auth.uid());

drop policy if exists paseadores_own_write on public.paseadores;
create policy paseadores_own_write on public.paseadores
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists mascotas_owner_all on public.mascotas;
create policy mascotas_owner_all on public.mascotas
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists tarifas_public_read on public.tarifas;
create policy tarifas_public_read on public.tarifas
for select to anon, authenticated using (activa = true);

drop policy if exists servicios_read_participant_or_available on public.servicios;
create policy servicios_read_participant_or_available on public.servicios
for select to authenticated
using (cliente_id = auth.uid() or paseador_id = auth.uid() or estado = 'buscando');

drop policy if exists servicios_insert_owner on public.servicios;
create policy servicios_insert_owner on public.servicios
for insert to authenticated
with check (
  cliente_id = auth.uid()
  and exists (
    select 1 from public.mascotas m
    where m.id = mascota_id and m.owner_id = auth.uid()
  )
);

drop policy if exists servicios_update_participant on public.servicios;
create policy servicios_update_participant on public.servicios
for update to authenticated
using (cliente_id = auth.uid() or paseador_id = auth.uid() or (estado = 'buscando' and paseador_id is null))
with check (cliente_id = auth.uid() or paseador_id = auth.uid());

drop policy if exists tracking_participant_read on public.tracking;
create policy tracking_participant_read on public.tracking
for select to authenticated
using (
  exists (
    select 1 from public.servicios s
    where s.id = servicio_id
    and (s.cliente_id = auth.uid() or s.paseador_id = auth.uid())
  )
);

drop policy if exists tracking_paseador_insert on public.tracking;
create policy tracking_paseador_insert on public.tracking
for insert to authenticated
with check (
  exists (
    select 1 from public.servicios s
    where s.id = servicio_id and s.paseador_id = auth.uid()
  )
);

drop policy if exists productos_public_read on public.productos;
create policy productos_public_read on public.productos
for select to anon, authenticated using (activo = true);

drop policy if exists pedidos_owner_read on public.pedidos;
create policy pedidos_owner_read on public.pedidos
for select to authenticated using (cliente_id = auth.uid());

drop policy if exists pedidos_owner_insert on public.pedidos;
create policy pedidos_owner_insert on public.pedidos
for insert to authenticated with check (cliente_id = auth.uid());

drop policy if exists pedidos_owner_cancel on public.pedidos;
create policy pedidos_owner_cancel on public.pedidos
for update to authenticated using (cliente_id = auth.uid()) with check (cliente_id = auth.uid());

drop policy if exists pedido_items_owner_read on public.pedido_items;
create policy pedido_items_owner_read on public.pedido_items
for select to authenticated
using (
  exists (
    select 1 from public.pedidos p
    where p.id = pedido_id and p.cliente_id = auth.uid()
  )
);

drop policy if exists pedido_items_owner_insert on public.pedido_items;
create policy pedido_items_owner_insert on public.pedido_items
for insert to authenticated
with check (
  exists (
    select 1 from public.pedidos p
    where p.id = pedido_id and p.cliente_id = auth.uid()
  )
);

drop policy if exists pagos_owner_read on public.pagos;
create policy pagos_owner_read on public.pagos
for select to authenticated
using (
  cliente_id = auth.uid()
  or exists (select 1 from public.servicios s where s.id = servicio_id and s.cliente_id = auth.uid())
  or exists (select 1 from public.pedidos p where p.id = pedido_id and p.cliente_id = auth.uid())
);

drop policy if exists pagos_owner_insert on public.pagos;
create policy pagos_owner_insert on public.pagos
for insert to authenticated
with check (
  cliente_id = auth.uid()
  and (
    exists (select 1 from public.servicios s where s.id = servicio_id and s.cliente_id = auth.uid())
    or exists (select 1 from public.pedidos p where p.id = pedido_id and p.cliente_id = auth.uid())
  )
);

drop policy if exists vacunas_owner_all on public.vacunas_mascotas;
create policy vacunas_owner_all on public.vacunas_mascotas
for all to authenticated
using (
  exists (
    select 1 from public.mascotas m
    where m.id = mascota_id and m.owner_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.mascotas m
    where m.id = mascota_id and m.owner_id = auth.uid()
  )
);

drop policy if exists historial_owner_all on public.historial_medico_mascotas;
create policy historial_owner_all on public.historial_medico_mascotas
for all to authenticated
using (
  exists (
    select 1 from public.mascotas m
    where m.id = mascota_id and m.owner_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.mascotas m
    where m.id = mascota_id and m.owner_id = auth.uid()
  )
);

insert into public.tarifas (tipo_servicio, precio_por_hora, precio_base, activa)
values
  ('paseo', 25000, 0, true),
  ('veterinaria', 70000, 15000, true),
  ('peluqueria', 55000, 10000, true)
on conflict do nothing;
