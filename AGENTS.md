# AGENTS.md

This file provides guidance to AI coding agents (Codex, Claude Code and others) when working with code in this repository.

## Regra obrigatória: CLAUDE.md ↔ AGENTS.md

`CLAUDE.md` e `AGENTS.md` têm o **mesmo conteúdo** (só o cabeçalho muda). Toda alteração em um deve ser replicada
no outro na mesma tarefa/commit. Nunca deixe os dois divergirem.

## Subagentes

Opus = orquestrador (nunca spawnar `model: "opus"`). Haiku: busca/leitura/listagem/Explore pequeno. Sonnet:
implementação, refatoração, análise multi-arquivo, testes, Explore médio/amplo.

## O que é

**Nós Dois**: app Android/iOS para casais que já estão juntos — atividades do dia, sugestões de conversa, fotos do
casal e recomendações de entretenimento cruzando os interesses dos dois. Uso esperado de 20–30 min/dia. O que guia
toda decisão técnica:

- **Leve e rápido**: cada ação responde na hora; evitar dependência pesada.
- **Infra mínima**: produção numa VPS básica (pouca CPU/RAM); nada que exija vários serviços.
- **Imagens**: no máximo **3 fotos por usuário por dia**, comprimidas no app antes do upload.

## Regras de negócio

**Conta e vínculo do casal**
- Cada pessoa tem a **própria conta** (login pessoal); não existe conta compartilhada do casal.
- O casal se forma por **match dentro do app**: um cria o vínculo e recebe um código, o outro digita o código e as
  duas contas ficam ligadas. Uma conta só pode estar ligada a **um** casal por vez, e um casal tem no máximo 2 pessoas.
- O vínculo **continua ativo até um dos dois desligá-lo ou excluir a própria conta**. Nenhum dos dois precisa da
  aprovação do outro para desligar; nada desliga sozinho (inatividade, tempo etc.).
- **Ao desligar** (ou quando um exclui a conta): o vínculo cai na hora e as duas contas ficam livres para um novo
  casal; o casal antigo não recebe mais nada. As **fotos ficam só para baixar, para os dois, por 7 dias**; depois,
  **tudo do casal é apagado** de forma definitiva (fotos e arquivos, respostas, sugestões, o casal). Antes de confirmar,
  o app oferece baixar as fotos.
- Ainda não implementado: especificado em `openspec/changes/desligar-vinculo-e-excluir-conta/` (aguardando revisão).

**Ambientes**: o PC Windows onde está o repositório é só **desenvolvimento** (PocketBase local em `backend/`). A
**produção é uma VPS Linux** separada — nada aqui é hospedagem. Binário e banco são de cada ambiente; o que vai do
repositório para a VPS é só `backend/pb_migrations/`, `backend/pb_hooks/` e `deploy/`.

## Stack

| Camada | Escolha |
|---|---|
| App | Flutter (Dart), um código para Android e iOS |
| Backend | PocketBase (binário único, SQLite, auth, arquivos, realtime) |
| Arquivos | storage S3 do PocketBase apontado para Cloudflare R2 (produção) |
| Push | Firebase Cloud Messaging |
| Proxy/HTTPS | Caddy na frente do PocketBase (VPS) |

