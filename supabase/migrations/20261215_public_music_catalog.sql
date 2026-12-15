-- Audiqzi: catálogo público de músicas publicadas voluntariamente ("Publicar para todos").
-- Aplicada no projeto mniotlzanpmqrhgjdmvq como migração "audiqzi_public_catalog".
-- Não mexe nas tabelas privadas (profiles, songs, playlists) nem nos buckets audio/images.

create table if not exists public.public_songs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  song_key text not null,
  title text not null check (char_length(title) between 1 and 300),
  artist text,
  album text,
  genre text,
  duration double precision,
  mime text,
  size bigint check (size is null or size <= 15728640),
  audio_path text not null unique,
  cover_path text,
  created_at timestamptz not null default now(),
  constraint public_songs_owner_song_key unique (owner_id, song_key),
  constraint public_songs_audio_in_owner_folder check (split_part(audio_path, '/', 1) = owner_id::text),
  constraint public_songs_cover_in_owner_folder check (cover_path is null or split_part(cover_path, '/', 1) = owner_id::text)
);

create index if not exists public_songs_created_at_idx on public.public_songs (created_at desc);
create index if not exists public_songs_owner_idx on public.public_songs (owner_id);

alter table public.public_songs enable row level security;

grant select on public.public_songs to anon, authenticated;
grant insert, update, delete on public.public_songs to authenticated;

drop policy if exists "public songs readable by everyone" on public.public_songs;
create policy "public songs readable by everyone" on public.public_songs
  for select to anon, authenticated using (true);

drop policy if exists "owner publishes" on public.public_songs;
create policy "owner publishes" on public.public_songs
  for insert to authenticated with check ((select auth.uid()) = owner_id);

drop policy if exists "owner edits published" on public.public_songs;
create policy "owner edits published" on public.public_songs
  for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);

drop policy if exists "owner unpublishes" on public.public_songs;
create policy "owner unpublishes" on public.public_songs
  for delete to authenticated using ((select auth.uid()) = owner_id);

-- Bucket público: qualquer pessoa ouve pelo link público; só o dono envia/apaga na própria pasta.
insert into storage.buckets (id, name, public, file_size_limit)
values ('public-audio', 'public-audio', true, 15728640)
on conflict (id) do update set public = true, file_size_limit = 15728640;

drop policy if exists "public-audio owner select" on storage.objects;
create policy "public-audio owner select" on storage.objects
  for select to authenticated
  using (bucket_id = 'public-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "public-audio owner insert" on storage.objects;
create policy "public-audio owner insert" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'public-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "public-audio owner update" on storage.objects;
create policy "public-audio owner update" on storage.objects
  for update to authenticated
  using (bucket_id = 'public-audio' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'public-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "public-audio owner delete" on storage.objects;
create policy "public-audio owner delete" on storage.objects
  for delete to authenticated
  using (bucket_id = 'public-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);
