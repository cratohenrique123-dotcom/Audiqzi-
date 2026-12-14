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
- Supabase (login e sincronização).
- Comunidade por estilo.
- Compartilhamento e moderação.
- Busca online, letras e downloads autorizados.
- Editar/reordenar playlists.
- Capas de M4A/FLAC.
- App Android (segundo plano confiável e leitura das músicas do celular; sugestão: React Native/Expo).

## Backup
Perfil > Salvar/Restaurar (arquivo `.txt`, uma música por linha).

## Offline no endereço próprio
Arquivos necessários: `sw.js`, `manifest.webmanifest`, `icon.png`.

## Regras
- Manter o visual aprovado (preto, Oceano como padrão).
- Não apagar funções.
- Todo botão funciona.
- Nunca extrair áudio de serviços protegidos.
- Nunca colocar a chave `service_role` no app.
- Atualizar este arquivo.
