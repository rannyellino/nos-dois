import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/rhythm/rhythm_card.dart';
import 'package:nos_dois/features/rhythm/rhythm_service.dart';

import '../today/fakes.dart';

Future<void> pumpRhythm(WidgetTester tester, Rhythm rhythm) => tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: Scaffold(body: RhythmCard(rhythm: rhythm))),
    );

void main() {
  testWidgets('casal novo: 0 diamantes, 0 dias e convite para começar', (tester) async {
    await pumpRhythm(tester, Rhythm(diamonds: 0, streak: 0, week: week()));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 dias seguidos'), findsOneWidget);
    expect(find.textContaining('primeira atividade'), findsOneWidget);
  });

  testWidgets('semana com terça concluída e leitura acessível', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRhythm(tester, Rhythm(diamonds: 10, streak: 1, week: week(done: {1})));
    expect(find.byKey(const ValueKey('day-2026-12-01-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('day-2026-11-30')), findsOneWidget);
    expect(find.bySemanticsLabel('terça, 1, hoje: concluída'), findsOneWidget);
    expect(find.bySemanticsLabel('segunda, 30: não concluída'), findsOneWidget);
    expect(find.text('1 dia seguido'), findsOneWidget);
    expect(find.textContaining('primeira atividade'), findsNothing);
    handle.dispose();
  });
}
