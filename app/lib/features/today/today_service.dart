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
    this.imageUrl,
  });

  /// [baseUrl] = endereço do servidor; a foto vem como caminho e é pedida já na miniatura de 800 px.
  factory TodayItem.fromJson(Map<String, dynamic> json, {String baseUrl = ''}) {
    final activity = json['activity'] as Map<String, dynamic>;
    final image = (activity['image'] as String?) ?? '';
    return TodayItem(
      id: json['id'] as String,
      slot: json['slot'] as String,
      status: (json['status'] as String?) ?? 'pending',
      title: activity['title'] as String,
      description: activity['description'] as String,
      durationMin: (activity['duration_min'] as num?)?.toInt() ?? 0,
      imageUrl: image.isEmpty ? null : '$baseUrl$image?thumb=800x0',
    );
  }

  final String id;
  final String slot;
  final String status;
  final String title;
  final String description;
  final int durationMin;

  /// Nulo quando a atividade não tem foto no catálogo.
  final String? imageUrl;

  bool get done => status == 'done';
}

class TodayData {
  const TodayData({required this.items, required this.partnerJoined});

  factory TodayData.fromJson(Map<String, dynamic> json, {String baseUrl = ''}) => TodayData(
        items: (json['items'] as List)
            .map((e) => TodayItem.fromJson(e as Map<String, dynamic>, baseUrl: baseUrl))
            .toList(),
        partnerJoined: json['partner_joined'] == true,
      );

  final List<TodayItem> items;
  final bool partnerJoined;

  TodayItem? slot(String name) {
    for (final item in items) {
      if (item.slot == name) return item;
    }
    return null;
  }
}

/// Sugestões do dia (backend/pb_hooks/today.pb.js) e marcação de status.
class TodayService {
  TodayService(this.pb);

  final PocketBase pb;

  Future<TodayData> fetch() async {
    final json = await pb.send<Map<String, dynamic>>('/api/nd/today', query: {'date': localDateKey()});
    return TodayData.fromJson(json, baseUrl: _baseUrl);
  }

  String get _baseUrl => pb.baseURL.endsWith('/') ? pb.baseURL.substring(0, pb.baseURL.length - 1) : pb.baseURL;

  /// Concluir é definitivo: o servidor recusa voltar para pendente.
  Future<void> complete(String coupleActivityId) =>
      pb.collection('couple_activities').update(coupleActivityId, body: {'status': 'done'});

  Future<void> respond(String coupleActivityId, String text) =>
      pb.collection('responses').create(body: {'couple_activity': coupleActivityId, 'text': text});
}