Não introduzir outro backend (Node, Python, Supabase) sem decisão explícita do usuário. Regra de negócio no servidor
fica em hooks JS do PocketBase (`backend/pb_hooks/`). O PocketBase é pré-1.0 e quebra compatibilidade entre versões:
versão fixada em `backend/scripts/get-pocketbase.sh`, mesma no dev e na VPS; antes de usar API de hook/migration,
conferir a doc da versão fixada (https://pocketbase.io/docs/), não confiar na memória.

## Comandos

```bash
# Backend (de backend/)
bash scripts/get-pocketbase.sh          # baixa o binário fixado para a máquina atual (dev ou VPS)
./pocketbase serve                      # http://127.0.0.1:8090, admin em /_/; aplica migrations pendentes
./pocketbase migrate up                 # aplica migrations sem subir o servidor
./pocketbase migrate create "nome"      # migration vazia em pb_migrations/
python tests/smoke_test.py              # com o serve rodando: regras de casal/fotos/rules de ponta a ponta (só local)
node --test tests/nd_test.js            # funções puras de pb_hooks/lib/nd.js (ritmo, datas), sem servidor

# App (de app/)
flutter pub get
flutter run -d chrome --dart-define=PB_URL=http://127.0.0.1:8090  # prévia no navegador, em moldura de celular
flutter run --dart-define=PB_URL=http://10.0.2.2:8090   # emulador Android -> PB local (simulador iOS: 127.0.0.1)
flutter analyze                                          # antes de todo commit do app
flutter test                                             # suíte inteira antes de todo commit do app
flutter test test/caminho/arquivo_test.dart              # um arquivo
flutter test --plain-name "nome do teste"                # um teste
```

Ambiente novo: `backend/`: rodar o script do binário e `./pocketbase superuser upsert <email> <senha>`. `app/`: se
`android/`/`ios/`/`web/` não existirem, gerar com `flutter create --org br.com.nosdois --project-name nos_dois --platforms android,ios,web .`
(não sobrescreve `lib/` nem `pubspec.yaml`), depois `flutter pub get` e os ajustes nativos listados no `README.md`
(INTERNET, cleartext só no debug, textos de câmera/galeria no iOS).

## Arquitetura

```
app/        Flutter: lib/core (config, cliente PocketBase, tema), lib/features/<feature> (telas + lógica)
backend/    PocketBase: pb_migrations/ (schema versionado), pb_hooks/ (rotas e regras de servidor)
deploy/     Caddyfile e unit systemd da VPS
docs/       desenvolvimento.md (SDD e testes)
openspec/   specs vigentes (specs/) e mudanças em andamento (changes/)
.claude/    skills/ e commands/opsx/ do projeto (Claude Code); .agents/skills/ = fluxos OpenSpec para outros agentes
```

`backend/pocketbase(.exe)` e `backend/pb_data/` ficam fora do git.

**Modelo de dados** (PocketBase):
- `users` (auth): `name`, `avatar`, `couple`, `interests`, `fcm_token`. O usuário não pode alterar `couple` pela API.
- `couples`: `invite_code` (único), `members` (máx. 2). Criar/entrar no casal (e, quando existir, desligar) só pelas
  rotas `/api/nd/couple/*` (`couples.pb.js`), em transação — ver "Conta e vínculo do casal".
- `interests`: catálogo usado no perfil e nas recomendações.
- `activities`: catálogo curado no admin (`kind` = activity | conversation | entertainment, `interests`).
- `couple_activities`: o que foi sugerido ao casal num dia (`slot` = kind; único por casal+data+slot). Criadas só
  pela rota `GET /api/nd/today` (`today.pb.js`), que pontua o catálogo pelos interesses dos dois.
- `responses` e `photos`: `couple` e `user` são preenchidos pelo hook a partir do token, nunca pelo corpo da
  requisição. Limite de 3 fotos/dia por usuário (dia em America/Sao_Paulo) imposto no hook — o app também valida,
  mas o servidor é a fonte da verdade.

**Isolamento por casal**: toda coleção com dado do casal tem campo `couple` e API rules
`couple = @request.auth.couple`; nenhuma rota expõe dado de outro casal (objeto alheio = 404). Coleção nova nasce
com as rules na mesma migration.

**Hooks**: handlers do PocketBase rodam isolados e não enxergam variável/função do arquivo — código compartilhado
fica em `backend/pb_hooks/lib/nd.js` e cada handler faz `require(`${__hooks}/lib/nd.js`)` dentro de si. Regra de
servidor nova ganha caso em `backend/tests/smoke_test.py`.

**Schema só por migration** (`backend/pb_migrations/`, JS): nunca mudar schema só pelo painel admin sem a migration
correspondente — a VPS só recebe o que está nas migrations.

## Regras que valem pra todo código

**Antes de todo deploy** (subir para a VPS ou build de loja): ler `.claude/skills/security-and-hardening/SKILL.md`
e varrer o diff desde o último deploy pelo checklist dela, com security-reviewer + secure-code-guardian (rules de cada
coleção, rotas dos hooks, o que o app grava no aparelho), e rodar `dart pub outdated`. Achou algo: corrigir (com teste, commit), rodar as suítes e só então subir. Nada sobe com
achado em aberto sem o usuário aceitar explicitamente. Relatar o que foi verificado e corrigido.

**Git**: commit imediato após cada mudança concluída (Conventional Commits, um por unidade lógica; escopo `app`,
`backend`, `deploy`, `docs`...). **Push só quando o usuário pedir.** Add por caminho; arquivos soltos nunca entram.

**Dados**: dado que pode faltar ganha situação explícita (sem foto, sem interesse em comum, parceiro ainda não
entrou), nunca vazio calado. Ação que cria registro não pode duplicar se repetida (índice único + idempotência).

**Segurança e privacidade**
- Fotos são arquivos protegidos (acesso por token de arquivo), nunca URL pública.
- Sessão salva em `flutter_secure_storage`, nunca em `shared_preferences`. Sem segredo no app (o bundle é
  público). HTTPS sempre em produção.
- Exclusão de conta dentro do app + política de privacidade (Apple/Google/LGPD). Nunca logar e-mail, nome ou
  conteúdo de resposta/foto.

**App (front)**
- **Tela nova ou alterada começa pelo navegador** (`flutter run -d chrome`): o app abre numa moldura de celular para
  ver e apresentar o visual mobile antes do emulador. O navegador é só vitrine, não é alvo do produto: câmera,
  armazenamento seguro, push e login com Google se conferem no emulador antes de dar a tela por pronta.
- Celular primeiro: área de toque ≥ 48 dp, `SafeArea`, teclado não cobre campo; lista longa com `ListView.builder`
  paginada, nunca construir tudo de uma vez.
- Modo claro e escuro pelo tema (`ColorScheme`/tokens em `lib/core/theme.dart`), nunca cor solta em widget; contraste
  ≥ 4.5:1 nos DOIS temas; sempre skill `ui-ux-pro-max`. Acessibilidade: `Semantics`/`tooltip` em todo controle sem
  texto.
- Textos em português do Brasil, sem jargão técnico.

**Código**: comentários em português, só o "porquê". Dart com `flutter_lints` sem aviso; regra de negócio fora dos
widgets (serviços em `lib/features/<feature>/`).

## Skills do projeto (`.claude/skills/<nome>/SKILL.md`)

Versionadas no repositório para valerem em qualquer máquina. O Claude Code carrega sozinho; outros agentes leem o
`SKILL.md` indicado quando o assunto bater. Ler a skill **antes** de começar a tarefa correspondente:

| Quando | Skill |
|---|---|
| Qualquer código em `app/` (widgets, estado, navegação, plataforma, performance) | flutter-expert |
| Tela nova ou alterada, cor, tipografia, acessibilidade, revisão de UX | ui-ux-pro-max (sempre) + design-system (tokens/tema) |
| Hooks, migrations ou rotas em `backend/` (JS do PocketBase) | javascript-pro |
| Texto que o usuário lê: catálogo de atividades/conversas, mensagens do app, loja | humanizer |
| Funcionalidade nova ou mudança de regra | openspec-propose / -apply-change / -archive-change (ver `docs/desenvolvimento.md`); openspec-explore para pensar antes |
| Escrever ou organizar testes (smoke test do backend, `flutter test`) | test-master |
| Bug, erro ou comportamento inesperado | debugging-wizard |
| Revisar diff antes de commit grande ou a pedido | code-reviewer |
| Entrada de usuário, auth, rules de coleção, arquivos, dados guardados no aparelho | security-and-hardening |
| **Antes de todo deploy** | security-and-hardening (checklist) + security-reviewer + secure-code-guardian |
| Auditoria de segurança / modelo de ameaças | as quatro de segurança juntas: + cybersecurity-analyst |
| VPS, Caddy, systemd, backup, CI/CD | devops-engineer |
| README, docs, comentários de API | code-documenter |

Funcionalidade nova ou mudança de regra: especificar antes de codar (SDD com OpenSpec, `/opsx:propose` -> a outra pessoa
do projeto ou o usuário revisa -> `/opsx:apply` -> `/opsx:archive`), não TDD. Testes seguem obrigatórios: cada cenário
vira teste; bug corrigido ganha teste. Bug pequeno, texto e tarefa operacional não precisam de especificação. Detalhes:
`docs/desenvolvimento.md`; contexto do OpenSpec: `openspec/config.yaml`.

**Projeto a duas pessoas**: tudo que é preciso para rodar em outra máquina fica no `README.md` (pré-requisitos,
setup, comandos). Mudou setup, dependência ou ferramenta: atualizar o README no mesmo commit.

**Manutenção deste guia**: só regra que vale pro projeto inteiro, curta (regra + o porquê não óbvio); sem datas nem
histórico de incidentes (isso é do git/Obsidian). Lembrete: alterou aqui, altera o `AGENTS.md`.
