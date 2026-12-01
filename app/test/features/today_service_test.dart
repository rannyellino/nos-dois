import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/features/today/today_service.dart';

void main() {
  test('TodayData lê a resposta de /api/nd/today', () {
    final data = TodayData.fromJson({
      'date': '2026-12-01',
      'partner_joined': false,
      'items': [
        {
          'id': 'ca1',
          'date': '2026-12-01',
          'slot': 'conversation',
          'status': 'done',
          'activity': {
            'id': 'a1',
            'title': 'Pequenos gestos',
            'description': 'Qual gesto…',
            'kind': 'conversation',
            'duration_min': 15,
          },
        },
      ],
    });

    expect(data.partnerJoined, isFalse);
    expect(data.items, hasLength(1));
    expect(data.items.first.done, isTrue);
    expect(data.items.first.durationMin, 15);
  });

  test('status ausente vira pendente', () {
    final item = TodayItem.fromJson({
      'id': 'ca2',
      'slot': 'activity',
      'activity': {'title': 'T', 'description': 'D'},
    });
    expect(item.status, 'pending');
    expect(item.done, isFalse);
    expect(item.durationMin, 0);
  });
}
