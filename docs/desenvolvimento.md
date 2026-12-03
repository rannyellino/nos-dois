# Como desenvolvemos

O projeto usa **SDD (desenvolvimento guiado por especificação) com OpenSpec**, no lugar do TDD.

## Quando abrir uma especificação

Funcionalidade nova ou mudança de regra de negócio passa pelo fluxo:

1. `/opsx:propose "ideia"`: gera proposta, design, especificações e tarefas em `openspec/changes/`.
2. A outra pessoa do projeto (ou o usuário que pediu) revisa os artefatos antes da implementação.
3. `/opsx:apply`: implementa as tarefas, com os testes de cada cenário.
4. `/opsx:archive`: incorpora as especificações em `openspec/specs/` com as suítes passando.

`/opsx:explore` serve para pensar a ideia antes de propor; `/opsx:update` revisa os artefatos de uma mudança em aberto;
`/opsx:sync` leva as especificações de uma mudança para `openspec/specs/` sem arquivar. Fora do Claude Code, os mesmos
fluxos estão em `.agents/skills/openspec-*`.

Correção de bug pequena, ajuste de texto e tarefa operacional não precisam de especificação, mas bug corrigido ganha
teste.

## Testes

Os testes continuam obrigatórios. O que mudou é a origem: cada cenário da especificação vira teste, sem exigir que o
teste seja escrito antes do código.

| Verificação | Comando | Quando rodar | O que cobre |
|---|---|---|---|
| Backend | `python tests/smoke_test.py` (de `backend/`, com `./pocketbase serve` rodando) | antes de todo commit do backend | API rules, rotas e hooks de ponta a ponta |
| Testes do app | `flutter test` (de `app/`) | antes de todo commit do app | regras em serviços e modelos (`lib/features/*/`) |
| Análise do app | `flutter analyze` (de `app/`) | antes de todo commit do app | `flutter_lints` sem aviso |
| Prévia da tela | `flutter run -d chrome` (moldura de celular) | primeiro, a cada tela nova ou alterada | visual mobile nos dois temas, para observar e apresentar |
| Tela | `flutter run` no emulador, nos dois temas | antes de dar a tela por pronta | layout no celular, contraste, teclado, toque ≥ 48 dp, recursos do aparelho |

Na dúvida, a regra fica no servidor (hook do PocketBase) e ganha caso no smoke test: o app pode ser modificado, o
servidor é a fonte da verdade. Testes nunca chamam serviço real (FCM, R2, e-mail) nem o PocketBase de produção.
