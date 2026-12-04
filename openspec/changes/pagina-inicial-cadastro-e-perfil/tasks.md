# Tasks

## 0. Prévia no navegador

- [x] 0.1 Gerar as plataformas (`flutter create --org br.com.nosdois --project-name nos_dois --platforms android,ios,web .`), `AppConfig.pbUrl` com padrão `127.0.0.1` no navegador e `PhoneFrame` em `lib/core/` aplicado só quando `kIsWeb`; teste de widget: moldura de 390 de largura em tela larga e sem moldura em tela estreita; `flutter run -d chrome` abre o app na moldura

## 1. Conferência na doc do PocketBase 0.40.6

- [x] 1.1 Conferir na doc da versão fixada: configuração de `oauth2` (`enabled`, `mappedFields`) por migration, se a criação por OAuth2 passa por `onRecordCreateRequest`, e o que acontece quando o e-mail do Google já tem conta de senha; registrar o que foi encontrado no `design.md` (decisão 5) antes de seguir

## 2. Schema e regras de perfil (backend)

- [x] 2.1 Migration nova: `users.together_since`, `children`, `state` (27 UFs), `city`, `profession`, `declined`; `couples.together_since`; `users.oauth2.enabled` e `mappedFields` (sem credenciais); verificar com `./pocketbase migrate up`, `migrate down 1` e `up` de novo sem erro, e o smoke test atual passando
- [x] 2.2 `validateProfile` em `pb_hooks/lib/nd.js` + `pb_hooks/profile.pb.js` (create e update de `users`); casos no smoke test: mês futuro recusado, "2020-13" recusado, mês atual aceito, 1949-12 recusado, cidade sem estado recusada, estado "XX" recusado, profissão + `declined: profession` recusado, `declined` com campo vazio aceito
- [x] 2.3 Casos no smoke test de visibilidade e escrita: conta de fora recebe 404 ao ler o perfil, parceiro lê os campos novos, parceiro não altera a profissão do outro
- [x] 2.4 `couples.pb.js`: `create` copia `together_since` de quem cria; `join` copia de quem entra só se o casal estiver sem data; casos no smoke test para os quatro cenários de `vinculo-do-casal`

## 3. Identidade visual (app)

- [x] 3.1 Fontes Gelasio e Selawik (com licenças OFL; trocadas das antigas DM Sans e Instrument Serif para seguir o vídeo de `ref/`) em `app/assets/fonts/`, declaradas no `pubspec.yaml`; `flutter pub get` sem erro
- [x] 3.2 `core/theme.dart` com `ColorScheme` claro e escuro a partir dos tokens do protótipo, `TextTheme` com as duas fontes, botões, campos e cartões com raio e área de toque ≥ 48 dp; `test/core/theme_test.dart` medindo contraste ≥ 4,5:1 de cada par de texto/fundo nos dois temas, passando
- [x] 3.3 Widget `BrandMark` (`CustomPainter`, cores do tema, `Semantics` "Nós Dois"); teste de widget confere o rótulo de acessibilidade

## 4. Acesso à conta (app)

- [x] 4.1 `AuthService` em `features/auth/` (criar conta, entrar, Google com `url_launcher`, mensagens de erro) e função `nextStep(record)`; testes: ordem perfil → casal → início para os três cenários, e erro de login com e-mail inexistente e com senha errada dá a mesma mensagem
- [x] 4.2 `WelcomeScreen`, `SignUpScreen` e `SignInScreen` com o visual novo (skills ui-ux-pro-max e design-system); testes de widget: botão do Google aparece no Android e some no iOS, validação local não chama o servidor, cancelamento do Google volta sem mensagem de erro
- [x] 4.3 `_Gate` em `app.dart` usando `nextStep`; remover a `AuthScreen` antiga; `flutter analyze` sem aviso

## 5. Sobre você (app)

- [x] 5.1 `ProfileService` em `features/profile/` (carregar catálogo de interesses, `isComplete`, montar o corpo do `PATCH` com `declined`); testes: completo só com interesse + data, "prefiro não dizer" limpa o valor, pular não grava nada no campo
- [x] 5.2 `AboutYouScreen` com os 5 passos, seletor de mês/ano sem futuro, UFs em lista, "Pular" e "Prefiro não dizer" nos opcionais, nome editável no passo 1; testes de widget: não conclui sem os obrigatórios, conclui pulando os opcionais
- [x] 5.3 Textos das telas novas revisados com a skill humanizer (português do Brasil, sem jargão)

## 6. Fechamento

- [x] 6.1 `README.md`: dependência `url_launcher`, como configurar o Google no painel de cada ambiente, redirect de produção e teste no emulador com `adb reverse` + `PB_URL=http://127.0.0.1:8090`
- [x] 6.2 Suítes completas: `flutter analyze`, `flutter test` e `python tests/smoke_test.py` sem erro
- [ ] 6.3 Prévia no navegador (`flutter run -d chrome`), nos temas claro e escuro: página inicial, cadastro por e-mail e "Sobre você" na moldura de celular, prontos para apresentar
- [ ] 6.4 Conferência manual no emulador Android, nos temas claro e escuro: página inicial, cadastro por e-mail, login com Google de ponta a ponta, "Sobre você" até a tela do casal, teclado sem cobrir campo

## Workflow follow-up

- Antes da primeira publicação no iOS: mudança separada para "Entrar com Apple".
- Ao terminar: `/opsx:archive` com as suítes passando.
