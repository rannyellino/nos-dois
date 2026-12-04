# Nós Dois

App Android/iOS para casais: atividades do dia, sugestões de conversa, fotos do casal e recomendações pelos
interesses dos dois. App em Flutter (`app/`), backend PocketBase (`backend/`), deploy numa VPS Linux (`deploy/`).

As regras do projeto, para pessoas e agentes de IA, estão no `CLAUDE.md` (o `AGENTS.md` tem o mesmo conteúdo). Leia
antes de começar.

## Pré-requisitos (cada máquina de desenvolvimento)

| Ferramenta | Para quê | Instalação |
|---|---|---|
| Git | código | https://git-scm.com |
| Flutter (canal stable, Dart ≥ 3.6) | app | https://docs.flutter.dev/get-started/install — depois `flutter doctor` |
| Android Studio (+ emulador) | rodar no Android | pelo instalador do Flutter |
| Xcode (só no macOS) | rodar/publicar no iOS | App Store |
| Python 3.10+ | smoke test do backend e scripts da skill ui-ux-pro-max | https://www.python.org |
| Node.js 18+ e OpenSpec CLI | especificações (SDD) e testes das funções do backend | `npm install -g @fission-ai/openspec` (projeto iniciado na 1.15) |
| bash e curl | script do PocketBase | no Windows, o Git Bash que vem com o Git |
| Claude Code (opcional) | agente com as skills e comandos do projeto | https://claude.com/claude-code |

O binário do PocketBase não precisa ser instalado à parte: o script abaixo baixa a versão fixada do projeto.

## Primeira vez numa máquina nova

```bash
git clone https://github.com/rannyellino/nos-dois.git
cd nos-dois
```

### Backend

```bash
cd backend
bash scripts/get-pocketbase.sh                       # baixa o PocketBase na versão fixada (dev e VPS usam a mesma)
./pocketbase superuser upsert voce@exemplo.com <senha>   # login do painel admin local
./pocketbase serve                                   # http://127.0.0.1:8090 — admin em /_/
```

No primeiro `serve`, as migrations de `pb_migrations/` criam o schema e o catálogo inicial. O banco local
(`backend/pb_data/`) é de cada máquina e não vai para o git.

Teste de ponta a ponta das regras, com o `serve` rodando (em outro terminal):

```bash
python tests/smoke_test.py
node --test tests/nd_test.js     # funções puras dos hooks (ritmo do casal, datas); não precisa do servidor
```

No Windows o PocketBase não recarrega `pb_hooks/` sozinho: depois de mudar um hook, pare e suba o `serve` de novo.

#### Login com Google (opcional no dev)

O app usa o OAuth2 do próprio PocketBase. As credenciais **não** ficam no git: cada ambiente configura as suas.

1. No Google Cloud Console, crie um cliente OAuth do tipo "Aplicativo da Web" e cadastre o redirect
   `http://127.0.0.1:8090/api/oauth2-redirect` (dev) ou `https://<domínio>/api/oauth2-redirect` (produção).
2. No painel do PocketBase (`/_/` → coleção `users` → Options → OAuth2), ative o provedor Google com o Client ID e o
   Client secret.
3. Para testar no emulador Android, o Google só aceita `127.0.0.1` em http: rode `adb reverse tcp:8090 tcp:8090` e
   use `--dart-define=PB_URL=http://127.0.0.1:8090`.

Se o e-mail do Google já tem conta criada por e-mail e senha, o PocketBase entra na mesma conta e troca a senha por
uma aleatória (proteção contra alguém criar conta antes com o e-mail de outra pessoa). Daí em diante essa pessoa
entra pelo Google. O botão "Continuar com Google" só aparece no Android até existir "Entrar com Apple".

#### Foto das atividades do catálogo

