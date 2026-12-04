import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/profile/profile_screen.dart';
import 'package:nos_dois/features/profile/profile_service.dart';

ProfileSummary summary({String profession = 'Prefiro não dizer'}) => ProfileSummary(
      name: 'Ana Souza',
      interests: const ['Cinema', 'Trilhas'],
      togetherSince: 'março de 2019',
      children: 'Não',
      location: 'Não informado',
      profession: profession,
      partner: 'Esperando seu par entrar',
      coupleSince: 'Data não informada',
    );

Future<void> pumpProfile(WidgetTester tester,
    {required Future<ProfileSummary> Function() load, Future<bool> Function(BuildContext)? onEdit, VoidCallback? onSignOut}) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(
      body: ProfileScreen(load: load, onEdit: onEdit ?? (_) async => false, onSignOut: onSignOut ?? () {}),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra o "Sobre você" e o casal, sem campo vazio', (tester) async {
    await pumpProfile(tester, load: () async => summary());
    for (final text in [
      'Ana Souza', 'Cinema, Trilhas', 'março de 2019', 'Não', 'Não informado', 'Prefiro não dizer',
      'Esperando seu par entrar', 'Data não informada',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('salvar a edição recarrega e avisa "Perfil atualizado."', (tester) async {
    var calls = 0;
    await pumpProfile(
      tester,
      load: () async => summary(profession: calls++ == 0 ? 'Prefiro não dizer' : 'Designer'),
      onEdit: (_) async => true,
    );
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Designer'), findsOneWidget);
    expect(find.text('Perfil atualizado.'), findsOneWidget);
  });

  testWidgets('"Sair" encerra a sessão', (tester) async {
    var signedOut = false;
    await pumpProfile(tester, load: () async => summary(), onSignOut: () => signedOut = true);
    await tester.tap(find.text('Sair'));
    expect(signedOut, isTrue);
  });
}
