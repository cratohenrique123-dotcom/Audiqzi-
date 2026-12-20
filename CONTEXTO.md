# Audiqzi — contexto do projeto

## Visão geral
App musical (Android primeiro): player e biblioteca offline; depois contas e comunidade.
O dono não é programador: implementar, testar e explicar em poucas palavras.

## Tecnologia
index.html único (HTML, CSS, JS), sem build. Músicas e playlists em IndexedDB "acervo"
(stores songs e lists; não renomear, para não perder dados). Perfil e cor em localStorage.

## Feito
Importar arquivos/pasta, leitura de ID3 e capas de MP3, player, mini player, fila, aleatório,
repetição, timer, Media Session, favoritos, histórico, gêneros, busca, seleção múltipla,
playlists com capa, perfil (banner, foto, bio, TikTok, Instagram), 4 cores e fundo claro.
Abas: Início, Buscar, Biblioteca, Perfil.
Perfil organizado: @ do TikTok/Instagram (toque copia), estatísticas. Capas e dados de MP3 (ID3 v2.2 a v2.4), M4A e FLAC; capa da pasta (cover/folder.jpg); reimportar a pasta corrige capas faltando. Menu da música: Baixar música (salva o arquivo no celular).

## Pendente
Publicar em endereço próprio, comunidade por estilo,
moderação/denúncia de músicas publicadas, busca online, letras, downloads autorizados,
editar/reordenar playlists, app Android (segundo plano confiável,
ler as músicas do celular; sugestão: React Native/Expo).

Backup: Perfil > Salvar/Restaurar (arquivo .txt, uma música por linha). Offline no endereço próprio: sw.js, manifest.webmanifest, audiqzi-icon-*.png.

## Regras
Manter o visual aprovado (preto, Oceano como padrão). Não apagar funções. Todo botão funciona.
Nunca extrair áudio de serviços protegidos. Nunca colocar a chave service_role no app.
Atualizar este arquivo.

PWA: manifest.webmanifest, sw.js (cache, network-first) e ícones na raiz do repositório; botão Instalar no Perfil. Botões Editar perfil/Cores agora pequenos ao lado do nome. Media Session completa (tela bloqueada, seek).
Planejado: tela de entrada (logo + nome), login após 3s, aceitar políticas, músicas enviadas por usuários no banco (Supabase) aparecendo para outros.

Entrada: tela de abertura animada (3s na 1ª vez, 1,4s depois) e login por e-mail (Supabase) com aceite de termos e 'Continuar sem conta'. Config em window.SB={url,key} no topo do script 2 (vazio = sem login). Cliente fica em window.sb. Flags localStorage: aq_seen, aq_in ('1' logado, 'guest'). Falta ligar a sincronização (perfil, playlists, favoritas, músicas) às tabelas do Supabase.

Supabase (projeto mniotlzanpmqrhgjdmvq, São Paulo): window.SB preenchido com a chave anon pública (nunca service_role).
Tabelas: profiles (id = usuário), songs (song_key = nome do arquivo + tamanho, dados da música, audio_path, cover_path), playlists (local_id, song_keys em ordem). RLS: cada usuário só vê o que é dele.
Storage privado: bucket audio (músicas) e images (fotos, banner, capas), pasta = id do usuário, limite 15 MB por arquivo.
Sincronização (3º script do index.html, window.aqSync): offline-first, o IndexedDB continua sendo a fonte principal. Roda ao entrar, ao abrir o app, ao voltar a internet e 4s após cada mudança. Envia o que mudou aqui, baixa o que é novo na nuvem (músicas ficam salvas no aparelho para tocar offline), apaga em todos os aparelhos o que foi removido. Status e botão Sincronizar agora em Perfil > Conta. Músicas acima de 15 MB ou sem espaço na nuvem ficam só no aparelho.
Campos internos nas músicas/playlists: cid (id na nuvem), cuid (dono), u (mudou aqui), su (última versão enviada), cs (versão da nuvem já vista). Fila de exclusões em localStorage aq_del.

