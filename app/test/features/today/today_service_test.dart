import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/features/rhythm/rhythm_service.dart';
import 'package:nos_dois/features/today/today_service.dart';

Map<String, dynamic> item({String slot = 'activity', String? status, Map<String, dynamic> activity = const {}}) => {
      'id': 'ca-$slot',
      'date': '2026-12-01',
      'slot': slot,
      if (status != null) 'status': status,
      'activity': {'id': 'a1', 'title': 'T', 'description': 'D', ...activity},
    };

void main() {
  test('TodayData lê a resposta de /api/nd/today', () {
    final data = TodayData.fromJson({
      'partner_joined': false,
      'items': [
        item(slot: 'conversation', status: 'done', activity: {'duration_min': 15}),
      ],
    });
    expect(data.partnerJoined, isFalse);
    expect(data.slot('conversation')!.done, isTrue);
    expect(data.slot('conversation')!.durationMin, 15);
    expect(data.slot('activity'), isNull);
  });

  test('status ausente vira pendente e duração ausente vira 0', () {
    final i = TodayItem.fromJson(item());
    expect(i.status, 'pending');
    expect(i.done, isFalse);
    expect(i.durationMin, 0);
  });

  test('foto vira endereço completo da miniatura; sem foto fica nula', () {
    final withImage = TodayItem.fromJson(
      item(activity: {'image': '/api/files/activities/a1/f.webp'}),
      baseUrl: 'http://pb.test',
    );
    expect(withImage.imageUrl, 'http://pb.test/api/files/activities/a1/f.webp?thumb=800x0');
    expect(TodayItem.fromJson(item(activity: {'image': ''})).imageUrl, isNull);
    expect(TodayItem.fromJson(item()).imageUrl, isNull);
  });

  test('Rhythm lê diamantes, sequência e semana', () {
    final r = Rhythm.fromJson({
      'diamonds': 30,
      'streak': 2,
      'week': [
        {'date': '2026-11-30', 'day': 30, 'done': true, 'today': false},
        {'date': '2026-12-01', 'day': 1, 'done': false, 'today': true},
      ],
    });
    expect(r.diamonds, 30);
    expect(r.streak, 2);
    expect(r.isNew, isFalse);
    expect(r.week.last.today, isTrue);
    expect(Rhythm.fromJson({}).isNew, isTrue);
  });
}
