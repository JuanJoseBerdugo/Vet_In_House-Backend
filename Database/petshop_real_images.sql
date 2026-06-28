-- Vet-In-House - imagenes reales para petshop y promociones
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

alter table public.productos
  add column if not exists foto_url text;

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

alter table public.promociones_petshop
  add column if not exists imagen_url text,
  add column if not exists cta_label text not null default 'Ver promocion',
  add column if not exists tipo text not null default 'petshop',
  add column if not exists descuento_porcentaje integer,
  add column if not exists producto_id uuid references public.productos(id) on delete set null,
  add column if not exists fecha_inicio date,
  add column if not exists fecha_fin date,
  add column if not exists orden integer not null default 0,
  add column if not exists activo boolean not null default true,
  add column if not exists created_at timestamptz not null default now(),
  add column if not exists updated_at timestamptz not null default now();

create index if not exists promociones_petshop_activo_orden_idx
  on public.promociones_petshop(activo, orden);

drop trigger if exists set_promociones_petshop_updated_at on public.promociones_petshop;
create trigger set_promociones_petshop_updated_at before update on public.promociones_petshop
for each row execute function public.set_updated_at();

alter table public.promociones_petshop enable row level security;

drop policy if exists promociones_petshop_public_read on public.promociones_petshop;
create policy promociones_petshop_public_read on public.promociones_petshop
for select to anon, authenticated using (
  activo = true
  and (fecha_inicio is null or fecha_inicio <= current_date)
  and (fecha_fin is null or fecha_fin >= current_date)
);

-- Catalogo principal que ya aparece en la vista Tienda.
insert into public.productos (id, nombre, descripcion, precio, categoria, foto_url, stock, activo)
values
  (
    'f1000000-0000-0000-0000-000000000001',
    'Correa Retráctil 5m',
    'Correa automática hasta 5m, ideal para parques. Máximo 25kg.',
    45000,
    'accesorios',
    'https://image.chewy.com/catalog/general/images/flexi-new-classic-plastic-retractable-dog-leash-black-fire-medium-16ft-long-0-8in-wide/img-309542._AC_SX500_SY400_QL75_V1_.jpg',
    30,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000002',
    'Arnés Antipull Talla M',
    'Arnés ergonómico que reduce jalones. Talla M (10-20kg). Reflectivo.',
    62000,
    'accesorios',
    'https://image.chewy.com/catalog/general/images/moe/067f0273-872b-7396-8000-f275415b1243._AC_SX500_SY400_QL75_V1_.jpg',
    25,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000003',
    'Croquetas Royal Canin 3kg',
    'Alimento seco premium para adultos medianos. Bolsa 3kg.',
    89000,
    'alimentacion',
    'https://image.chewy.com/catalog/general/images/moe/0682cc39-bf2a-7a2b-8000-3a659bcd9fca._AC_SX500_SY400_QL75_V1_.jpg',
    50,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000004',
    'Snack Dentales 20 unidades',
    'Galletas limpiadoras de dientes. Sabor pollo. Pack x20.',
    28000,
    'alimentacion',
    'https://image.chewy.com/catalog/general/images/whimzees-by-wellness-value-box-dental-chews-natural-grain-free-dental-dog-treats-large-14-count/img-182456._AC_SX500_SY400_QL75_V1_.jpg',
    80,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000005',
    'Cama Ortopédica Talla L',
    'Cama con espuma ortopédica para perros grandes. Funda lavable.',
    135000,
    'descanso',
    'https://image.chewy.com/catalog/general/images/moe/069ebca0-8053-7c12-8000-dbfff6111d0b._AC_SX500_SY400_QL75_V1_.jpg',
    15,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000006',
    'Juguete Kong Classic M',
    'Juguete rellenable de caucho natural. Ideal para ansiedad. Talla M.',
    35000,
    'juguetes',
    'https://cdn11.bigcommerce.com/s-k3kxaf4rop/images/stencil/1280x1280/products/2003/17372/d6942459-9ca0-4890-a0e2-d3e723874e63_medium__34276.1777362398.jpg?c=1',
    40,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000007',
    'Shampoo Antipulgas 500ml',
    'Shampoo antipulgas para bano de rutina y control externo.',
    22000,
    'higiene',
    'https://image.chewy.com/catalog/general/images/moe/068c1d39-2c20-755f-8000-70964b2cf93c._AC_SX500_SY400_QL75_V1_.jpg',
    60,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000008',
    'GPS Collar Tracker',
    'Rastreador GPS para collar. App Android/iOS. Batería 7 días.',
    189000,
    'tecnologia',
    'https://image.chewy.com/catalog/general/images/moe/0684b311-3494-7ed2-8000-442d8e7bfcb6._SX500_SY400_QL75_V1_.jpg',
    10,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000009',
    'Comedero Automático 2.5L',
    'Dispensador programable de comida. 2.5 litros. 4 comidas/día.',
    145000,
    'alimentacion',
    'https://www.cutepetsmart.com/Uploads/pro/66ac47e15f2bb.jpg',
    12,
    true
  ),
  (
    'f1000000-0000-0000-0000-000000000010',
    'Pañoleta Identificadora',
    'Pañoleta con campo para nombre y teléfono del dueño. Tallas S/M/L.',
    18000,
    'accesorios',
    'https://image.chewy.com/catalog/general/images/boulevard-personalized-remy-buckle-dog-bandana-pink-small/img-190369._AC_SX500_SY400_QL75_V1_.jpg',
    100,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222201',
    'Concentrado VitalCan Adulto 3kg',
    'Alimento balanceado para perros adultos con proteína de alta digestibilidad.',
    78000,
    'Alimentos',
    'https://vitalcan.com/wp-content/uploads/2021/04/balanced-perro-envase-adulto-peque-@2x-600x896.png',
    24,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222202',
    'Snacks Dentales Fresh Bite',
    'Premios para higiene oral y recompensa diaria.',
    24500,
    'Snacks',
    'https://image.chewy.com/catalog/general/images/whimzees-by-wellness-value-box-dental-chews-natural-grain-free-dental-dog-treats-large-14-count/img-182456._AC_SX500_SY400_QL75_V1_.jpg',
    48,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222203',
    'Arena Natural CatCare 4kg',
    'Arena aglomerante con control de olores para gatos.',
    36500,
    'Gatos',
    'https://image.chewy.com/catalog/general/images/moe/06a2be50-c64c-7654-8000-5e405d8bfecb._AC_SX500_SY400_QL75_V1_.jpg',
    36,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222204',
    'Juguete Mordedor EcoBone',
    'Mordedor resistente para juego, ansiedad y limpieza dental.',
    29000,
    'Juguetes',
    'https://i2.wp.com/www.petsplusca.com/wp-content/uploads/2021/04/Petstages-Dogwood-Tough-Dog-Chew-Toy-Medium-SKU-7186400218.jpg?fit=600%2C600&ssl=1',
    30,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222205',
    'Shampoo Hipoalergenico Aloe',
    'Fórmula suave para piel sensible y pelo brillante.',
    42000,
    'Cuidado',
    'https://image.chewy.com/catalog/general/images/moe/068c1d39-2c20-755f-8000-70964b2cf93c._AC_SX500_SY400_QL75_V1_.jpg',
    20,
    true
  ),
  (
    '22222222-2222-4222-8222-222222222206',
    'Correa Reflectiva Urban Walk',
    'Correa cómoda y segura para paseos nocturnos.',
    52000,
    'Paseo',
    'https://image.chewy.com/catalog/general/images/flexi-new-classic-plastic-retractable-dog-leash-black-fire-medium-16ft-long-0-8in-wide/img-309542._AC_SX500_SY400_QL75_V1_.jpg',
    18,
    true
  )
