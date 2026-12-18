-- Audiqzi: selo de verificado e administração (adaptado ao banco existente; não recria tabelas).
alter table public.public_profiles add column if not exists verified boolean not null default false;

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;
revoke all on public.admins from anon, authenticated;

-- só responde sobre a própria conta (não revela quem é admin)
create or replace function public.is_admin(uid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select uid is not null and uid = auth.uid() and exists(select 1 from public.admins a where a.user_id = uid);
$$;
revoke all on function public.is_admin(uuid) from public;
grant execute on function public.is_admin(uuid) to anon, authenticated;

-- só admin muda o selo (no cadastro e na edição)
create or replace function public.lock_verified()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    if tg_op = 'INSERT' then new.verified := false;
    elsif new.verified is distinct from old.verified then new.verified := old.verified;
    end if;
  end if;
  return new;
end; $$;
revoke all on function public.lock_verified() from public, anon, authenticated;
drop trigger if exists lock_verified_trg on public.public_profiles;
create trigger lock_verified_trg before insert or update on public.public_profiles
  for each row execute function public.lock_verified();

drop policy if exists "admin updates public profiles" on public.public_profiles;
create policy "admin updates public profiles" on public.public_profiles
  for update to authenticated using (public.is_admin((select auth.uid()))) with check (public.is_admin((select auth.uid())));

drop policy if exists "admin removes public songs" on public.public_songs;
create policy "admin removes public songs" on public.public_songs
  for delete to authenticated using (public.is_admin((select auth.uid())));

drop policy if exists "public-audio admin delete" on storage.objects;
create policy "public-audio admin delete" on storage.objects
  for delete to authenticated using (bucket_id = 'public-audio' and public.is_admin((select auth.uid())));
