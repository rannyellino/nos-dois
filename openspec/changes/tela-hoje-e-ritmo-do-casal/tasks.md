# Tasks

## 1. Backend

- [x] 1.1 Migration `activities.image` (público, imagem, ≤ 300 KB, thumb `800x0`); `migrate up`, `down 1` e `up` sem erro; smoke test atual passando
- [x] 1.2 `serializeCoupleActivity` devolve `activity.image` (caminho ou ""); casos no smoke test: sugestão com foto traz o caminho, sem foto traz ""
- [x] 1.3 Hook em `couple_activities`: concluída não volta para `pending`/`skipped`; casos no smoke test (`done` → `pending` recusado, `skipped` → `done` aceito)
- [x] 1.4 `rhythmFrom(dates, today)` em `lib/nd.js` + rota `GET /api/nd/rhythm`; datas passadas testadas na função pura (`backend/tests/nd_test.js`, Node: sequência 3 com hoje, 2 com hoje em aberto, 0 com um dia perdido, semana); de ponta a ponta no smoke test: casal novo = 0/0, 1º dia = 10, conversa não conta, os dois concluindo não dobra, casais separados, conta sem casal recusada

## 2. App

- [x] 2.1 Data por extenso em português (`core/dates.dart`) e saudação com primeiro nome; testes: "terça-feira, 1 de dezembro" e "Olá, Ana."
- [x] 2.2 `TodayService` com foto e `RhythmService`; testes de parse (com foto, sem foto, sem duração; ritmo com semana)
- [x] 2.3 `ActivityCard` (foto ou cabeçalho de cor, sem duração quando faltar, botão concluir → concluída desativado) com skills ui-ux-pro-max e flutter-expert; testes de widget dos três cenários do cartão
- [x] 2.4 `RhythmCard` (diamantes, dias seguidos, semana com leitura acessível, convite de casal novo); testes de widget: casal novo 0/0 com convite, semana com terça marcada
- [x] 2.5 `TodayScreen` montada (cabeçalho, atividade, ritmo, conversa; carregando, erro, dia sem atividade) e aviso "+10 diamantes" ao concluir; testes de widget: ordem dos cartões, dia sem atividade mantém o ritmo, concluir recarrega e mostra o aviso
- [x] 2.6 Textos revisados com a skill humanizer

## 3. Fechamento

- [ ] 3.1 README: como cadastrar foto de atividade (formato e tamanho)
- [ ] 3.2 `flutter analyze`, `flutter test` e `python tests/smoke_test.py` sem erro
- [ ] 3.3 Prévia no navegador (`?tema=claro` e `?tema=escuro`) da tela "Hoje" com e sem foto, antes e depois de concluir, comparando com `ref/`

## Workflow follow-up

- Ao terminar: `/opsx:archive` com as suítes passando.