on conflict (id) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  precio = excluded.precio,
  categoria = excluded.categoria,
  foto_url = excluded.foto_url,
  stock = excluded.stock,
  activo = excluded.activo,
  updated_at = now();

insert into public.promociones_petshop (
  id, titulo, descripcion, imagen_url, cta_label, tipo, descuento_porcentaje,
  producto_id, fecha_inicio, fecha_fin, orden, activo
)
values
  (
    '66666666-6666-4666-8666-666666666601',
    'Semana de alimento premium',
    'Descuento en concentrados y snacks dentales para completar la rutina mensual de tu mascota.',
    'https://image.chewy.com/catalog/general/images/moe/0682cc39-bf2a-7a2b-8000-3a659bcd9fca._AC_SX500_SY400_QL75_V1_.jpg',
    'Comprar alimento',
    'temporada',
    18,
    'f1000000-0000-0000-0000-000000000003',
    current_date - 5,
    current_date + 60,
    1,
    true
  ),
  (
    '66666666-6666-4666-8666-666666666602',
    'Kit paseo seguro',
    'Arnés, correa y premios para salidas más cómodas con control y recompensa.',
    'https://image.chewy.com/catalog/general/images/moe/067f0273-872b-7396-8000-f275415b1243._AC_SX500_SY400_QL75_V1_.jpg',
    'Ver kit',
    'petshop',
    15,
    'f1000000-0000-0000-0000-000000000002',
    current_date - 3,
    current_date + 45,
    2,
    true
  ),
  (
    '66666666-6666-4666-8666-666666666603',
    'Cuidado y bano en casa',
    'Shampoo, cuidado suave y beneficios para agendar peluquería domiciliaria.',
    'https://image.chewy.com/catalog/general/images/moe/068c1d39-2c20-755f-8000-70964b2cf93c._AC_SX500_SY400_QL75_V1_.jpg',
    'Agendar spa',
    'servicio',
    12,
    'f1000000-0000-0000-0000-000000000007',
    current_date - 1,
    current_date + 40,
    3,
    true
  ),
  (
    '66666666-6666-4666-8666-666666666604',
    'Tecnologia para mascotas',
    'GPS y comedero automático con beneficios premium para familias con rutinas activas.',
    'https://image.chewy.com/catalog/general/images/moe/0684b311-3494-7ed2-8000-442d8e7bfcb6._SX500_SY400_QL75_V1_.jpg',
    'Ver club',
    'premium',
    20,
    'f1000000-0000-0000-0000-000000000008',
    current_date - 1,
    current_date + 90,
    4,
    true
  )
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
