import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/rhythm/rhythm_card.dart';
import 'package:nos_dois/features/today/activity_card.dart';
import 'package:nos_dois/features/today/today_screen.dart';

import 'fakes.dart';

Future<void> pumpToday(WidgetTester tester, FakeToday today, FakeRhythm rhythm) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: TodayScreen(
        today: today,
        rhythm: rhythm,
        userName: 'Ana Souza',
        inviteCode: () async => 'ABC234',
        clock: () => DateTime(2026, 12, 1, 10),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cabeçalho e cartões na ordem: atividade, ritmo, conversa', (tester) async {
    tester.view.physicalSize = const Size(1170, 4000);
    addTearDown(tester.view.reset);
    final today = FakeToday([todayItem(), todayItem(slot: 'conversation', title: 'Pequenos gestos')]);
    await pumpToday(tester, today, FakeRhythm(today));

    expect(find.text('TERÇA-FEIRA, 1 DE DEZEMBRO'), findsOneWidget);
    expect(find.text('Olá, Ana.'), findsOneWidget);
    final activityY = tester.getTopLeft(find.byType(ActivityCard)).dy;
    final rhythmY = tester.getTopLeft(find.byType(RhythmCard)).dy;
    final conversationY = tester.getTopLeft(find.text('Pequenos gestos')).dy;
    expect(activityY < rhythmY && rhythmY < conversationY, isTrue);
  });

  testWidgets('dia sem atividade: mensagem própria e o ritmo continua', (tester) async {
    final today = FakeToday([]);
    await pumpToday(tester, today, FakeRhythm(today));
    expect(find.textContaining('Hoje não tem atividade nova'), findsOneWidget);
    expect(find.byType(ActivityCard), findsNothing);
    expect(find.byType(RhythmCard), findsOneWidget);
  });

  testWidgets('concluir recarrega o ritmo e mostra o aviso de +10 diamantes', (tester) async {
    tester.view.physicalSize = const Size(1170, 4000);
    addTearDown(tester.view.reset);
    final today = FakeToday([todayItem()]);
    final rhythm = FakeRhythm(today);
    await pumpToday(tester, today, rhythm);
    expect(find.text('0 dias seguidos'), findsOneWidget);

    await tester.tap(find.text('Marcar como concluída'));
    await tester.pumpAndSettle();

    expect(today.completed, ['ca-activity']);
    expect(rhythm.fetches, 2);
    expect(find.text('Atividade concluída. +10 diamantes!'), findsOneWidget);
    expect(find.textContaining('Algo deu errado'), findsNothing);
    expect(find.text('Atividade concluída'), findsOneWidget);
    expect(find.text('1 dia seguido'), findsOneWidget);
  });

  testWidgets('par ainda não entrou: aviso com o código', (tester) async {
    final today = FakeToday([todayItem()], partnerJoined: false);
    await pumpToday(tester, today, FakeRhythm(today));
    expect(find.textContaining('ABC234'), findsOneWidget);
  });
}
