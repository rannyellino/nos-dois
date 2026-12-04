import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/today/activity_card.dart';
import 'package:nos_dois/features/today/today_service.dart';

import 'fakes.dart';

Future<void> pumpCard(WidgetTester tester, TodayItem item, {VoidCallback? onComplete}) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityCard(item: item, busy: false, onComplete: onComplete ?? () {}),
          ),
        ),
      ),
    );

void main() {
  testWidgets('com foto: descrição da foto para leitor de tela', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, todayItem(imageUrl: 'http://pb.test/a.webp?thumb=800x0'));
    expect(find.bySemanticsLabel('Foto da atividade: Jantar sem celular'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('sem foto: cabeçalho na cor da marca no lugar', (tester) async {
    await pumpCard(tester, todayItem());
    expect(find.byKey(const ValueKey('activity-color-header')), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('sem duração: mostra o resto e esconde os minutos', (tester) async {
    await pumpCard(tester, todayItem(durationMin: 0));
    expect(find.text('Jantar sem celular'), findsOneWidget);
    expect(find.text('+10 diamantes'), findsOneWidget);
    expect(find.textContaining('min'), findsNothing);
  });

  testWidgets('com duração: mostra os minutos', (tester) async {
    await pumpCard(tester, todayItem(durationMin: 25));
    expect(find.text('25 min'), findsOneWidget);
  });

  testWidgets('pendente conclui; concluída fica desativada', (tester) async {
    var taps = 0;
    await pumpCard(tester, todayItem(), onComplete: () => taps++);
    await tester.ensureVisible(find.text('Marcar como concluída'));
    await tester.tap(find.text('Marcar como concluída'));
    expect(taps, 1);

    await pumpCard(tester, todayItem(done: true), onComplete: () => taps++);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(of: find.text('Atividade concluída'), matching: find.byWidgetPredicate((w) => w is FilledButton)),
    );
    expect(button.onPressed, isNull);
  });
}
