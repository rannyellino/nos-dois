import 'package:pocketbase/pocketbase.dart';

class RhythmDay {
  const RhythmDay({required this.date, required this.day, required this.done, required this.today});

  factory RhythmDay.fromJson(Map<String, dynamic> json) => RhythmDay(
        date: json['date'] as String,
        day: (json['day'] as num).toInt(),
        done: json['done'] == true,
        today: json['today'] == true,
      );

  final String date;
  final int day;
  final bool done;
  final bool today;
}

/// Diamantes, dias seguidos e semana do casal (backend/pb_hooks/rhythm.pb.js). Calculado no servidor.
class Rhythm {
  const Rhythm({required this.diamonds, required this.streak, required this.week});

  factory Rhythm.fromJson(Map<String, dynamic> json) => Rhythm(
        diamonds: (json['diamonds'] as num?)?.toInt() ?? 0,
        streak: (json['streak'] as num?)?.toInt() ?? 0,
        week: ((json['week'] as List?) ?? const [])
            .map((e) => RhythmDay.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final int diamonds;
  final int streak;
  final List<RhythmDay> week;

  /// Casal que ainda não concluiu nenhum dia: o cartão convida a começar.
  bool get isNew => diamonds == 0;
}

class RhythmService {
  RhythmService(this.pb);

  final PocketBase pb;

  Future<Rhythm> fetch() async => Rhythm.fromJson(await pb.send<Map<String, dynamic>>('/api/nd/rhythm'));
}
