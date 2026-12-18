-- Aplicada como audiqzi_bonus_counts (18/12/2026)
alter table public.public_profiles add column if not exists bonus_followers integer not null default 0;
alter table public.public_songs add column if not exists bonus_likes integer not null default 0;
-- lock_verified agora também trava bonus_followers (só admin muda; perfil novo de admin nasce com 7000)
-- lock_bonus_likes: música nova publicada por admin recebe 7000–20000 curtidas extras; outros usuários sempre 0
