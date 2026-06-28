-- Vet-In-House - Supabase Storage para fotos de mascotas
-- Ejecutar completo en Supabase SQL Editor.
-- Crea un bucket publico para que las URLs guardadas en mascotas.foto_url
-- se puedan renderizar desde el frontend.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'pet-photos',
  'pet-photos',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

do $$
begin
  if not exists (
    select 1
    from pg_policies
    where schemaname = 'storage'
      and tablename = 'objects'
      and policyname = 'Public read pet photos'
  ) then
    create policy "Public read pet photos"
      on storage.objects
      for select
      to public
      using (bucket_id = 'pet-photos');
  end if;
end $$;
