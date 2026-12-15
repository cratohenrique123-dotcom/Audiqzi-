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


## Atualização de implementação — 15/12/2026
- Branch de teste: `audiqzi/profile-logo-sharing` (não mesclada na `main`).
- `index.html`: perfil local separado por ID de conta (`aq_pf_<uid>`); alternância de usuário carrega o perfil correspondente, evitando reutilizar nome/foto/bio entre contas no mesmo navegador.
- Logo atualizada: disco de vinil giratório com sulcos, centro Oceano luminoso e equalizador animado, tanto na abertura quanto no cabeçalho.
- Não foi alterada a política atual de músicas: ainda são privadas por usuário na tabela `songs` e no bucket `audio`.

## Pendências prioritárias
1. Implementar biblioteca/catálogo de músicas compartilhadas entre usuários, com regras RLS e leitura de áudio no Storage; validar o modelo de publicação e atualizar os termos para deixar explícito o compartilhamento.
2. Testar troca de duas contas no mesmo aparelho e confirmar que perfil, foto e bio ficam isolados.
3. Testar sincronização e reprodução de músicas em um segundo aparelho/conta.
4. Revisar a seção “Mais opções” do Perfil, backup/restauração e mensagens de estado.
5. Revisar exclusão de conta/dados, limites de upload, segurança das policies e experiência offline.


## Compartilhamento global de músicas — implementação em branch de teste
- Regra de produto: importar/adicionar música = somente local; não enviar automaticamente o áudio à nuvem. Publicar para todos = ação explícita do usuário; envia o áudio para o bucket público `public-audio` (limite de 15 MB) e registra metadados em `public_songs`.
- `index.html`: menu da faixa ganhou “Publicar para todos”; nova aba Comunidade lista faixas públicas e permite tocar, baixando/cacheando a faixa no aparelho para reprodução local. A sincronização privada deixou de enviar automaticamente arquivos de áudio e capas de faixas locais; mantém os metadados da biblioteca privada.
- Migração SQL criada em `supabase/migrations/202612150001_public_music_catalog.sql`: tabela `public_songs`, RLS para leitura pública e escrita/remoção pelo dono, bucket público `public-audio` e políticas de Storage por pasta de usuário.
- IMPORTANTE: a migração SQL ainda precisa ser executada no projeto Supabase conectado ao Audiqzi. Até isso ocorrer, a aba Comunidade/publicação não funcionará. Não aplicar em produção sem revisar políticas e testar.
- Limite atual: 15 MB por áudio publicado. Publicação de áudio protegido por direitos autorais sem autorização é proibida; o usuário deve publicar somente material próprio ou autorizado.
- Estado: branch `audiqzi/profile-logo-sharing`; não mesclada na `main`. Testar upload, listagem pública, reprodução em outro aparelho/conta, exclusão/remoção e sincronização privada antes de publicar.


## Ajuste de navegação — 15/12/2026
A aba Comunidade foi removida conforme decisão do produto. O catálogo de músicas publicadas fica dentro da aba Buscar, na seção “Músicas publicadas”. A publicação voluntária continua no menu de cada faixa; não confundir o catálogo musical com a futura área Comunidade, que será um recurso separado.
