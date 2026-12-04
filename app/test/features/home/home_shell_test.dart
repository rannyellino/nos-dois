import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/home/home_screen.dart';

import '../couple/fake_couple.dart';

/// Página falsa com contador, para ver se o estado da aba sobrevive à troca.
class CounterPage extends StatefulWidget {
  const CounterPage(this.name, {super.key});

  final String name;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int n = 0;

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => setState(() => n++), child: Text('${widget.name} $n'));
}

Future<void> pumpShell(WidgetTester tester, FakeCouple couple, {String? inviteOnStart}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: HomeShell(
      couple: couple,
      inviteOnStart: inviteOnStart,
      pages: const [CounterPage('hoje'), CounterPage('fotos'), CounterPage('perfil')],
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('abre em Hoje, com a marca nas três abas', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpShell(tester, FakeCouple(members: 2));
    expect(find.text('hoje 0'), findsOneWidget);
    for (final tab in ['Fotos', 'Perfil', 'Hoje']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Nós Dois'), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('voltar para uma aba mantém o estado dela', (tester) async {
    await pumpShell(tester, FakeCouple(members: 2));
    await tester.tap(find.text('Fotos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('fotos 0'));
    await tester.pump();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotos'));
    await tester.pumpAndSettle();
    expect(find.text('fotos 1'), findsOneWidget);
  });

  testWidgets('casal completo não mostra "Convidar" nem acompanha o casal', (tester) async {
    final couple = FakeCouple(members: 2);
    await pumpShell(tester, couple);
    expect(find.text('Convidar'), findsNothing);
    expect(couple.watching, isFalse);
  });

  testWidgets('copiar o código põe na área de transferência e avisa', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await pumpShell(tester, FakeCouple(members: 1));
    await tester.tap(find.text('Convidar'));
    await tester.pumpAndSettle();
    expect(find.text('ABC234'), findsOneWidget);
    await tester.tap(find.text('Copiar código'));
    await tester.pumpAndSettle();

    expect(copied, 'ABC234');
    expect(find.text('Código copiado.'), findsOneWidget);
  });

  testWidgets('par entra com o app aberto: aviso de conectados e "Convidar" some', (tester) async {
    final couple = FakeCouple(members: 1);
    await pumpShell(tester, couple);
    expect(find.text('Convidar'), findsOneWidget);
    expect(couple.watching, isTrue);

    couple.partnerJoins();
    await tester.pumpAndSettle();

    expect(find.text('Vocês estão conectados.'), findsOneWidget);
    expect(find.text('Convidar'), findsNothing);
  });

  testWidgets('espaço recém-criado abre o convite sozinho', (tester) async {
    await pumpShell(tester, FakeCouple(members: 1), inviteOnStart: 'XYZ789');
    expect(find.text('XYZ789'), findsOneWidget);
    expect(find.text('Copiar código'), findsOneWidget);
  });
}
