# Proposal

## Why

O vídeo de referência (`ref/`) mostra a tela "Hoje" que o casal vai abrir todo dia: saudação, a atividade do dia
num cartão com foto e um cartão "O ritmo de vocês" com diamantes e dias seguidos. Hoje a tela "Hoje" é uma lista
simples, sem imagem, e concluir a atividade não deixa nenhum registro de constância. O ritmo dá um motivo leve para
voltar no dia seguinte, que é o uso esperado de 20–30 minutos por dia.

## What Changes

- **Tela "Hoje" no visual do vídeo**: data do dia, "Olá, <nome>.", cartão da atividade do dia com foto, título,
  descrição, duração e "+10 diamantes", e botão "Marcar como concluída". A conversa do dia continua na mesma tela,
  num cartão próprio abaixo.
- **Foto por atividade**: campo de imagem novo no catálogo `activities`, preenchido pelo painel. Atividade sem foto
  mostra um cabeçalho na cor da marca.
- **Concluir é definitivo**: depois de "Marcar como concluída", a atividade do dia não volta para pendente.
- **Diamantes e sequência do casal**: concluir a atividade do dia vale +10 diamantes, uma vez por dia por casal.
  Sequência = dias seguidos com a atividade concluída. Um dia sem concluir zera. A conversa do dia não conta.
- **Cartão "O ritmo de vocês"**: diamantes, dias seguidos e a semana atual (segunda a domingo) com os dias concluídos
  marcados.
- **Aviso ao concluir**: "Atividade concluída. +10 diamantes!".

**Fica de fora**: os cartões "Próximos compromissos" e "Seu diário" do vídeo, que entram com a agenda e o diário.
Também ficam de fora conquistas, níveis, gastar diamantes e qualquer coisa que diamantes comprem. A barra de cima e
as abas estão em `navegacao-casal-e-perfil`.

**Schema**: sim, migration nova (`activities.image`). Diamantes e sequência são calculados a partir das atividades
concluídas, sem campo novo.

**Lojas**: o app ainda não foi publicado; entra na primeira versão.

## Capabilities

### New Capabilities
- `sugestoes-do-dia`: o que a tela "Hoje" mostra da atividade e da conversa do dia, a foto da atividade e a regra de
  concluir.
- `ritmo-do-casal`: diamantes, dias seguidos e a semana do casal.

### Modified Capabilities
- Nenhuma (ainda não há specs em `openspec/specs/`).

## Impact

- `backend/pb_migrations/`: `activities.image` (arquivo público, só imagem, com miniatura).
- `backend/pb_hooks/`: `today.pb.js` devolve a URL da foto; rota nova `GET /api/nd/rhythm`; regra "concluída não
  volta" em `couple_activities`; casos novos em `backend/tests/smoke_test.py`.
- `app/lib/features/today/`: tela e serviço refeitos; `app/lib/features/rhythm/` novo.
- Depende do tema de `pagina-inicial-cadastro-e-perfil` (cores, fontes e prévia no navegador).
