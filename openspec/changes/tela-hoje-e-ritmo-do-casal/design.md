# Design

## Context

- `GET /api/nd/today` (`today.pb.js`) cria, uma vez por casal e dia, um `couple_activities` por slot (`activity`,
  `conversation`) e devolve `items` + `partner_joined`. `status` é `pending | done | skipped`, e a `updateRule` deixa
  o casal mudar só o `status`, para qualquer valor.
- `couple_activities.date` é texto `YYYY-MM-DD` no dia de Brasília (`nd.localDate`), com índice
  `(couple, date, slot)` único. É a base natural para contar dias.
- O app tem `TodayService`/`TodayScreen` (lista simples) dentro de `HomeScreen`. O tema e a prévia no navegador
  vêm de `pagina-inicial-cadastro-e-perfil`.
- Referência visual: `ref/` (cenas "Abertura" e "Atividade do dia").

## Goals / Non-Goals

**Goals:** tela "Hoje" fiel ao vídeo; diamantes e sequência corretos e sem duplicar; nada novo para manter
sincronizado.

**Non-Goals:** cartões de agenda e diário; gastar diamantes; notificação de sequência em risco; barra de cima e abas
(outra mudança).

## Decisions

**1. Diamantes e sequência calculados, não gravados.** Rota `GET /api/nd/rhythm` lê os `couple_activities` do casal
com `slot = 'activity' && status = 'done'` (só a coluna `date`, índice já existente) e calcula:
`diamonds = 10 × dias distintos`; `streak` = dias seguidos terminando hoje, ou ontem se hoje ainda está em aberto;
`week` = segunda a domingo da semana atual com `{date, day, done, today}`. Um contador gravado poderia divergir (dois
toques ao mesmo tempo, correção manual no painel); o cálculo é idempotente por natureza, porque o índice único já
garante uma atividade por dia. Custo: uma consulta por abertura da tela, com dezenas a centenas de linhas por casal
por ano, desprezível no SQLite. Funções puras `rhythmFrom(dates, today)` em `lib/nd.js`, testáveis pelo smoke test.
- Alternativa descartada: campo `diamonds`/`streak` em `couples` atualizado por hook, que exigiria transação e
  correção de dados se uma conclusão fosse desfeita.

**2. Concluída é definitiva.** Hook `onRecordUpdateRequest` em `couple_activities`: se o registro já está `done` e o
corpo muda `status`, `BadRequestError`. Mantém os diamantes estáveis sem precisar de histórico. Pular (`skipped`)
continua podendo virar `done`.

**3. Foto no catálogo.** Migration nova: `activities.image` (arquivo, 1, `image/jpeg|webp|png`, máx. 300 KB, thumb
`800x0`, **não** protegido: é foto de catálogo, igual para todos, sem dado do casal). `serializeCoupleActivity`
passa a devolver `activity.image` = caminho do arquivo ou `""`. O app monta a URL com `pb.files.getURL` e pede o
thumb `800x0`. Orientação para quem cadastra: WebP de 1200×800, até ~80 KB (vai no README).

**4. Tela "Hoje".** `TodayScreen` refeita como `CustomScrollView`/`ListView` (não `Column` inteira) com: cabeçalho
(data em `secondary`, `labelLarge` maiúsculo; "Olá, <primeiro nome>." em `headlineLarge`), `ActivityCard` (foto
`AspectRatio 16/10` com `Image.network` + `errorBuilder` para o cabeçalho de cor; rótulo "ATIVIDADE DE HOJE";
título `headlineSmall`; descrição; linha "⏱ 25 min · ◇ +10 diamantes" com ícones decorativos em `ExcludeSemantics`;
`FilledButton` "Marcar como concluída" → depois `FilledButton.tonal` desativado "Atividade concluída"),
`RhythmCard` e `ConversationCard`. Data por extenso com tabela própria de dias/meses em português, sem
`intl`/`initializeDateFormatting` (dependência a menos). Cores só do tema: cartão da atividade em
`primaryContainer`, ritmo em `surfaceContainerLow`, "dias seguidos" em `secondaryContainer`.

**5. Ritmo no app.** `features/rhythm/rhythm_service.dart` (`fetch()` → `Rhythm{diamonds, streak, week}`) e
`RhythmCard`. Depois de concluir, o app recarrega `today` e `rhythm` juntos e mostra o `SnackBar` "Atividade
concluída. +10 diamantes!". A semana é uma `Row` de 7 círculos de 36 dp (não são tocáveis); o dia concluído tem
`primary` com ✓ e o leitor de tela anuncia "segunda, 30: concluída".

**6. Ordem e estados.** Carregando: esqueleto com a mesma altura dos cartões (sem pular a tela). Erro: mensagem e
"Tentar de novo". Sem atividade no catálogo: texto de dia sem atividade, e o ritmo continua aparecendo.

## Risks / Trade-offs

- **Fuso**: diamantes dependem do dia de Brasília calculado no servidor; quem conclui à 00:30 em outro fuso conta para
  o dia de Brasília. Aceito, igual à regra de fotos.
- **Concluir sem querer** não tem volta. Mitigação: o botão fica desativado durante o envio e só existe uma ação por
  dia; se virar reclamação, uma mudança futura adiciona "Desfazer" por alguns segundos.
- **Fotos do catálogo** dependem de alguém subir imagens com direito de uso. Sem foto a tela continua bonita (cabeçalho
  de cor).
- **Conflito** com `desligar-vinculo-e-excluir-conta` em `lib/nd.js` (funções novas nas duas): mesclar com cuidado.

## Migration Plan

Migration `<timestamp>_activity_image.js` (campo novo, `down` remove). Hooks novos/alterados sobem junto. Sem dado a
migrar: o ritmo de casais existentes já sai certo do histórico de `couple_activities`.
