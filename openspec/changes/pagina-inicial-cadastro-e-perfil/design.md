# Design

## Context

- **App**: `app.dart` tem um `_Gate` que escolhe a tela pelo `authStore` (sem sessão → `AuthScreen`; sem casal →
  `CoupleScreen`; senão `HomeScreen`). `AuthScreen` é um formulário único de e-mail/senha que alterna entre entrar e
  criar conta. O tema (`core/theme.dart`) é `ColorScheme.fromSeed(0xFFB4436C)`, sem fonte própria. A sessão já fica
  em `flutter_secure_storage` (`core/pb.dart`), e isso não muda.
- **Backend**: PocketBase 0.40.6. `users` já tem `name`, `avatar`, `couple`, `interests` (relação com `interests`,
  máx. 30), `fcm_token`. `updateRule` bloqueia `couple`; `list/viewRule` libera a própria conta e o parceiro.
  `couples` só muda pelas rotas de `couples.pb.js`, em transação.
- **Protótipo** (`origin/prototipo-web-recados-desafios`, `app-casais/public/style.css`): só modo claro. Tokens:
  página `#faf6f1`, superfície `#fffcf9`, texto `#30202e`, texto secundário `#6c5967`, destaque `#693c62` (escuro
  `#50254a`, suave `#f0e5ed`), coral `#a64e49` (suave `#f5ded8`), linha `#e9dfdf`, raio 22 px, DM Sans no texto e
  Instrument Serif nos títulos. A marca é um quadrado coral-suave com dois laços entrelaçados.
- Mudança aberta `desligar-vinculo-e-excluir-conta` mexe em `couples` (`purge_after`) e em `couples.pb.js` (rota
  `leave`). Esta mudança toca o mesmo arquivo só nas rotas `create`/`join`.

## Goals / Non-Goals

**Goals:**
- Primeira tela com a cara do protótipo, nos dois temas, leve (sem imagem pesada nem fonte baixada).
- Login com Google sem servidor novo; e-mail/senha continua.
- Perfil validado no servidor, com "não respondeu" e "prefiro não dizer" distintos.

**Non-Goals:**
- Entrar com Apple, recuperação de senha, verificação de e-mail, edição de perfil depois do cadastro, ajuste do
  "juntos desde" do casal (ver proposal).
- Trazer recados, desafios, agenda, diário ou o servidor Node do protótipo.

## Decisions

**1. Tokens do protótipo viram `ColorScheme` explícito (sem `fromSeed`).** `fromSeed` gera tons próprios e não
reproduz a paleta. `AppTheme` passa a montar `ColorScheme(...)` à mão, com uma classe `AppTokens` (constantes de cor,
raio 22/12, espaçamentos) só usada dentro de `theme.dart`. Mapeamento no claro: `surface` = `#faf6f1`,
`surfaceContainerLow` = `#fffcf9`, `onSurface` = `#30202e`, `onSurfaceVariant` = `#6c5967`, `primary` = `#693c62`,
`onPrimary` = branco, `primaryContainer` = `#f0e5ed`, `onPrimaryContainer` = `#50254a`, `secondary` = `#a64e49`,
`secondaryContainer` = `#f5ded8`, `outlineVariant` = `#e9dfdf`. O escuro é desenhado à parte (fundo ameixa muito
escuro, por exemplo `#1d1420`; superfície `#2a1f2b`; texto `#f3e9ee`; destaque claro `#e0b6d6`; coral claro
`#f0aaa3`), com os valores finais escolhidos ao rodar o teste de contraste. Alternativa descartada: `fromSeed` com
a cor do protótipo, que muda os tons e perde o creme.

**2. Contraste testado por código.** `test/core/theme_test.dart` calcula a razão de contraste WCAG (luminância
relativa) de cada par usado (`onSurface`/`surface`, `onSurfaceVariant`/`surface`, `onPrimary`/`primary`,
`onPrimaryContainer`/`primaryContainer`, `onSecondaryContainer`/`secondaryContainer`, `error`/`surface`) nos dois
temas e falha abaixo de 4,5. Assim o escuro é ajustado até passar, e regressão futura quebra o teste.

**3. Fontes empacotadas em `app/assets/fonts/`: Gelasio (títulos) e Selawik (texto).** O protótipo declara DM Sans
e Instrument Serif mas nunca carrega as fontes, então o navegador usou Georgia e Segoe UI, e é esse o visual do vídeo
de referência (`ref/`) que o usuário escolheu. As duas são da Microsoft e não podem ir no app: Gelasio (OFL) tem as
medidas da Georgia, e Selawik (OFL, da própria Microsoft) é a substituta livre da Segoe UI; acentos do português
conferidos. Pesos: Gelasio 400; Selawik 400, 600 e 700. `TextTheme`: `display*`/`headline*` em Gelasio, o resto em
Selawik. Alternativa descartada: pacote `google_fonts`, que baixa da internet na primeira abertura. Custo: ~280 KB.

