import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pocketbase/pocketbase.dart';

import 'config.dart';

const _authKey = 'pb_auth';

/// Cliente único do PocketBase. A sessão fica no armazenamento seguro do aparelho (Keychain/Keystore).
Future<PocketBase> createPocketBase() async {
  const storage = FlutterSecureStorage();
  final store = AsyncAuthStore(
    save: (data) => storage.write(key: _authKey, value: data),
    clear: () => storage.delete(key: _authKey),
    initial: await storage.read(key: _authKey),
  );
  return PocketBase(AppConfig.pbUrl, authStore: store);
}
