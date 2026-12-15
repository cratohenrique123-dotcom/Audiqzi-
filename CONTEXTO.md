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
compartilhamento, moderação, busca online, letras, downloads autorizados,
editar/reordenar playlists, app Android (segundo plano confiável,
ler as músicas do celular; sugestão: React Native/Expo).

Backup: Perfil > Salvar/Restaurar (arquivo .txt, uma música por linha). Offline no endereço próprio: sw.js, manifest.webmanifest, icon.png.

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


## Atualização em 15/12/2026 — branch de teste `audiqzi/profile-logo-sharing`
Perfil local agora é separado por ID de usuário (`aq_pf_<uid>`), em vez de usar um único perfil compartilhado no navegador. A sincronização ativa o perfil correspondente à conta antes de buscar/enviar dados. A logo de abertura e do cabeçalho foi redesenhada em CSS com disco de vinil giratório, sulcos, brilho Oceano e equalizador animado. Essas alterações estão apenas na branch de teste, não na `main`.

## Ainda pendente / decisão de compartilhamento
A sincronização de músicas atual continua privada por conta (`songs.user_id = uid`) e o bucket `audio` é privado. Para uma biblioteca visível a todos os usuários será necessário implementar catálogo compartilhado e leitura segura dos arquivos de áudio, revisar RLS/policies do Supabase e atualizar os termos/aviso de importação. Não publicar automaticamente a biblioteca privada sem aviso claro ao usuário. O comportamento final solicitado é que músicas estejam visíveis a outros usuários; validar o modelo de publicação antes de ativar no banco.
Perfil ainda precisa de revisão visual da seção “Mais opções” e teste real de troca de contas no mesmo aparelho e de sincronização/reprodução em outro aparelho.


## Compartilhamento global de músicas — implementação em branch de teste
- Regra de produto: importar/adicionar música = somente local; não enviar automaticamente o áudio à nuvem. Publicar para todos = ação explícita do usuário; envia o áudio para o bucket público `public-audio` (limite de 15 MB) e registra metadados em `public_songs`.
- `index.html`: menu da faixa ganhou “Publicar para todos”; nova aba Comunidade lista faixas públicas e permite tocar, baixando/cacheando a faixa no aparelho para reprodução local. A sincronização privada deixou de enviar automaticamente arquivos de áudio e capas de faixas locais; mantém os metadados da biblioteca privada.
- Migração SQL criada em `supabase/migrations/202612150001_public_music_catalog.sql`: tabela `public_songs`, RLS para leitura pública e escrita/remoção pelo dono, bucket público `public-audio` e políticas de Storage por pasta de usuário.
- IMPORTANTE: a migração SQL ainda precisa ser executada no projeto Supabase conectado ao Audiqzi. Até isso ocorrer, a aba Comunidade/publicação não funcionará. Não aplicar em produção sem revisar políticas e testar.
- Limite atual: 15 MB por áudio publicado. Publicação de áudio protegido por direitos autorais sem autorização é proibida; o usuário deve publicar somente material próprio ou autorizado.
- Estado: branch `audiqzi/profile-logo-sharing`; não mesclada na `main`. Testar upload, listagem pública, reprodução em outro aparelho/conta, exclusão/remoção e sincronização privada antes de publicar.


## Ajuste de navegação — 15/12/2026
A aba Comunidade foi removida conforme decisão do produto. O catálogo de músicas publicadas fica dentro da aba Buscar, na seção “Músicas publicadas”. A publicação voluntária continua no menu de cada faixa; não confundir o catálogo musical com a futura área Comunidade, que será um recurso separado.