Cada atividade (painel `/_/` → `activities` → campo `image`) pode ter uma foto, que aparece no cartão da tela
"Hoje". Use WebP ou JPEG de 1200×800 com até ~80 KB (o servidor aceita até 300 KB) e só imagens com direito de uso.
Sem foto, o cartão mostra uma faixa na cor da marca. A foto do catálogo é pública (igual para todos, sem dado de
ninguém); as fotos do casal continuam protegidas.

### App

Na primeira vez, gere as pastas nativas (não mexe em `lib/` nem no `pubspec.yaml`):

```bash
cd app
flutter create --org br.com.nosdois --project-name nos_dois --platforms android,ios,web .
flutter pub get
```

As pastas `android/`, `ios/` e `web/` já estão no repositório; o `flutter create` acima só é preciso se faltarem.
Nesse caso, refaça os ajustes nativos:

- `android/app/src/main/AndroidManifest.xml`: `<uses-permission android:name="android.permission.INTERNET"/>`.
- `android/app/src/debug/AndroidManifest.xml`: `android:usesCleartextTraffic="true"` no `<application>` (só no
  debug, para falar com o PocketBase local por http).
- `ios/Runner/Info.plist`: `NSCameraUsageDescription` e `NSPhotoLibraryUsageDescription` (textos em português
  explicando que as fotos são para o mural do casal).

Rodar e testar:

```bash
flutter run -d chrome --dart-define=PB_URL=http://127.0.0.1:8090  # prévia no navegador (moldura de celular, só para ver/apresentar)
# + --dart-define=ND_TEST_LOGIN=true: modo de teste, qualquer e-mail e senha entram (cria a conta se não existir;
#   "ana" vira ana@teste.local, senha curta é completada). Só para testes locais, nunca em build de loja.
flutter run --dart-define=PB_URL=http://10.0.2.2:8090   # emulador Android (10.0.2.2 = esta máquina)
flutter run --dart-define=PB_URL=http://127.0.0.1:8090  # simulador iOS
flutter run --dart-define=PB_URL=http://<IP-do-PC>:8090 # celular físico na mesma rede (serve com --http=0.0.0.0:8090)
flutter analyze
flutter test
```

## Como trabalhamos

- **Funcionalidade nova ou mudança de regra**: primeiro a especificação com OpenSpec (`/opsx:propose` no Claude Code),
  a outra pessoa revisa e só então implementamos (`/opsx:apply`) e arquivamos (`/opsx:archive`). Detalhes em
  `docs/desenvolvimento.md`. Mudanças em aberto ficam em `openspec/changes/`, as specs vigentes em `openspec/specs/`.
- **Testes antes de commit**: `python tests/smoke_test.py` e `node --test tests/nd_test.js` (backend) e `flutter analyze` + `flutter test` (app).
- **Git**: Conventional Commits (`feat(app): ...`, `fix(backend): ...`), um commit por unidade lógica.
- **Schema** só muda por migration nova em `backend/pb_migrations/`; nunca editar migration que já foi para a `main`.
- **Skills**: ficam em `.claude/skills/`; a tabela de quando usar cada uma está no `CLAUDE.md`.
- **Segredos** (chaves do Firebase, R2, assinatura das lojas) nunca entram no git; combinar por canal privado.

## Produção (VPS)

O PC de desenvolvimento não é a hospedagem. Na VPS (Linux):

1. Clonar o repositório em `/opt/nos-dois` e criar o usuário `nosdois` (dono de `/opt/nos-dois/backend/pb_data`).
2. `cd /opt/nos-dois/backend && bash scripts/get-pocketbase.sh`.
3. Copiar `deploy/nos-dois.service` para `/etc/systemd/system/` e `deploy/Caddyfile` para `/etc/caddy/` (trocar o
   domínio), `systemctl enable --now nos-dois caddy`.
4. No admin (`https://<dominio>/_/`): criar o superuser, configurar o storage S3 (Cloudflare R2) e o SMTP.

Antes de todo deploy, rodar a revisão de segurança descrita no `CLAUDE.md`.
