/// Configuração de build. `PB_URL` vem por `--dart-define`; o padrão aponta para o PocketBase local visto do
/// emulador Android (10.0.2.2 = máquina de desenvolvimento).
class AppConfig {
  static const pbUrl = String.fromEnvironment('PB_URL', defaultValue: 'http://10.0.2.2:8090');

  /// Igual a MAX_PHOTOS_PER_DAY em backend/pb_hooks/lib/nd.js (o servidor é quem decide de verdade).
  static const maxPhotosPerDay = 3;

  /// Lado maior da foto enviada; mantém cada imagem em ~200–300 KB.
  static const photoMaxSide = 1080.0;
  static const photoQuality = 80;
}