**4. Marca desenhada em Flutter.** Widget `BrandMark` com `CustomPainter` (quadrado arredondado `secondaryContainer`
e dois laços em `secondary`), envolto em `Semantics(label: 'Nós Dois')`. Evita dependência de SVG e acompanha o tema.
A foto `cozinha.png` não vem: a página inicial usa só marca, título e texto.

**5. Google pelo OAuth2 do próprio PocketBase.** A migration liga `users.oauth2.enabled` e mapeia
`name` → `name` e `avatarURL` → `avatar`. No app, `pb.collection('users').authWithOAuth2('google', (url) =>
launchUrl(url, mode: externalApplication))`: o SDK assina o realtime do PocketBase, abre o navegador e recebe o token
quando o Google redireciona para `/api/oauth2-redirect`. Não há segredo no app nem rota nova. Client ID e secret do
Google são configurados no painel de cada ambiente (dev e VPS), nunca na migration, porque migration vai para o git.
Alternativa descartada: `google_sign_in` nativo + hook que valida o `id_token`, que é mais trabalho, um segredo a mais
de configurar por plataforma e regra de servidor nova para manter.
- **Conferido na 0.40.6** (`pb_data/types.d.ts` e `apis/record_auth_with_oauth2.go` da tag): `oauth2` tem `enabled`,
  `providers` e `mappedFields` (`id`, `name`, `username`, `avatarURL`). A conta nova do Google é criada por um POST
  interno na rota normal de criação, então passa pela `createRule` e pelo `onRecordCreateRequest` (o hook de perfil
  roda e não atrapalha: só chegam nome e avatar). **Se o e-mail do Google já tem conta, o PocketBase vincula à mesma
  conta**; se essa conta não estava verificada (o caso de todo cadastro por e-mail aqui, sem verificação), ele troca a
  senha por uma aleatória e marca o e-mail como verificado, para impedir que alguém crie conta antes com o e-mail de
  outra pessoa. Consequência aceita: quem criou conta por e-mail e depois entra com Google passa a entrar só pelo
  Google. Vai para o README.

**6. Google só no Android por enquanto.** `defaultTargetPlatform == TargetPlatform.android` decide se o botão
aparece. A App Store exige "Entrar com Apple" junto; quando ele existir, a condição sai.

**7. Campos novos em `users`** (migration nova):
- `together_since`: texto `^\d{4}-(0[1-9]|1[0-2])$` (mês de precisão basta e evita pedir dia).
- `children`: select `yes | no`.
- `state`: select com as 27 UFs.
- `city`: texto, máx. 80.
- `profession`: texto, máx. 80.
- `declined`: select múltiplo `children | location | profession` = "prefiro não dizer". Campo vazio e fora de
  `declined` = "não respondeu". Uma lista só, em vez de valor mágico em cada campo, porque texto livre (cidade,
  profissão) não tem valor reservado seguro.
- Sem campo "perfil completo": completo = `interests` não vazio e `together_since` preenchido, calculado no app
  (`ProfileService.isComplete(record)`) e testado. Um booleano gravado poderia divergir dos dados.

**8. Validação no hook `profile.pb.js`** (`onRecordCreateRequest` e `onRecordUpdateRequest` em `users`, antes de
`e.next()`): `together_since` entre `1950-01` e o mês atual de `nd.localDate()`; `city` exige `state`; cada item de
`declined` exige o campo correspondente vazio (`location` cobre `state` e `city`). Erro → `BadRequestError` com
mensagem em português. Regex de formato e lista de UFs ficam no schema (o PocketBase já recusa). Funções puras
(`validateProfile(fields, today)`) vão para `lib/nd.js`. A conta criada pelo Google pode não passar por
`onRecordCreateRequest`; isso não abre brecha, porque o Google só preenche nome e avatar.

**9. Visibilidade**: a `list/viewRule` atual já limita a própria conta e o parceiro; os campos novos herdam isso.
`emailVisibility` continua falso. A `updateRule` atual já restringe ao dono; não muda.

**10. `together_since` no casal.** Campo igual em `couples`. Em `couples.pb.js`, `create` copia de quem cria;
`join` copia de quem entra só se o casal estiver vazio. Tudo dentro da transação que já existe.

