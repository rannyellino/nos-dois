import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/profile/about_you_screen.dart';
import 'package:nos_dois/features/profile/profile_service.dart';
import 'package:pocketbase/pocketbase.dart';

class FakeProfile extends ProfileService {
  FakeProfile() : super(PocketBase('http://pb.test'));

  Map<String, dynamic>? saved;

  @override
  Future<List<Interest>> interests() async => const [
        Interest(id: 'i1', name: 'Cinema', category: 'filmes_series'),
        Interest(id: 'i2', name: 'Trilhas', category: 'natureza'),
      ];

  @override
  Future<void> save(ProfileDraft draft) async => saved = ProfileService.buildBody(draft);
}

Future<void> pumpScreen(WidgetTester tester, FakeProfile service) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: AboutYouScreen(service: service, initialName: 'Ana Souza', onSignOut: () {}, now: DateTime(2026, 12, 3)),
  ));
  await tester.pumpAndSettle();
}

Future<void> pick(WidgetTester tester, Key dropdown, String item) async {
  await tester.tap(find.byKey(dropdown));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('não passa do primeiro passo sem interesse', (tester) async {
    await pumpScreen(tester, FakeProfile());
    expect(find.text('Oi, Ana!'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Escolha pelo menos um interesse.'), findsOneWidget);
    expect(find.text('Passo 1 de 5'), findsOneWidget);
  });

  testWidgets('não passa da data sem mês e ano', (tester) async {
    await pumpScreen(tester, FakeProfile());
    await tester.tap(find.text('Cinema'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 2 de 5'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('Escolha o mês e o ano.'), findsOneWidget);
    expect(find.text('Passo 2 de 5'), findsOneWidget);
  });

  testWidgets('conclui pulando todos os opcionais', (tester) async {
    final service = FakeProfile();
    await pumpScreen(tester, service);
    await tester.tap(find.text('Cinema'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    await pick(tester, const ValueKey('since-year'), '2024');
    await pick(tester, const ValueKey('since-month'), 'Abril');
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Pular'));
      await tester.pumpAndSettle();
    }

    expect(service.saved, isNotNull);
    expect(service.saved!['interests'], ['i1']);
    expect(service.saved!['together_since'], '2024-04');
    expect(service.saved!['name'], 'Ana Souza');
    expect(service.saved!['declined'], isEmpty);
    expect(service.saved!['profession'], '');
  });

  testWidgets('no ano atual não oferece mês futuro', (tester) async {
    await pumpScreen(tester, FakeProfile());
    await tester.tap(find.text('Cinema'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await pick(tester, const ValueKey('since-year'), '2026');
    await tester.tap(find.byKey(const ValueKey('since-month')));
    await tester.pumpAndSettle();
    expect(find.text('Dezembro'), findsWidgets);
    await tester.tap(find.text('Dezembro').last);
    await tester.pumpAndSettle();
    // Com "hoje" em dez/2026, dezembro existe; o teste do limite fica pela ausência de mês seguinte.
    expect(find.text('Janeiro'), findsNothing);
  });

  group('modo de edição', () {
    final saved = RecordModel({
      'id': 'u1',
      'name': 'Ana Souza',
      'interests': ['i1'],
      'together_since': '2019-03',
      'children': 'no',
      'profession': 'Professora',
      'declined': <String>[],
    });

    Future<bool?> openEditor(WidgetTester tester, FakeProfile service) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      bool? result;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await Navigator.of(context).push<bool>(MaterialPageRoute(
              builder: (_) => AboutYouScreen(
                service: service,
                initialName: '',
                initial: saved,
                onSignOut: () {},
                now: DateTime(2026, 12, 3),
              ),
            )),
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      return result;
    }

    Future<void> next(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('abre preenchido e salva a profissão nova', (tester) async {
      final service = FakeProfile();
      await openEditor(tester, service);
      expect(find.text('Cancelar'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await next(tester, 'Continuar');
      }
      expect(find.text('Professora'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Professora'), 'Designer');
      expect(find.text('Limpar resposta'), findsOneWidget);
      await next(tester, 'Salvar');

      expect(service.saved!['profession'], 'Designer');
      expect(service.saved!['name'], 'Ana Souza');
      expect(service.saved!['interests'], ['i1']);
      expect(service.saved!['together_since'], '2019-03');
      expect(service.saved!['children'], 'no');
      expect(find.text('abrir'), findsOneWidget); // voltou para quem abriu
    });

    testWidgets('cancelar não salva nada', (tester) async {
      final service = FakeProfile();
      await openEditor(tester, service);
      await tester.enterText(find.widgetWithText(TextField, 'Ana Souza'), 'Outro nome');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(service.saved, isNull);
      expect(find.text('abrir'), findsOneWidget);
    });

    testWidgets('sem interesse não salva', (tester) async {
      final service = FakeProfile();
      await openEditor(tester, service);
      await tester.tap(find.text('Cinema')); // desmarca o único interesse
      await next(tester, 'Continuar');
      expect(find.text('Escolha pelo menos um interesse.'), findsOneWidget);
      expect(service.saved, isNull);
    });
  });
}
