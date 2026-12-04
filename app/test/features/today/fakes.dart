import 'package:nos_dois/features/rhythm/rhythm_service.dart';
import 'package:nos_dois/features/today/today_service.dart';
import 'package:pocketbase/pocketbase.dart';

TodayItem todayItem({
  String slot = 'activity',
  bool done = false,
  String title = 'Jantar sem celular',
  int durationMin = 25,
  String? imageUrl,
}) =>
    TodayItem(
      id: 'ca-$slot',
      slot: slot,
      status: done ? 'done' : 'pending',
      title: title,
      description: 'Preparem um jantar e deixem os celulares longe.',
      durationMin: durationMin,
      imageUrl: imageUrl,
    );

List<RhythmDay> week({Set<int> done = const {}, int today = 1}) => [
      for (var i = 0; i < 7; i++)
        RhythmDay(
          date: '2026-${i == 0 ? '11-30' : '12-0$i'}',
          day: i == 0 ? 30 : i,
          done: done.contains(i),
          today: i == today,
        ),
    ];

/// Serviço de "Hoje" em memória: concluir muda o status e conta as chamadas.
class FakeToday extends TodayService {
  FakeToday(this.items, {this.partnerJoined = true}) : super(PocketBase('http://pb.test'));

  List<TodayItem> items;
  final bool partnerJoined;
  final completed = <String>[];

  @override
  Future<TodayData> fetch() async => TodayData(items: items, partnerJoined: partnerJoined);

  @override
  Future<void> complete(String coupleActivityId) async {
    completed.add(coupleActivityId);
    items = [
      for (final i in items)
        i.id == coupleActivityId
            ? TodayItem(
                id: i.id,
                slot: i.slot,
                status: 'done',
                title: i.title,
                description: i.description,
                durationMin: i.durationMin,
                imageUrl: i.imageUrl,
              )
            : i,
    ];
  }
}

/// Ritmo em memória: cada atividade concluída no FakeToday vale 10.
class FakeRhythm extends RhythmService {
  FakeRhythm(this.today) : super(PocketBase('http://pb.test'));

  final FakeToday today;
  int fetches = 0;

  @override
  Future<Rhythm> fetch() async {
    fetches++;
    final doneToday = today.items.any((i) => i.slot == 'activity' && i.done);
    return Rhythm(
      diamonds: doneToday ? 10 : 0,
      streak: doneToday ? 1 : 0,
      week: week(done: doneToday ? {1} : {}),
    );
  }
}
