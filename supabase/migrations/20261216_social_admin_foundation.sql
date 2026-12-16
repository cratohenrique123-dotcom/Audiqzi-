-- Audiqzi: base de likes públicos, seguidores, perfis públicos e administrador.
-- Esta migração prepara o banco; a interface do app será conectada em uma etapa posterior.
-- O administrador inicial é identificado pelo e-mail informado pelo proprietário.

alter table public.profiles
  add column if not exists username text;

create unique index if not exists profiles_username_lower_unique
  on public.profiles (lower(username))
  where username is not null and length(trim(username)) > 0;

create or replace view public.public_profiles as
select
  id,
  name,
  username,
  bio,
  photo_path
from public.profiles;

grant select on public.public_profiles to anon, authenticated;

create table if not exists public.public_song_likes (
  song_id uuid not null references public.public_songs(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (song_id, user_id)
);

create index if not exists public_song_likes_user_idx
  on public.public_song_likes (user_id, created_at desc);

alter table public.public_song_likes enable row level security;

grant select on public.public_song_likes to anon, authenticated;
grant insert, delete on public.public_song_likes to authenticated;

drop policy if exists "public song likes are readable" on public.public_song_likes;
create policy "public song likes are readable"
  on public.public_song_likes for select
  to anon, authenticated
  using (true);

drop policy if exists "users like songs as themselves" on public.public_song_likes;
create policy "users like songs as themselves"
  on public.public_song_likes for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "users remove their own likes" on public.public_song_likes;
create policy "users remove their own likes"
  on public.public_song_likes for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.profile_follows (
  follower_id uuid not null references auth.users(id) on delete cascade,
  following_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, following_id),
  constraint profile_follows_no_self_follow check (follower_id <> following_id)
);

create index if not exists profile_follows_following_idx
  on public.profile_follows (following_id, created_at desc);

alter table public.profile_follows enable row level security;

grant select on public.profile_follows to anon, authenticated;
grant insert, delete on public.profile_follows to authenticated;

drop policy if exists "follow relationships are public" on public.profile_follows;
create policy "follow relationships are public"
  on public.profile_follows for select
  to anon, authenticated
  using (true);

drop policy if exists "users follow as themselves" on public.profile_follows;
create policy "users follow as themselves"
  on public.profile_follows for insert
  to authenticated
  with check (
    (select auth.uid()) = follower_id
    and follower_id <> following_id
  );

drop policy if exists "users unfollow as themselves" on public.profile_follows;
create policy "users unfollow as themselves"
  on public.profile_follows for delete
  to authenticated
  using ((select auth.uid()) = follower_id);

create table if not exists public.audiqzi_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  created_at timestamptz not null default now()
);

alter table public.audiqzi_admins enable row level security;

drop policy if exists "admins can view their own assignment" on public.audiqzi_admins;
create policy "admins can view their own assignment"
  on public.audiqzi_admins for select
  to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.is_audiqzi_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.audiqzi_admins a
    where a.user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_audiqzi_admin() from public;
grant execute on function public.is_audiqzi_admin() to authenticated;

-- Concede ADM à conta existente com este e-mail. Se a conta ainda não existir,
-- a migração não cria uma conta nem concede privilégios a outro usuário.
insert into public.audiqzi_admins (user_id, email)
select id, lower(email)
from auth.users
where lower(email) = lower('caualost91@gmail.com')
on conflict (user_id) do update
set email = excluded.email;
