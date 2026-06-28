-- Vet-In-House - fix perfiles y roles
-- Ejecutar completo en Supabase SQL Editor.
-- Corrige el check de roles y repara usuarios creados en auth.users
-- que no alcanzaron a crear su fila en public.profiles.

begin;

alter table public.profiles
  drop constraint if exists profiles_rol_check;

update public.profiles
set rol = lower(trim(rol))
where rol is not null;

update public.profiles
set rol = case
  when rol in ('cliente', 'paseador', 'veterinario', 'peluquero', 'admin') then rol
  when rol in ('veterinaria', 'veterinary', 'vet') then 'veterinario'
  when rol in ('peluqueria', 'groomer') then 'peluquero'
  else 'cliente'
end
where rol not in ('cliente', 'paseador', 'veterinario', 'peluquero', 'admin');

alter table public.profiles
  add constraint profiles_rol_check
  check (rol in ('cliente', 'paseador', 'veterinario', 'peluquero', 'admin'));

-- Usuario que se alcanzo a crear en Supabase Auth, pero fallo en profiles.
update public.profiles p
set
  user_id = u.id,
  nombre = 'Elenita Vargas',
  email = u.email,
  rol = 'veterinario',
  updated_at = now()
from auth.users u
where lower(u.email) = lower('xdxdxd2328@gmail.com')
  and (p.user_id = u.id or lower(p.email) = lower(u.email));

insert into public.profiles (user_id, nombre, email, telefono, foto_url, rol)
select
  u.id,
  'Elenita Vargas',
  u.email,
  null,
  null,
  'veterinario'
from auth.users u
where lower(u.email) = lower('xdxdxd2328@gmail.com')
  and not exists (
    select 1
    from public.profiles p
    where p.user_id = u.id
      or lower(p.email) = lower(u.email)
  )
on conflict (user_id) do update set
  nombre = excluded.nombre,
  email = excluded.email,
  telefono = coalesce(profiles.telefono, excluded.telefono),
  foto_url = coalesce(profiles.foto_url, excluded.foto_url),
  rol = excluded.rol,
  updated_at = now();

-- Reparacion general para cualquier otro usuario huerfano de auth.users.
insert into public.profiles (user_id, nombre, email, telefono, foto_url, rol)
select
  u.id,
  coalesce(nullif(u.raw_user_meta_data->>'nombre', ''), split_part(u.email, '@', 1)),
  u.email,
  nullif(u.raw_user_meta_data->>'telefono', ''),
  nullif(u.raw_user_meta_data->>'foto_url', ''),
  'cliente'
from auth.users u
where u.email is not null
  and not exists (
    select 1
    from public.profiles p
    where p.user_id = u.id
      or lower(p.email) = lower(u.email)
  )
on conflict (user_id) do nothing;

commit;
