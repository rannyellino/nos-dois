# Design

## Context

Hoje `users.couple` aponta para o casal ativo e todas as API rules dos dados do casal usam
`couple = @request.auth.couple`. `couples.members` guarda as duas pessoas. `photos.user` e `responses.user` são
obrigatórios com `cascadeDelete`, então excluir uma conta apagaria na hora as fotos dela, o que contradiz o prazo de 7
dias do parceiro (ver specs). As rotas de casal ficam em `pb_hooks/couples.pb.js` e as funções comuns em
`pb_hooks/lib/nd.js`.

## Goals / Non-Goals

**Goals:**
- Desligar e excluir conta sem serviço novo na VPS (nada além do PocketBase).
- Limpeza definitiva automática e idempotente.

**Non-Goals:**
- Exportar respostas em texto, religar casal, aviso por push.

## Decisions

**1. Estado do casal por `purge_after`.** Campo de data novo em `couples`: vazio = ativo; preenchido = desligado, com a
data da exclusão definitiva. Alternativa: um campo `status` (select) mais a data. Descartada porque duplicaria a mesma
informação em dois campos que podem divergir.

**2. Desligar limpa `users.couple` e mantém `couples.members`.** As contas ficam livres na hora (as rules de
escrita continuam exigindo `@request.auth.couple`, então o casal desligado não recebe nada novo), e `members` continua
dizendo quem pode baixar no prazo. A leitura de fotos passa a ser `couple.members.id ?= @request.auth.id`. Isso vale
igual para casal ativo e desligado. O app sempre filtra a lista por um casal específico (o atual ou o desligado que está
baixando), para as fotos de casais diferentes não se misturarem. Respostas e sugestões do dia continuam com a rule
`couple = @request.auth.couple`, então somem da vista ao desligar: só as fotos são baixáveis.

**3. Rota `POST /api/nd/couple/leave`** em transação: preenche `purge_after = agora + 7 dias` e limpa `couple` das contas
ligadas. Na rota `join`, um casal com `purge_after` preenchido responde como código inexistente (404).

**4. Exclusão de conta pelo endpoint padrão** (`DELETE /api/collections/users/records/:id`, rule `id = @request.auth.id`)
com hook `onRecordDelete` em `users`, que roda dentro da transação da exclusão: se a conta tem casal ativo, aplica a
mesma lógica de desligar (função comum em `lib/nd.js`). Para a foto sobreviver à exclusão do autor, `photos.user` e
`responses.user` passam a ser opcionais e sem `cascadeDelete`: o PocketBase esvazia a relação ao apagar a conta, e a foto
continua do casal até a limpeza. Alternativa: rota própria de exclusão. Descartada porque o endpoint padrão já cobre
autenticação e rule, e o hook garante o efeito no casal por qualquer caminho de exclusão (inclusive pelo admin).

**5. Limpeza por `cronAdd`** diária (03:30 UTC) no próprio PocketBase: busca casais com `purge_after <= agora` e apaga
cada um. O `cascadeDelete` que já existe em `couple_activities`, `responses` e `photos` apaga o resto, e o PocketBase
remove os arquivos das fotos junto com os registros. Uma rota `POST /api/nd/admin/purge`, só para superusuário, roda a
mesma limpeza na hora (para teste e operação). Alternativa: cron do sistema na VPS. Descartada para não depender de
configuração fora do repositório.

**6. App salva as fotos com o pacote `gal`** (salvar na galeria, Android e iOS). Baixa cada foto em tamanho original
com o token de arquivo e salva uma a uma, mostrando o progresso. Alternativa: ZIP gerado no servidor. Descartada porque
geraria carga e disco temporário na VPS básica.

## Risks / Trade-offs

- [Uma foto enviada por uma conta excluída fica sem autor por até 7 dias] → Aceitável: ela continua visível só para o
  casal e é apagada na limpeza; o app mostra "conta excluída" no lugar do nome.
- [A limpeza depende do PocketBase estar no ar no horário do cron] → A busca é por `purge_after <= agora`, então a
  próxima execução apaga o que ficou para trás; o limite de 24 h da spec vale com o servidor no ar.
- [Baixar muitas fotos pelo celular pode demorar] → No máximo ~3 fotos por pessoa por dia, comprimidas; o app baixa em
  sequência com progresso e pode retomar (pula o que já salvou na sessão).

## Migration Plan

Migration nova (sem editar a inicial): adiciona `couples.purge_after`, torna `photos.user`/`responses.user` opcionais
sem cascade e troca as rules de leitura de `photos`. Os casais existentes ficam com `purge_after` vazio, ou seja,
ativos. O down desfaz os campos e as rules; ele só funciona se não houver foto ou resposta sem autor.
