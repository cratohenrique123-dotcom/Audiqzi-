-- 20261220 audiqzi_profile_playlists (já aplicada no Supabase)
create or replace function public.profile_playlists(p_uid uuid)
returns table(id uuid, name text, song_ids uuid[])
language sql stable security definer set search_path = public as $$
  with items as (
    select pl.id, pl.name, pl.updated_at, k.ord,
      (select ps.id from public.public_songs ps
        left join public.songs s on s.user_id = pl.user_id and s.song_key = k.key
        where ps.owner_id = pl.user_id
          and (ps.song_key = k.key or (s.title is not null and lower(ps.title) = lower(s.title)))
        order by (ps.song_key = k.key) desc, ps.created_at desc limit 1) as sid
    from public.playlists pl
    cross join lateral unnest(pl.song_keys) with ordinality as k(key, ord)
    where pl.user_id = p_uid
  )
  select id, name, array_agg(sid order by ord) as song_ids
  from items where sid is not null
  group by id, name, updated_at
  order by updated_at desc
  limit 50
$$;
revoke all on function public.profile_playlists(uuid) from public;
grant execute on function public.profile_playlists(uuid) to anon, authenticated;
