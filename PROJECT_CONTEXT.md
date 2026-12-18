# Audiqzi — contexto do projeto

## Visão geral
App musical (Android primeiro): player e biblioteca offline; depois contas e comunidade.
O dono não é programador: implementar, testar e explicar em poucas palavras.

## Tecnologia
- `index.html` único (HTML, CSS, JS), sem build.
- Músicas e playlists em IndexedDB `acervo` (stores `songs` e `lists`; não renomear, para não perder dados).
- Perfil e cor em `localStorage`.

## Feito
- Importar arquivos/pasta.
- Leitura de ID3 e capas de MP3.
- Player, mini player, fila, aleatório, repetição e timer.
- Media Session.
- Favoritos, histórico, gêneros, busca e seleção múltipla.
- Playlists com capa.
- Perfil (banner, foto, bio, TikTok, Instagram).
- 4 cores e fundo claro.
- Abas: Início, Buscar, Biblioteca, Perfil.

## Pendente
- Publicar em endereço próprio.
- Comunidade por estilo.
- Moderação/denúncia das músicas publicadas.
- Busca online, letras e downloads autorizados.
- Editar/reordenar playlists.
- App Android (segundo plano confiável e leitura das músicas do celular; sugestão: React Native/Expo).

## Backup
Perfil > Salvar/Restaurar (arquivo `.txt`, uma música por linha).

## Offline no endereço próprio
Arquivos necessários: `sw.js`, `manifest.webmanifest`, `audiqzi-icon-192.png`, `audiqzi-icon-512.png`, `audiqzi-icon-180.png`, `audiqzi-icon-maskable-512.png`.

## Regras
- Manter o visual aprovado (preto, Oceano como padrão).
- Não apagar funções.
- Todo botão funciona.
- Nunca extrair áudio de serviços protegidos.
- Nunca colocar a chave `service_role` no app.
- Atualizar este arquivo.

## Estado final — 15/12/2026 (branch `audiqzi/final`, juntada na `main` em 16/12)
- Músicas privadas: importar/adicionar = só no aparelho (IndexedDB). O áudio e a capa NÃO vão para a nuvem. A sincronização envia só dados (título, artista, favorita, reproduções) e playlists. Os 94 áudios antigos que já estavam no bucket privado `audio` foram mantidos e ainda baixam em aparelhos novos.
- Publicar para todos: menu ⋮ da música > "Publicar para todos" (precisa de conta e internet, até 15 MB). Envia áudio e capa para o bucket público `public-audio` (pasta = id do usuário) e cria a linha em `public_songs`.
- Tabela `public_songs` (migração `audiqzi_public_catalog`, arquivo supabase/migrations/20261215_public_music_catalog.sql): id, owner_id, song_key (mesma chave da música local), título, artista, álbum, gênero, duração, mime, tamanho, audio_path, cover_path. Única por (owner_id, song_key). RLS: qualquer pessoa lê; só o dono publica, edita e apaga. Storage: só o dono envia/apaga na própria pasta; ouvir é pelo link público.
- Buscar: seção "Músicas publicadas" abaixo dos resultados locais. Carrega ao abrir a aba e filtra pelo que for digitado (título/artista/álbum). Toca por streaming sem gravar na biblioteca. Menu ⋮: Tocar em seguida, "Salvar na biblioteca" (baixa para ouvir offline, chave `pub:<id>`), "Despublicar" se for sua. Favoritar uma música publicada salva na biblioteca.
- Despublicar: no menu da música local ou da lista publicada. Apaga a linha e os arquivos públicos; a cópia local continua. Quem já tinha salvo continua com a cópia.
- Não existe aba Comunidade (será outra funcionalidade no futuro).
- Perfis por conta: perfil local em `aq_pf_<id da conta>` ou `aq_pf_guest` (sem conta). Conta ativa em `aq_pf_owner`; horário de edição por conta em `aq_pfu_<id>`. Ao entrar numa conta pela primeira vez no aparelho, o perfil da nuvem vence. Sair da conta volta para o perfil sem conta. O perfil antigo (`pf`) é migrado uma vez (`aq_pfm`). A biblioteca de músicas do aparelho continua compartilhada entre contas no mesmo celular.
- Logo (17/12): SEM círculo. 5 barrinhas neon (branco para a cor de destaque) acima do nome Audiqzi, com brilho prateado passando. Ícones do app = essa logo, arquivos `audiqzi-icon-*.png` (os `icon-*.png` antigos foram apagados). Abertura: só logo + nome, 3 s na 1ª vez e 2,6 s depois. Detalhes e cuidados ao juntar um index.html novo: ver CONTEXTO.md.
- Perfil (16/12, pedido do dono): sem "Mais opções" — tiradas as seções Conta, Instalar e Backup para não poluir. "Sair da conta" / "Entrar ou criar conta" fica dentro de Editar perfil. A sincronização é automática. Instalar: pelo menu do navegador.
- Backup/restauração (o código continua no app, mas sem botão na tela desde 16/12): o backup leva as músicas do aparelho, playlists e perfil. Restaurar não copia ids da nuvem (evita apagar o que foi restaurado) e o perfil só preenche campos vazios.
- Login: mensagem clara para "muitas tentativas" (limite de e-mails do Supabase) e e-mail não confirmado.
- Testado (navegador simulando 4 celulares, 2 contas de teste apagadas depois): publicar, ver e tocar em outro celular sem conta, salvar offline, busca, despublicar, troca de contas no mesmo celular, novo celular, backup/restauração, offline.

## Hospedagem
- Site oficial: Vercel (https://audiqzi.vercel.app), publica sozinho a cada commit na `main` deste repositório. GitHub Pages também publica a `main`.
- Supabase > Authentication > URL Configuration > Site URL deve ser https://audiqzi.vercel.app.
- NÃO adicionar de volta Conta/Instalar/Backup no Perfil; não refazer a logo em vinil nem voltar com o círculo. Todas as mudanças vão para a `main` passando por uma branch.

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