## Estado final — 15/12/2026 (branch `audiqzi/final`, juntada na `main` em 16/12)
- Músicas privadas: importar/adicionar = só no aparelho (IndexedDB). O áudio e a capa NÃO vão para a nuvem. A sincronização envia só dados (título, artista, favorita, reproduções) e playlists. Os 94 áudios antigos que já estavam no bucket privado `audio` foram mantidos e ainda baixam em aparelhos novos.
- Publicar para todos: menu ⋮ da música > "Publicar para todos" (precisa de conta e internet, até 15 MB). Envia áudio e capa para o bucket público `public-audio` (pasta = id do usuário) e cria a linha em `public_songs`.
- Tabela `public_songs` (migração `audiqzi_public_catalog`, arquivo supabase/migrations/20261215_public_music_catalog.sql): id, owner_id, song_key (mesma chave da música local), título, artista, álbum, gênero, duração, mime, tamanho, audio_path, cover_path. Única por (owner_id, song_key). RLS: qualquer pessoa lê; só o dono publica, edita e apaga. Storage: só o dono envia/apaga na própria pasta; ouvir é pelo link público.
- Buscar: seção "Músicas publicadas" abaixo dos resultados locais. Carrega ao abrir a aba e filtra pelo que for digitado (título/artista/álbum). Toca por streaming sem gravar na biblioteca. Menu ⋮: Tocar em seguida, "Salvar na biblioteca" (baixa para ouvir offline, chave `pub:<id>`), "Despublicar" se for sua. Favoritar uma música publicada salva na biblioteca.
- Despublicar: no menu da música local ou da lista publicada. Apaga a linha e os arquivos públicos; a cópia local continua. Quem já tinha salvo continua com a cópia.
- Não existe aba Comunidade (será outra funcionalidade no futuro).
- Perfis por conta: perfil local em `aq_pf_<id da conta>` ou `aq_pf_guest` (sem conta). Conta ativa em `aq_pf_owner`; horário de edição por conta em `aq_pfu_<id>`. Ao entrar numa conta pela primeira vez no aparelho, o perfil da nuvem vence. Sair da conta volta para o perfil sem conta. O perfil antigo (`pf`) é migrado uma vez (`aq_pfm`). A biblioteca de músicas do aparelho continua compartilhada entre contas no mesmo celular.
- Logo (17/12, pedido do dono): SEM círculo. Logo = 5 barrinhas de equalizador em neon (branco passando para a cor de destaque, com brilho) acima do nome Audiqzi; um brilho prateado passa por cima da logo e do nome a cada ~3,6s, com um leve halo de luz atrás e um fio fino embaixo. Ícones PNG refeitos assim (fundo quase preto, barras neon). Abertura: só logo + nome, sem frase.
- Topo do app e nome (16/12, pedido do dono): no topo dentro do app ficam as 3 barrinhas na cor de destaque ao lado do nome Audiqzi (as barrinhas têm o mesmo degradê do nome). Na abertura, o nome Audiqzi usa o mesmo estilo do topo: branco passando para a cor de destaque (degradê no texto). Não trocar.
- Perfil (16/12, pedido do dono): sem "Mais opções" — tiradas as seções Conta, Instalar e Backup para não poluir. "Sair da conta" / "Entrar ou criar conta" fica dentro de Editar perfil. A sincronização é automática. Instalar: pelo menu do navegador.
- Backup/restauração (o código continua no app, mas sem botão na tela desde 16/12): o backup leva as músicas do aparelho, playlists e perfil. Restaurar não copia ids da nuvem (evita apagar o que foi restaurado) e o perfil só preenche campos vazios.
- Login: mensagem clara para "muitas tentativas" (limite de e-mails do Supabase) e e-mail não confirmado.
- Testado (navegador simulando 4 celulares, 2 contas de teste apagadas depois): publicar, ver e tocar em outro celular sem conta, salvar offline, busca, despublicar, troca de contas no mesmo celular, novo celular, backup/restauração, offline.

