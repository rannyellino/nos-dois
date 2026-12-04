import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/couple/couple_screen.dart';
import 'package:pocketbase/pocketbase.dart';

import 'fake_couple.dart';

Future<void> pumpCouple(WidgetTester tester, FakeCouple couple) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: CoupleScreen(service: couple, onCreated: (_) {}, onSignOut: () {}),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra as duas opções do espaço', (tester) async {
    await pumpCouple(tester, FakeCouple());
    expect(find.text('O espaço de vocês'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Criar espaço'), findsOneWidget);
    expect(find.text('Entrar com código'), findsOneWidget);
  });

  testWidgets('código curto não chama o servidor', (tester) async {
    final couple = FakeCouple();
    await pumpCouple(tester, couple);
    await tester.enterText(find.byType(TextField), 'abc');
    expect(find.text('ABC'), findsOneWidget); // minúscula vira maiúscula
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('O código tem 6 letras e números.'), findsOneWidget);
    expect(couple.joins, isEmpty);
  });

  testWidgets('código inexistente mostra "Código não encontrado." e fica na tela', (tester) async {
    final couple = FakeCouple(
      joinError: ClientException(statusCode: 404, response: {'message': 'Código não encontrado.'}),
    );
    await pumpCouple(tester, couple);
    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(couple.joins, ['ZZZZZZ']);
    expect(find.text('Código não encontrado.'), findsOneWidget);
    expect(find.text('O espaço de vocês'), findsOneWidget);
  });
}
