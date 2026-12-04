import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/notice.dart';
import 'package:nos_dois/core/theme.dart';

void main() {
  testWidgets('aviso aparece flutuando e é anunciado pelo leitor de tela', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(onPressed: () => showNotice(context, 'Código copiado.'), child: const Text('x')),
        ),
      ),
    ));
    await tester.tap(find.text('x'));
    await tester.pumpAndSettle();

    expect(find.text('Código copiado.'), findsOneWidget);
    final snack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snack.behavior ?? AppTheme.light().snackBarTheme.behavior, SnackBarBehavior.floating);
    final live = find.ancestor(
      of: find.text('Código copiado.'),
      matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true),
    );
    expect(live, findsWidgets);
  });
}
