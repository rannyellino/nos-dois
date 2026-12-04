import 'package:nos_dois/features/couple/couple_service.dart';
import 'package:pocketbase/pocketbase.dart';

/// Casal em memória: conta chamadas e deixa o teste disparar a entrada do par.
class FakeCouple extends CoupleService {
  FakeCouple({this.members = 1, this.joinError}) : super(PocketBase('http://pb.test'));

  int members;
  final Object? joinError;
  final joins = <String>[];
  void Function()? _onJoined;
  bool stopped = false;

  @override
  Future<String> create() async => 'ABC234';

  @override
  Future<void> join(String code) async {
    joins.add(code);
    if (joinError != null) throw joinError!;
  }

  @override
  Future<String> inviteCode() async => 'ABC234';

  @override
  Future<int> memberCount() async => members;

  @override
  Future<Future<void> Function()> watchPartnerJoined(void Function() onJoined) async {
    _onJoined = onJoined;
    return () async => stopped = true;
  }

  @override
  Future<void> refreshSession() async {}

  bool get watching => _onJoined != null;

  /// Simula o evento do realtime: o par entrou.
  void partnerJoins() {
    members = 2;
    _onJoined?.call();
  }
}
