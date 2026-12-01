# Nós Dois

App Android/iOS para casais: atividades do dia, sugestões de conversa, fotos do casal e recomendações pelos
interesses dos dois. App em Flutter (`app/`), backend PocketBase (`backend/`), deploy numa VPS Linux (`deploy/`).

## Desenvolvimento (PC local)

### Backend

```bash
cd backend
bash scripts/get-pocketbase.sh                      # binário na versão fixada
./pocketbase superuser upsert voce@exemplo.com <senha>
./pocketbase serve                                  # http://127.0.0.1:8090 — admin em /_/
python tests/smoke_test.py                          # (outro terminal) testa as regras de ponta a ponta
```

As migrations em `pb_migrations/` criam o schema e um catálogo inicial de interesses e sugestões.

### App

Precisa do [Flutter](https://docs.flutter.dev/get-started/install) instalado. Na primeira vez, gere as pastas
nativas (não mexe em `lib/` nem no `pubspec.yaml`):

```bash
cd app
flutter create --org br.com.nosdois --project-name nos_dois --platforms android,ios .
flutter pub get
```

Depois do `flutter create`, ajuste os arquivos nativos:

- `android/app/src/main/AndroidManifest.xml`: `<uses-permission android:name="android.permission.INTERNET"/>`.
- `android/app/src/debug/AndroidManifest.xml`: `android:usesCleartextTraffic="true"` no `<application>` (só no
  debug, para falar com o PocketBase local por http).
- `ios/Runner/Info.plist`: `NSCameraUsageDescription` e `NSPhotoLibraryUsageDescription` (textos em português
  explicando que as fotos são para o mural do casal).

Rodar:

```bash
flutter run --dart-define=PB_URL=http://10.0.2.2:8090   # emulador Android
flutter run --dart-define=PB_URL=http://127.0.0.1:8090  # simulador iOS
flutter test
```

## Produção (VPS)

O PC de desenvolvimento não é a hospedagem. Na VPS (Linux):

1. Clonar o repositório em `/opt/nos-dois` e criar o usuário `nosdois` (dono de `/opt/nos-dois/backend/pb_data`).
2. `cd /opt/nos-dois/backend && bash scripts/get-pocketbase.sh`.
3. Copiar `deploy/nos-dois.service` para `/etc/systemd/system/` e `deploy/Caddyfile` para `/etc/caddy/` (trocar o
   domínio), `systemctl enable --now nos-dois caddy`.
4. No admin (`https://<dominio>/_/`): criar o superuser, configurar o storage S3 (Cloudflare R2) e o SMTP.
