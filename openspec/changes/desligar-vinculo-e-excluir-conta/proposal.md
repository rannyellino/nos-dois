# Proposal

## Why

Hoje o casal se liga por código, mas nenhum dos dois consegue desligar o vínculo nem excluir a conta. A regra de negócio
diz que o vínculo dura até um dos dois desligar ou excluir a conta. A exclusão de conta dentro do app também é exigida
pela Apple, pelo Google e pela LGPD antes de publicar nas lojas.

## What Changes

- Qualquer um dos dois pode **desligar o vínculo** sozinho, sem aprovação do outro. O vínculo cai na hora: as duas
  contas ficam livres para formar um novo casal e o casal antigo não recebe mais nada (fotos, respostas, sugestões).
- Depois de desligar, as **fotos do casal ficam disponíveis só para baixar, por 7 dias, para os dois**. O app mostra o
  prazo e permite salvar as fotos no aparelho.
- Passados os 7 dias, **tudo do casal é apagado** de forma definitiva: fotos (arquivos inclusive), respostas, sugestões
  do dia e o próprio casal.
- **Excluir a conta** apaga a conta na hora e, se a pessoa estiver num casal, desliga o vínculo como acima: o parceiro
  recebe os mesmos 7 dias para baixar as fotos, inclusive as que a pessoa excluída enviou. Antes de confirmar, o app
  oferece baixar as fotos.
- O código de um casal desligado não serve mais para entrar.
- Mudança de schema (migration nova): casal ganha o prazo de exclusão; o autor de fotos e respostas deixa de ser
  obrigatório (para a foto continuar disponível no prazo depois que a conta do autor for excluída).

Fica de fora: notificação push avisando o parceiro (entra junto com o FCM), religar um casal desligado, exportar as
respostas em texto.

Exige versão nova do app nas lojas (telas novas); o backend sobe pela migration e pelos hooks.

## Capabilities

### New Capabilities
- `vinculo-do-casal`: formação do casal por código, desligamento por qualquer um dos dois, prazo de 7 dias para baixar
  as fotos e exclusão definitiva dos dados do casal.
- `exclusao-de-conta`: exclusão da própria conta dentro do app e o efeito sobre o casal.

### Modified Capabilities

## Impact

- `backend/pb_migrations/`: migration nova (campo de prazo em `couples`, `user` opcional em `photos`/`responses`,
  rules de leitura das fotos durante o prazo).
- `backend/pb_hooks/`: rota de desligar, recusa de entrada em casal desligado, hook de exclusão de conta, tarefa
  agendada diária de limpeza e rota de limpeza manual para o superusuário.
- `backend/tests/smoke_test.py`: novos casos.
- `app/`: tela de configurações (desligar vínculo, excluir conta, sair), tela de fotos para baixar do casal desligado,
  dependência nova para salvar foto na galeria e textos de permissão no iOS.
- `CLAUDE.md`/`AGENTS.md`: regra de negócio atualizada.