## Hospedagem
- Site oficial: Vercel (https://audiqzi.vercel.app), publica sozinho a cada commit na `main` deste repositório. GitHub Pages também publica a `main`.
- Supabase > Authentication > URL Configuration > Site URL deve ser https://audiqzi.vercel.app.
- NÃO adicionar de volta Conta/Instalar/Backup no Perfil; não refazer a logo em vinil nem voltar com o círculo. Todas as mudanças vão para a `main` passando por uma branch.
- (16/12) Botão voltar do Android: fecha menu > player > subpágina > volta ao Início; só sai do app estando no Início (handler popstate no fim do script). Player sem rolagem lateral (.sheet com overflow-x hidden, fundo .bg sem sobrar nas laterais).

## Ícone do app e abertura — 17/12/2026 (pedido do dono)
- Ícone do celular = a logo nova (5 barrinhas neon sem círculo). Os arquivos agora se chamam `audiqzi-icon-192.png`, `audiqzi-icon-512.png`, `audiqzi-icon-180.png` (iPhone) e `audiqzi-icon-maskable-512.png`. Os antigos `icon-*.png` foram APAGADOS de propósito: nome novo força o Android a trocar o ícone e a tela de carregamento do app instalado. NÃO voltar a usar `icon-*.png` nem a logo antiga/círculo.
- manifest.webmanifest, `<link rel="icon">`/`apple-touch-icon` no index.html e o cache do sw.js (versão `audiqzi-v3`) apontam para esses nomes novos.
- Abertura: 3 s na 1ª vez e 2,6 s nas próximas (antes 1,4 s), para dar tempo de ver a logo.

## ATENÇÃO para quem juntar um index.html novo (Claude/ChatGPT)
Arquivos feitos fora deste repositório podem vir com a logo/abertura antiga e nomes antigos de ícone. Antes de substituir o index.html da `main`, manter destas versões: o bloco `#intro` (logo neon + brilho prateado, sem círculo, sem frase), as barrinhas ao lado do nome no topo, os links para `audiqzi-icon-*.png`, o tempo da abertura (3000/2600), o botão voltar do Android, o player sem sobra lateral, o Perfil limpo e o 3º script de sincronização. Juntar só as mudanças novas por cima, numa branch, e testar antes da `main`.

## Social e admin — 18/12/2026 (código do Claude juntado e corrigido)
- Juntado o index.html do Claude (avatares, curtidas, seguir, perfil público, @ embaixo da música, selo, painel admin) POR CIMA da versão da main. Mantidos: abertura neon sem círculo (bloco #intro .lk/.mk), ícones `audiqzi-icon-*.png`, abertura 3000/2600 ms, botão voltar, Perfil limpo, sincronização.
- O SQL `20261217_social_admin.sql` do Claude NÃO foi rodado: ele não batia com o banco (as tabelas já existiam). Em vez dele foi aplicada a migração `audiqzi_admin_verified` (arquivo supabase/migrations/20261218_admin_verified.sql).
- Banco real (usar ESTES nomes):
  - `public_profiles`: id, username (único, regra ^[a-z0-9_.]{3,20}$), name, bio, photo, verified, updated_at. A foto pública fica em `photo` (NÃO existe avatar_url): `av:m`/`av:f` para os avatares prontos, ou link público do bucket `avatars` (pasta = id do usuário, arquivo avatar.jpg).
  - `follows`: follower_id, followee_id (NÃO é following_id).
  - `song_likes`: song_id, user_id. Curtir = mesmo coração.
  - `admins` (user_id): ninguém lê direto. `is_admin(uid)` só responde true para a própria conta logada. Gatilho `lock_verified`: só admin muda o selo. Admin pode editar qualquer public_profiles, apagar qualquer public_songs e arquivos do `public-audio`.
  - Admins: as duas contas do dono (caualost91 e cratohenrique123).
- `profiles.photo_path` pode ser `av:m`/`av:f` (avatar pronto, não sobe arquivo).
- @usuário: se a pessoa não escolher, é criado pelo nome (minúsculo, sem acento); se já existir, recebe um final com 4 letras do id.
- Botão "Publicar todas as minhas músicas" (painel admin) existe, mas o dono foi avisado do risco de direitos autorais das músicas comerciais. Ninguém publicou em massa pelo banco.

## Curtidas, seguidores e @ — 18/12/2026
- Números extras pedidos pelo dono: `public_profiles.bonus_followers` (7000 no @japaqzi) e `public_songs.bonus_likes` (7k–20k nas 55 músicas dele). O app mostra real + extra. Só admin muda; música nova publicada por admin já ganha 7k–20k automático (gatilho `lock_bonus_likes`).
- Coração único: favoritar música publicada = curtir; curtir em Buscar = favoritar e salvar na biblioteca; desfavoritar = descurtir.
- Embaixo do nome da música: `who(s)` mostra o @ de quem publicou (músicas públicas, salvas de Buscar com `s.ow`, e as suas que estão publicadas via MYPUB/`aq_myk_*`). Outras continuam com o artista.
- Perfil: linha "seguidores · seguindo · curtidas" embaixo do nome (só logado); toque abre lista de seguidores e "Ver meu perfil público" (`A.myfol`).
- Cache do service worker: audiqzi-v5.

- Selo: `whoH(s)` põe o selo ao lado do @ nas músicas (públicas, salvas com `owv`, e as suas publicadas se `aq_vf_<conta>`=1, lido de public_profiles.verified). Perfil mostra o selo ao lado do nome. Cache v6.

## Dados separados por conta (dez/2026)
- Cada conta tem seu próprio banco local (IndexedDB). A biblioteca antiga ("acervo") fica com a conta verificada/principal; outras contas usam "acervo_<id>" e "Continuar sem conta" usa "acervo_guest". Ao entrar numa conta o app recarrega para abrir só os dados dela.
- Conta nova: depois do login aparece "Bem-vindo ao Audiqzi" com as 2 fotos prontas (sem galeria), @ e nome. A galeria só aparece depois, no Perfil.
- Selo verificado: sempre azul fixo (#1d9bf0), não muda com as cores do tema. 11px nas músicas, 22px no Perfil.

## Atualização 19/12/2026
- Músicas publicadas por você são reconhecidas pela chave do arquivo e também pelo título (função `mineS`), então sempre mostram seu @ e o selo, mesmo se o arquivo for readicionado. A lista é salva no aparelho logo após publicar (`aq_myk_<conta>`).
- Limpeza feita no Supabase: removidas as cópias de músicas/playlists das contas @juh e @cazin (perfis, foto, banner e os 7k da @juh mantidos). @japaqzi e o catálogo público não foram alterados.
- Cache do service worker: `audiqzi-v9`.

## Atualização 19/12/2026 (2)
- Perfil público agora é uma página inteira (`#pp`, `A.pview`): banner, foto, nome + selo, @, seguidores/seguindo/curtidas, bio, botão Seguir, TikTok/Instagram e a lista de músicas com botão de tocar tudo. Abre direto ao tocar no @ dentro do player (`A.pwho`) ou pelo menu ⋮ → "Ver perfil".
- `public_profiles` ganhou `banner`, `tiktok`, `instagram` (migration `audiqzi_public_profile_extra`). O banner é enviado ao bucket público `avatars` em `<id>/banner.jpg` pelo `syncPublicProfile`.
- Painel admin virou página inteira (`#adm`): números no topo, abas Músicas / Usuários / Ações, busca, remover com confirmação, dar/tirar selo na hora, "Publicar todas" em Ações.
- Botão voltar do Android: cada aba/tela/janela aberta pelo toque vira um passo do histórico (`history.pushState` com o estado da tela). Voltar retorna exatamente à tela anterior; só sai do app no Início sem nada aberto. Os passos são criados no toque do usuário porque o Chrome pula passos criados sem toque (era isso que fazia o app fechar).
- Overlays (ordem de baixo pra cima): `#full`, `#pp`, `#adm`, `#dlg`.
- Cache do service worker: `audiqzi-v10`.

## Atualização 20/12/2026 — perfil público igual ao Perfil + sem zoom
- Perfil público (`#pp`, `ppRender()`) agora usa o mesmo layout do Perfil próprio: banner, foto ao lado do nome com selo, @, contadores (seguidores · seguindo · curtidas), botão Seguir, bio, redes, **Playlists antes de Músicas**.
- Playlists do perfil público vêm da função Supabase `profile_playlists(p_uid)` (security definer): só playlists que têm músicas publicadas pelo dono, e só essas músicas (casa por `song_key` ou título). Tocar numa playlist abre a lista dentro do perfil; o botão Voltar do celular volta para o perfil (estado `ps` no histórico).
- Zoom bloqueado: viewport `maximum-scale=1, user-scalable=no`, `touch-action:pan-x pan-y` e bloqueio de pinça/Ctrl+roda.
- Cache do service worker: `audiqzi-v11`.
