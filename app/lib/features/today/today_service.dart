import 'package:pocketbase/pocketbase.dart';

import '../../core/dates.dart';

class TodayItem {
  const TodayItem({
    required this.id,
    required this.slot,
    required this.status,
    required this.title,
    required this.description,
    required this.durationMin,
  });

  factory TodayItem.fromJson(Map<String, dynamic> json) {
    final activity = json['activity'] as Map<String, dynamic>;
    return TodayItem(
      id: json['id'] as String,
      slot: json['slot'] as String,
      status: (json['status'] as String?) ?? 'pending',
      title: activity['title'] as String,
      description: activity['description'] as String,
      durationMin: (activity['duration_min'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String slot;
  final String status;
  final String title;
  final String description;
  final int durationMin;

  bool get done => status == 'done';
}

class TodayData {
  const TodayData({required this.items, required this.partnerJoined});

  factory TodayData.fromJson(Map<String, dynamic> json) => TodayData(
        items: (json['items'] as List)
            .map((e) => TodayItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        partnerJoined: json['partner_joined'] == true,
      );

  final List<TodayItem> items;
  final bool partnerJoined;
}

/// Sugestões do dia (backend/pb_hooks/today.pb.js) e marcação de status.
class TodayService {
  TodayService(this.pb);

  final PocketBase pb;

  Future<TodayData> fetch() async {
    final json = await pb.send<Map<String, dynamic>>('/api/nd/today', query: {'date': localDateKey()});
    return TodayData.fromJson(json);
  }

  Future<void> setStatus(String coupleActivityId, String status) =>
      pb.collection('couple_activities').update(coupleActivityId, body: {'status': status});

  Future<void> respond(String coupleActivityId, String text) =>
      pb.collection('responses').create(body: {'couple_activity': coupleActivityId, 'text': text});
}
