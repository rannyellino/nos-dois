import 'dart:async';

import 'package:pocketbase/pocketbase.dart';

/// Rotas de casal do backend (backend/pb_hooks/couples.pb.js) e acompanhamento do casal em tempo real.
class CoupleService {
  CoupleService(this.pb);

  final PocketBase pb;

  /// Cria o casal e devolve o código de convite. Não recarrega a sessão: quem chama guarda o código antes, porque
  /// recarregar troca a tela (ver [refreshSession]).
  Future<String> create() async {
    final res = await pb.send<Map<String, dynamic>>('/api/nd/couple/create', method: 'POST');
    return res['invite_code'] as String;
  }

  Future<void> join(String code) async {
    await pb.send('/api/nd/couple/join', method: 'POST', body: {'code': code.trim().toUpperCase()});
    await refreshSession();
  }

  String get _coupleId => pb.authStore.record!.getStringValue('couple');

  /// Código de convite do casal atual (para mostrar enquanto o par não entrou).
  Future<String> inviteCode() async {
    final couple = await pb.collection('couples').getOne(_coupleId);
    return couple.getStringValue('invite_code');
  }

  /// Quantas pessoas o casal tem agora (cobre quem estava com o app fechado quando o par entrou).
  Future<int> memberCount() async {
    final couple = await pb.collection('couples').getOne(_coupleId);
    return couple.getListValue<String>('members').length;
  }

  /// Chama [onJoined] quando o casal passa a ter 2 pessoas. Devolve como parar de acompanhar. O servidor só entrega
  /// eventos do casal a quem é membro (viewRule de couples).
  Future<Future<void> Function()> watchPartnerJoined(void Function() onJoined) async {
    var done = false;
    late final Future<void> Function() stop;
    stop = await pb.collection('couples').subscribe(_coupleId, (event) {
      final members = event.record?.getListValue<String>('members') ?? const [];
      if (done || members.length < 2) return;
      done = true;
      onJoined();
      unawaited(stop());
    });
    return stop;
  }

  // O vínculo mudou no servidor: recarrega o usuário da sessão para o app enxergar o casal.
  Future<void> refreshSession() => pb.collection('users').authRefresh();
}
