import 'package:flutter/foundation.dart';

/// Configuração de build. `PB_URL` vem por `--dart-define`; sem ele, o padrão aponta para o PocketBase local: no
/// emulador Android é 10.0.2.2 (= máquina de desenvolvimento), na prévia do navegador é a própria máquina.
class AppConfig {
  static const _pbUrlDefine = String.fromEnvironment('PB_URL');

  static String get pbUrl {
    if (_pbUrlDefine.isNotEmpty) return _pbUrlDefine;
    return kIsWeb ? 'http://127.0.0.1:8090' : 'http://10.0.2.2:8090';
  }

  /// Igual a MAX_PHOTOS_PER_DAY em backend/pb_hooks/lib/nd.js (o servidor é quem decide de verdade).
  static const maxPhotosPerDay = 3;

  /// Lado maior da foto enviada; mantém cada imagem em ~200–300 KB.
  static const photoMaxSide = 1080.0;
  static const photoQuality = 80;
}
