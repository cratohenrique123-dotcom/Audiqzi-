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
Publicar em endereço próprio, Supabase (login, sincronização), comunidade por estilo,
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
