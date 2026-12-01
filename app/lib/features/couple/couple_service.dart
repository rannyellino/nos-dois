import 'package:pocketbase/pocketbase.dart';

/// Rotas de casal do backend (backend/pb_hooks/couples.pb.js).
class CoupleService {
  CoupleService(this.pb);

  final PocketBase pb;

  /// Cria o casal e devolve o código de convite.
  Future<String> create() async {
    final res = await pb.send<Map<String, dynamic>>('/api/nd/couple/create', method: 'POST');
    await _refreshSession();
    return res['invite_code'] as String;
  }

  Future<void> join(String code) async {
    await pb.send('/api/nd/couple/join', method: 'POST', body: {'code': code.trim().toUpperCase()});
    await _refreshSession();
  }

  /// Código de convite do casal atual (para mostrar enquanto o parceiro não entrou).
  Future<String> inviteCode() async {
    final coupleId = pb.authStore.record!.getStringValue('couple');
    final couple = await pb.collection('couples').getOne(coupleId);
    return couple.getStringValue('invite_code');
  }

  // O vínculo mudou no servidor: recarrega o usuário da sessão para o app enxergar o casal.
  Future<void> _refreshSession() => pb.collection('users').authRefresh();
}