**11. Navegação.** `_Gate` ganha um passo: sem sessão → `WelcomeScreen`; perfil incompleto → `AboutYouScreen`; sem
casal → `CoupleScreen`; senão `HomeScreen`. A decisão vira função pura `nextStep(record)` em
`lib/features/auth/` para ser testada sem widget. De `WelcomeScreen`, "Criar conta com e-mail" e "Já tenho conta"
abrem `SignUpScreen` e `SignInScreen` com `Navigator.push`; ao conectar, o `_Gate` troca a raiz sozinho.

**12. "Sobre você" em passos** (`AboutYouScreen`, um `PageView` sem deslizar, botão "Continuar" e indicador de
passo): 1) interesses (chips do catálogo `interests`, agrupados por categoria, pelo menos 1); 2) desde quando estão
juntos (seletor de mês e ano, sem data futura); 3) filhos (sim / não / prefiro não dizer / pular); 4) onde moram
(UF em lista + cidade; prefiro não dizer / pular); 5) profissão (texto; prefiro não dizer / pular). Os passos 1–2
são obrigatórios, os demais têm "Pular". Grava tudo num único `PATCH` no final; erro do servidor volta ao passo do
campo. Nome vindo do Google aparece no passo 1 ("Oi, Ana") e pode ser corrigido ali. Regras de montar o corpo e de
completude ficam em `ProfileService`, fora do widget.

**13. Textos** revisados com a skill humanizer; mensagens de erro do servidor continuam passando por
`friendlyError`, que ganha "e-mail ou senha incorretos" para o 400 do login e "esse e-mail já tem conta" para o
`validation_not_unique` do cadastro.

**14. Prévia no navegador em moldura de celular.** Regra do projeto: tela nova começa pelo `flutter run -d chrome`.
O app gera a plataforma `web` e, só quando `kIsWeb`, `main.dart` envolve o `MaterialApp` num `PhoneFrame` (largura
fixa de 390 × 844 dp, centralizado, cantos arredondados, fundo neutro em volta) para o navegador mostrar o visual
mobile, inclusive em tela cheia para apresentar. Em telas estreitas (largura < 500) a moldura some e o app ocupa a
tela. Sem `kIsWeb` nada muda. Para apresentar, `?tema=claro` ou `?tema=escuro` na URL força o tema;
sem parâmetro segue o sistema. Consequências: `AppConfig.pbUrl` passa a ter padrão `http://127.0.0.1:8090` no
navegador; o botão do Google segue a regra "só Android" (`!kIsWeb && android`), então não aparece na prévia; no
navegador o `flutter_secure_storage` guarda a sessão de forma mais fraca (localStorage cifrado), aceitável porque a
web não é publicada. Nenhum pacote usado pelo app depende de `dart:io`, então o build web funciona sem condicional.

## Risks / Trade-offs

- **Google não aceita redirect HTTP fora de `localhost`.** No emulador o app fala com `10.0.2.2:8090`, que o Google
  recusa. Teste local: `adb reverse tcp:8090 tcp:8090` e `--dart-define=PB_URL=http://127.0.0.1:8090`, com
  `http://127.0.0.1:8090/api/oauth2-redirect` cadastrado no Google Cloud. Vai para o README.
- **OAuth2 depende do realtime (SSE) atravessando o Caddy.** O Caddy repassa SSE sem configuração extra, mas o
  fluxo precisa ser testado na VPS antes da loja.
- **Cidade em texto livre** gera grafias diferentes ("Sao Paulo", "SP"). Aceito agora; lista do IBGE fica para quando
  a cidade for usada em recomendação.
- **Contas de dev já existentes** caem na etapa "Sobre você" ao abrir o app. Esperado, sem migração de dados.
- **Conflito de arquivo** com `desligar-vinculo-e-excluir-conta` em `couples.pb.js` e na migration: as duas adicionam
  campos diferentes em `couples`, em migrations separadas; quem for aplicada depois ajusta o timestamp e confere.
- **Não dá para testar o Google de ponta a ponta automaticamente.** O teste de widget confere que o botão chama o
  serviço com `'google'` e que desistir (exceção de cancelamento) volta à página inicial sem erro; o fluxo real é
  conferido à mão no emulador.

## Migration Plan

Migration nova `<timestamp>_profile_and_oauth.js`: campos em `users` e `couples`, `users.oauth2.enabled = true` e
`mappedFields`. O `down` remove os campos e desliga o OAuth2. Na VPS: subir migration e hooks; configurar o provedor
Google no painel (`/_/` → users → OAuth2) com as credenciais de produção e o redirect
`https://<domínio>/api/oauth2-redirect`.
