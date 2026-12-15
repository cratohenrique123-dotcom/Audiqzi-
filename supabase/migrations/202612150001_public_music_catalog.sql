-- Audiqzi: catálogo público de músicas publicadas voluntariamente
-- Execute no SQL Editor do Supabase antes de habilitar a publicação no app.

create table if not exists public.public_songs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  artist text,
  album text,
  genre text,
  duration double precision,
  mime text,
  size bigint,
  audio_path text not null unique,
  created_at timestamptz not null default now()
);

create index if not exists public_songs_created_at_idx
  on public.public_songs (created_at desc);
create index if not exists public_songs_title_idx
  on public.public_songs using gin (to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(artist,'')));

alter table public.public_songs enable row level security;

drop policy if exists "Public songs are visible to everyone" on public.public_songs;
create policy "Public songs are visible to everyone"
  on public.public_songs for select using (true);

drop policy if exists "Users publish their own songs" on public.public_songs;
create policy "Users publish their own songs"
  on public.public_songs for insert to authenticated
  with check (auth.uid() = owner_id);

drop policy if exists "Users update their own published songs" on public.public_songs;
create policy "Users update their own published songs"
  on public.public_songs for update to authenticated
  using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "Users remove their own published songs" on public.public_songs;
create policy "Users remove their own published songs"
  on public.public_songs for delete to authenticated
  using (auth.uid() = owner_id);

insert into storage.buckets (id, name, public, file_size_limit)
values ('public-audio', 'public-audio', true, 15728640)
on conflict (id) do update set public = true, file_size_limit = 15728640;

drop policy if exists "Public audio can be streamed" on storage.objects;
create policy "Public audio can be streamed"
  on storage.objects for select using (bucket_id = 'public-audio');

drop policy if exists "Users upload audio to their own folder" on storage.objects;
create policy "Users upload audio to their own folder"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'public-audio'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users update audio in their own folder" on storage.objects;
create policy "Users update audio in their own folder"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'public-audio'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'public-audio'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users delete audio in their own folder" on storage.objects;
create policy "Users delete audio in their own folder"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'public-audio'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
