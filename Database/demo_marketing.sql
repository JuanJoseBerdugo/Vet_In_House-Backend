-- Vet-In-House - demo marketing, promociones y datos publicos
-- Ejecutar en Supabase SQL Editor despues de Database/migration.sql.
-- Es idempotente: puedes ejecutarlo varias veces sin duplicar datos.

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

create table if not exists public.aliados_servicio (
  id uuid primary key default gen_random_uuid(),
  tipo_servicio text not null check (tipo_servicio in ('paseo', 'veterinaria', 'peluqueria')),
  nombre text not null,
  foto_url text,
  bio text not null,
  rating numeric(3, 2) not null default 5 check (rating >= 0 and rating <= 5),
  reviews integer not null default 0 check (reviews >= 0),
  distancia_km numeric(6, 2) not null default 0 check (distancia_km >= 0),
  eta_min integer not null default 15 check (eta_min >= 0),
  hue integer not null default 150,
  badge text,
  especialidades text not null default '',
  precio_base numeric(12, 2) not null check (precio_base >= 0),
  experiencia_anios integer not null default 0 check (experiencia_anios >= 0),
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.aliados_servicio
  add column if not exists foto_url text;

create table if not exists public.servicio_extras (
  id uuid primary key default gen_random_uuid(),
  tipo_servicio text not null check (tipo_servicio in ('paseo', 'veterinaria', 'peluqueria')),
  nombre text not null,
  descripcion text not null,
  precio numeric(12, 2) not null check (precio >= 0),
  orden integer not null default 0,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.planes_premium (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  descripcion text not null,
  precio_mensual numeric(12, 2) not null check (precio_mensual >= 0),
  etiqueta text,
  beneficios text not null default '',
  orden integer not null default 0,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.promociones_petshop (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  descripcion text not null,
  imagen_url text,
  cta_label text not null default 'Ver promocion',
  tipo text not null default 'petshop' check (tipo in ('petshop', 'premium', 'servicio', 'temporada')),
  descuento_porcentaje integer check (descuento_porcentaje is null or (descuento_porcentaje >= 0 and descuento_porcentaje <= 95)),
  producto_id uuid references public.productos(id) on delete set null,
  fecha_inicio date,
  fecha_fin date,
  orden integer not null default 0,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.resenas_servicios (
  id uuid primary key default gen_random_uuid(),
  aliado_id uuid not null references public.aliados_servicio(id) on delete cascade,
  servicio_id uuid references public.servicios(id) on delete set null,
  cliente_nombre text not null,
  rating numeric(3, 2) not null check (rating >= 0 and rating <= 5),
  comentario text not null,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.disponibilidad_aliados (
  id uuid primary key default gen_random_uuid(),
  aliado_id uuid not null references public.aliados_servicio(id) on delete cascade,
  dia_semana integer not null check (dia_semana between 0 and 6),
  hora_inicio text not null,
  hora_fin text not null,
  activo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists aliados_servicio_tipo_activo_idx
  on public.aliados_servicio(tipo_servicio, activo);

create index if not exists servicio_extras_tipo_activo_idx
  on public.servicio_extras(tipo_servicio, activo, orden);

create index if not exists promociones_petshop_activo_orden_idx
  on public.promociones_petshop(activo, orden);

create index if not exists resenas_servicios_aliado_idx
  on public.resenas_servicios(aliado_id, activo, created_at desc);

create index if not exists disponibilidad_aliados_aliado_idx
  on public.disponibilidad_aliados(aliado_id, activo, dia_semana);

drop trigger if exists set_aliados_servicio_updated_at on public.aliados_servicio;
create trigger set_aliados_servicio_updated_at before update on public.aliados_servicio
for each row execute function public.set_updated_at();

drop trigger if exists set_servicio_extras_updated_at on public.servicio_extras;
create trigger set_servicio_extras_updated_at before update on public.servicio_extras
for each row execute function public.set_updated_at();

drop trigger if exists set_planes_premium_updated_at on public.planes_premium;
create trigger set_planes_premium_updated_at before update on public.planes_premium
for each row execute function public.set_updated_at();

drop trigger if exists set_promociones_petshop_updated_at on public.promociones_petshop;
create trigger set_promociones_petshop_updated_at before update on public.promociones_petshop
for each row execute function public.set_updated_at();

drop trigger if exists set_resenas_servicios_updated_at on public.resenas_servicios;
create trigger set_resenas_servicios_updated_at before update on public.resenas_servicios
for each row execute function public.set_updated_at();

drop trigger if exists set_disponibilidad_aliados_updated_at on public.disponibilidad_aliados;
create trigger set_disponibilidad_aliados_updated_at before update on public.disponibilidad_aliados
for each row execute function public.set_updated_at();

alter table public.aliados_servicio enable row level security;
alter table public.servicio_extras enable row level security;
alter table public.planes_premium enable row level security;
alter table public.promociones_petshop enable row level security;
alter table public.resenas_servicios enable row level security;
alter table public.disponibilidad_aliados enable row level security;

drop policy if exists aliados_servicio_public_read on public.aliados_servicio;
create policy aliados_servicio_public_read on public.aliados_servicio
for select to anon, authenticated using (activo = true);

drop policy if exists servicio_extras_public_read on public.servicio_extras;
create policy servicio_extras_public_read on public.servicio_extras
for select to anon, authenticated using (activo = true);

drop policy if exists planes_premium_public_read on public.planes_premium;
create policy planes_premium_public_read on public.planes_premium
for select to anon, authenticated using (activo = true);

drop policy if exists promociones_petshop_public_read on public.promociones_petshop;
create policy promociones_petshop_public_read on public.promociones_petshop
for select to anon, authenticated using (
  activo = true
  and (fecha_inicio is null or fecha_inicio <= current_date)
  and (fecha_fin is null or fecha_fin >= current_date)
);

drop policy if exists resenas_servicios_public_read on public.resenas_servicios;
create policy resenas_servicios_public_read on public.resenas_servicios
for select to anon, authenticated using (activo = true);

drop policy if exists disponibilidad_aliados_public_read on public.disponibilidad_aliados;
create policy disponibilidad_aliados_public_read on public.disponibilidad_aliados
for select to anon, authenticated using (activo = true);

-- Tarifas base usadas por el flujo de reserva.
insert into public.tarifas (id, tipo_servicio, precio_por_hora, precio_base, activa)
values
  ('11111111-1111-4111-8111-111111111101', 'paseo', 25000, 0, true),
  ('11111111-1111-4111-8111-111111111102', 'veterinaria', 70000, 15000, true),
  ('11111111-1111-4111-8111-111111111103', 'peluqueria', 55000, 10000, true)
on conflict (id) do update set
  tipo_servicio = excluded.tipo_servicio,
  precio_por_hora = excluded.precio_por_hora,
  precio_base = excluded.precio_base,
  activa = excluded.activa,
  updated_at = now();

-- Productos demo para petshop.
insert into public.productos (id, nombre, descripcion, precio, categoria, foto_url, stock, activo)
values
  ('22222222-2222-4222-8222-222222222201', 'Concentrado VitalCan Adulto 3kg', 'Alimento balanceado para perros adultos con proteina de alta digestibilidad.', 78000, 'Alimentos', 'https://vitalcan.com/wp-content/uploads/2021/04/balanced-perro-envase-adulto-peque-@2x-600x896.png', 24, true),
  ('22222222-2222-4222-8222-222222222202', 'Snacks Dentales Fresh Bite', 'Premios para higiene oral y recompensa diaria.', 24500, 'Snacks', 'https://image.chewy.com/catalog/general/images/whimzees-by-wellness-value-box-dental-chews-natural-grain-free-dental-dog-treats-large-14-count/img-182456._AC_SX500_SY400_QL75_V1_.jpg', 48, true),
  ('22222222-2222-4222-8222-222222222203', 'Arena Natural CatCare 4kg', 'Arena aglomerante con control de olores para gatos.', 36500, 'Gatos', 'https://image.chewy.com/catalog/general/images/moe/06a2be50-c64c-7654-8000-5e405d8bfecb._AC_SX500_SY400_QL75_V1_.jpg', 36, true),
  ('22222222-2222-4222-8222-222222222204', 'Juguete Mordedor EcoBone', 'Mordedor resistente para juego, ansiedad y limpieza dental.', 29000, 'Juguetes', 'https://i2.wp.com/www.petsplusca.com/wp-content/uploads/2021/04/Petstages-Dogwood-Tough-Dog-Chew-Toy-Medium-SKU-7186400218.jpg?fit=600%2C600&ssl=1', 30, true),
  ('22222222-2222-4222-8222-222222222205', 'Shampoo Hipoalergenico Aloe', 'Formula suave para piel sensible y pelo brillante.', 42000, 'Cuidado', 'https://image.chewy.com/catalog/general/images/moe/068c1d39-2c20-755f-8000-70964b2cf93c._AC_SX500_SY400_QL75_V1_.jpg', 20, true),
  ('22222222-2222-4222-8222-222222222206', 'Correa Reflectiva Urban Walk', 'Correa comoda y segura para paseos nocturnos.', 52000, 'Paseo', 'https://image.chewy.com/catalog/general/images/flexi-new-classic-plastic-retractable-dog-leash-black-fire-medium-16ft-long-0-8in-wide/img-309542._AC_SX500_SY400_QL75_V1_.jpg', 18, true)
on conflict (id) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  precio = excluded.precio,
  categoria = excluded.categoria,
  foto_url = excluded.foto_url,
  stock = excluded.stock,
  activo = excluded.activo,
  updated_at = now();

-- Aliados demo por servicio.
insert into public.aliados_servicio (
  id, tipo_servicio, nombre, foto_url, bio, rating, reviews, distancia_km, eta_min, hue,
  badge, especialidades, precio_base, experiencia_anios, activo
)
values
  ('33333333-3333-4333-8333-333333333301', 'paseo', 'Carlos Rodriguez', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=480&q=80', 'Estudiante de veterinaria con experiencia en razas grandes y rutas seguras por parques cercanos.', 4.90, 184, 0.60, 6, 150, 'Mas pedido', 'Razas grandes|Cachorros|Adiestramiento basico', 25000, 3, true),
  ('33333333-3333-4333-8333-333333333302', 'paseo', 'Maria Gonzalez', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=480&q=80', 'Biologa y paseadora premium. Ideal para perros senior, nerviosos o rutinas largas.', 4.85, 142, 1.10, 11, 320, 'Premium', 'Senior|Perros nerviosos|Rutas largas', 28000, 5, true),
  ('33333333-3333-4333-8333-333333333303', 'paseo', 'Andres Lopez', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=480&q=80', 'Entrenador canino certificado para perros con ansiedad, necesidades especiales o paseos multiperro.', 4.78, 96, 1.80, 14, 200, null, 'Ansiedad|Necesidades especiales|Multiperros', 30000, 7, true),
  ('33333333-3333-4333-8333-333333333304', 'veterinaria', 'Dra. Valentina Ramirez', 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&w=480&q=80', 'Medica veterinaria con maestria en medicina interna y controles preventivos a domicilio.', 4.95, 312, 1.40, 35, 240, 'Especialista', 'Medicina interna|Vacunas|Geriatria', 80000, 8, true),
  ('33333333-3333-4333-8333-333333333305', 'veterinaria', 'Dr. Felipe Mendez', 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?auto=format&fit=crop&w=480&q=80', 'Especialista en dermatologia y nutricion canina/felina con atencion empatica.', 4.85, 198, 2.20, 45, 30, null, 'Dermatologia|Nutricion|Felinos', 90000, 12, true),
  ('33333333-3333-4333-8333-333333333306', 'veterinaria', 'Dra. Camila Soto', 'https://images.unsplash.com/photo-1594824476967-48c8b964273f?auto=format&fit=crop&w=480&q=80', 'Veterinaria de urgencias, cirugia menor y estabilizacion inicial en casa.', 4.78, 144, 3.00, 55, 350, 'Urgencias 24/7', 'Urgencias|Cirugia menor|Trauma', 120000, 10, true),
  ('33333333-3333-4333-8333-333333333307', 'peluqueria', 'Spa Pelusa', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=480&q=80', 'Spa movil con bano, corte, limpieza de oidos, unas y aromaterapia suave.', 4.90, 278, 1.00, 25, 320, 'Mas pedido', 'Bano completo|Corte de raza|Razas pequenas', 55000, 6, true),
  ('33333333-3333-4333-8333-333333333308', 'peluqueria', 'Glamour Pets', 'https://images.unsplash.com/photo-1547425260-76bcadfb4f2c?auto=format&fit=crop&w=480&q=80', 'Corte tijera, productos hipoalergenicos y manejo cuidadoso de razas dificiles.', 4.82, 193, 1.70, 30, 280, null, 'Corte tijera|Hipoalergenico|Razas grandes', 65000, 9, true),
  ('33333333-3333-4333-8333-333333333309', 'peluqueria', 'Soft Paws Express', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=480&q=80', 'Servicio rapido y carinoso para cachorros o perros nerviosos.', 4.74, 121, 2.60, 40, 200, 'Express', 'Express 1h|Cachorros|Perros nerviosos', 45000, 4, true)
on conflict (id) do update set
  tipo_servicio = excluded.tipo_servicio,
  nombre = excluded.nombre,
  foto_url = excluded.foto_url,
  bio = excluded.bio,
  rating = excluded.rating,
  reviews = excluded.reviews,
  distancia_km = excluded.distancia_km,
  eta_min = excluded.eta_min,
  hue = excluded.hue,
  badge = excluded.badge,
  especialidades = excluded.especialidades,
  precio_base = excluded.precio_base,
  experiencia_anios = excluded.experiencia_anios,
  activo = excluded.activo,
  updated_at = now();

-- Extras demo por servicio.
insert into public.servicio_extras (id, tipo_servicio, nombre, descripcion, precio, orden, activo)
values
  ('44444444-4444-4444-8444-444444444401', 'paseo', 'Reporte fotografico', 'Fotos y resumen al finalizar el paseo.', 5000, 1, true),
  ('44444444-4444-4444-8444-444444444402', 'paseo', 'Snacks premium', 'Recompensas saludables durante la ruta.', 8000, 2, true),
  ('44444444-4444-4444-8444-444444444403', 'paseo', '30 min adicionales', 'Mas tiempo al aire libre y olfateo.', 12000, 3, true),
  ('44444444-4444-4444-8444-444444444404', 'veterinaria', 'Vacuna antirrabica', 'Aplicacion con certificado para carnet.', 35000, 1, true),
  ('44444444-4444-4444-8444-444444444405', 'veterinaria', 'Desparasitacion', 'Interna y externa segun peso.', 25000, 2, true),
  ('44444444-4444-4444-8444-444444444406', 'veterinaria', 'Hemograma express', 'Toma de muestra con resultados en 24h.', 60000, 3, true),
  ('44444444-4444-4444-8444-444444444407', 'peluqueria', 'Perfume hipoalergenico', 'Aroma suave y seguro para piel sensible.', 8000, 1, true),
  ('44444444-4444-4444-8444-444444444408', 'peluqueria', 'Limado de unas', 'Acabado suave sin bordes incomodos.', 12000, 2, true),
  ('44444444-4444-4444-8444-444444444409', 'peluqueria', 'Mascarilla spa', 'Hidratacion profunda para pelo y piel.', 20000, 3, true)
on conflict (id) do update set
  tipo_servicio = excluded.tipo_servicio,
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  precio = excluded.precio,
  orden = excluded.orden,
  activo = excluded.activo,
  updated_at = now();

-- Planes premium demo.
insert into public.planes_premium (id, nombre, descripcion, precio_mensual, etiqueta, beneficios, orden, activo)
values
  ('55555555-5555-4555-8555-555555555501', 'Club Premium Familiar', 'Beneficios para hogares con una o varias mascotas y rutinas activas.', 29900, 'Mas popular', 'Paseos con prioridad|20% de descuento en salud preventiva|Promociones especiales de petshop|Soporte prioritario en servicios activos', 1, true),
  ('55555555-5555-4555-8555-555555555502', 'Club Salud', 'Pensado para mascotas que necesitan seguimiento medico frecuente.', 39900, 'Salud', 'Recordatorios de vacunas|10% en hemogramas y controles|Historial clinico priorizado|Canal rapido con veterinarios', 2, true),
  ('55555555-5555-4555-8555-555555555503', 'Club Paseos', 'Ideal para perros con energia alta o familias con poco tiempo.', 34900, 'Paseos', 'Paseos con prioridad|Reporte fotografico incluido|Rutas extendidas con descuento|Paseadores mejor calificados', 3, true)
on conflict (id) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  precio_mensual = excluded.precio_mensual,
  etiqueta = excluded.etiqueta,
  beneficios = excluded.beneficios,
  orden = excluded.orden,
  activo = excluded.activo,
  updated_at = now();

-- Promociones demo.
insert into public.promociones_petshop (
  id, titulo, descripcion, imagen_url, cta_label, tipo, descuento_porcentaje,
  producto_id, fecha_inicio, fecha_fin, orden, activo
)
values
  ('66666666-6666-4666-8666-666666666601', 'Semana de alimento premium', 'Descuento en concentrados y snacks dentales para completar la rutina mensual de tu mascota.', 'https://vitalcan.com/wp-content/uploads/2021/04/balanced-perro-envase-adulto-peque-@2x-600x896.png', 'Comprar alimento', 'temporada', 18, '22222222-2222-4222-8222-222222222201', current_date - 5, current_date + 60, 1, true),
  ('66666666-6666-4666-8666-666666666602', 'Kit paseo seguro', 'Arnes, correa y premios para salidas mas comodas con control y recompensa.', 'https://image.chewy.com/catalog/general/images/moe/067f0273-872b-7396-8000-f275415b1243._AC_SX500_SY400_QL75_V1_.jpg', 'Ver kit', 'petshop', 15, '22222222-2222-4222-8222-222222222206', current_date - 3, current_date + 45, 2, true),
  ('66666666-6666-4666-8666-666666666603', 'Cuidado y bano en casa', 'Shampoo, cuidado suave y beneficios para agendar peluqueria domiciliaria.', 'https://image.chewy.com/catalog/general/images/moe/068c1d39-2c20-755f-8000-70964b2cf93c._AC_SX500_SY400_QL75_V1_.jpg', 'Agendar spa', 'servicio', 12, '22222222-2222-4222-8222-222222222205', current_date - 1, current_date + 40, 3, true),
  ('66666666-6666-4666-8666-666666666604', 'Tecnologia para mascotas', 'GPS y comedero automatico con beneficios premium para familias con rutinas activas.', 'https://image.chewy.com/catalog/general/images/moe/0684b311-3494-7ed2-8000-442d8e7bfcb6._SX500_SY400_QL75_V1_.jpg', 'Ver club', 'premium', 20, null, current_date - 1, current_date + 90, 4, true)
on conflict (id) do update set
  titulo = excluded.titulo,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  cta_label = excluded.cta_label,
  tipo = excluded.tipo,
  descuento_porcentaje = excluded.descuento_porcentaje,
  producto_id = excluded.producto_id,
  fecha_inicio = excluded.fecha_inicio,
  fecha_fin = excluded.fecha_fin,
  orden = excluded.orden,
  activo = excluded.activo,
  updated_at = now();

-- Resenas demo por aliado.
insert into public.resenas_servicios (id, aliado_id, cliente_nombre, rating, comentario, activo, created_at)
values
  ('77777777-7777-4777-8777-777777777701', '33333333-3333-4333-8333-333333333301', 'Laura P.', 5.00, 'Carlos llego puntual y envio fotos durante todo el paseo.', true, now() - interval '4 days'),
  ('77777777-7777-4777-8777-777777777702', '33333333-3333-4333-8333-333333333302', 'Andres M.', 4.80, 'Maria manejo perfecto a mi perrita nerviosa.', true, now() - interval '8 days'),
  ('77777777-7777-4777-8777-777777777703', '33333333-3333-4333-8333-333333333304', 'Camila R.', 5.00, 'La doctora explico todo con calma y actualizo el carnet.', true, now() - interval '2 days'),
  ('77777777-7777-4777-8777-777777777704', '33333333-3333-4333-8333-333333333305', 'Sergio T.', 4.70, 'Excelente orientacion de nutricion para mi gato.', true, now() - interval '11 days'),
  ('77777777-7777-4777-8777-777777777705', '33333333-3333-4333-8333-333333333307', 'Valentina C.', 4.90, 'El bano quedo impecable y mi perro no se estreso.', true, now() - interval '5 days'),
  ('77777777-7777-4777-8777-777777777706', '33333333-3333-4333-8333-333333333308', 'Mateo G.', 4.80, 'Muy buen corte de raza y productos suaves.', true, now() - interval '9 days')
on conflict (id) do update set
  aliado_id = excluded.aliado_id,
  cliente_nombre = excluded.cliente_nombre,
  rating = excluded.rating,
  comentario = excluded.comentario,
  activo = excluded.activo,
  created_at = excluded.created_at,
  updated_at = now();

-- Disponibilidad demo de aliados.
insert into public.disponibilidad_aliados (id, aliado_id, dia_semana, hora_inicio, hora_fin, activo)
values
  ('88888888-8888-4888-8888-888888888801', '33333333-3333-4333-8333-333333333301', 1, '07:00', '11:00', true),
  ('88888888-8888-4888-8888-888888888802', '33333333-3333-4333-8333-333333333301', 3, '15:00', '19:00', true),
  ('88888888-8888-4888-8888-888888888803', '33333333-3333-4333-8333-333333333304', 2, '09:00', '14:00', true),
  ('88888888-8888-4888-8888-888888888804', '33333333-3333-4333-8333-333333333304', 5, '08:00', '12:00', true),
  ('88888888-8888-4888-8888-888888888805', '33333333-3333-4333-8333-333333333307', 4, '10:00', '17:00', true),
  ('88888888-8888-4888-8888-888888888806', '33333333-3333-4333-8333-333333333307', 6, '09:00', '13:00', true)
on conflict (id) do update set
  aliado_id = excluded.aliado_id,
  dia_semana = excluded.dia_semana,
  hora_inicio = excluded.hora_inicio,
  hora_fin = excluded.hora_fin,
  activo = excluded.activo,
  updated_at = now();
