import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/brand_mark.dart';
import 'package:nos_dois/core/phone_frame.dart';
import 'package:nos_dois/core/theme.dart';

Widget _app() => MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => PhoneFrame(child: child!),
      home: const Scaffold(body: Text('conteúdo')),
    );

void main() {
  test('prévia aceita ?tema=claro e ?tema=escuro e segue o sistema sem parâmetro', () {
    expect(previewThemeMode(Uri.parse('http://x/?tema=claro')), ThemeMode.light);
    expect(previewThemeMode(Uri.parse('http://x/?tema=escuro')), ThemeMode.dark);
    expect(previewThemeMode(Uri.parse('http://x/')), ThemeMode.system);
  });

  testWidgets('tela larga mostra o app numa moldura de 390 de largura', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    final frame = find.byKey(const ValueKey('phone-frame'));
    expect(frame, findsOneWidget);
    expect(tester.getSize(frame).width, PhoneFrame.width);
    expect(find.text('conteúdo'), findsOneWidget);
  });

  testWidgets('tela estreita mostra o app sem moldura', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    expect(find.byKey(const ValueKey('phone-frame')), findsNothing);
    expect(find.text('conteúdo'), findsOneWidget);
  });

  testWidgets('marca é anunciada como "Nós Dois" pelo leitor de tela', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: const Scaffold(body: BrandMark())));
    expect(find.bySemanticsLabel('Nós Dois'), findsOneWidget);
    handle.dispose();
  });
}
