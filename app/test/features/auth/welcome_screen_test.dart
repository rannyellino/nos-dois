import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/theme.dart';
import 'package:nos_dois/features/auth/auth_service.dart';
import 'package:nos_dois/features/auth/welcome_screen.dart';
import 'package:pocketbase/pocketbase.dart';

class FakeAuth extends AuthService {
  FakeAuth() : super(PocketBase('http://pb.test'));

  int calls = 0;
  final google = Completer<void>();

  @override
  Future<void> signUp({required String name, required String email, required String password}) async => calls++;

  @override
  Future<void> signIn({required String email, required String password}) async => calls++;

  /// Como no app real: se a pessoa fecha o navegador, nunca termina.
  @override
  Future<void> signInWithGoogle() {
    calls++;
    return google.future;
  }
}

Widget app(FakeAuth auth) => MaterialApp(theme: AppTheme.light(), home: WelcomeScreen(auth: auth));

void main() {
  testWidgets('página inicial mostra criar conta e entrar', (tester) async {
    await tester.pumpWidget(app(FakeAuth()));
    expect(find.text('Criar conta com e-mail'), findsOneWidget);
    expect(find.text('Já tenho conta'), findsOneWidget);
    expect(find.bySemanticsLabel('Nós Dois'), findsWidgets);
  });

  testWidgets('Google aparece no Android e não no iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(app(FakeAuth()));
    expect(find.text('Continuar com Google'), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(Container());
    await tester.pumpWidget(app(FakeAuth()));
    expect(find.text('Continuar com Google'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('dados inválidos no cadastro não chamam o servidor', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.tap(find.text('Criar conta com e-mail'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'sem-arroba');
    await tester.enterText(find.widgetWithText(TextFormField, 'Senha'), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Conte como podemos te chamar.'), findsOneWidget);
    expect(find.text('Digite um e-mail válido.'), findsOneWidget);
    expect(find.text('A senha precisa de pelo menos 8 caracteres.'), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('desistir do Google volta à página inicial sem erro', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.ensureVisible(find.text('Continuar com Google'));
    await tester.tap(find.text('Continuar com Google'));
    await tester.pump();
    expect(find.text('Cancelar'), findsOneWidget);

    await tester.ensureVisible(find.text('Cancelar'));
    await tester.tap(find.text('Cancelar'));
    await tester.pump();
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('recusa na tela do Google também volta sem erro', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final auth = FakeAuth();
    await tester.pumpWidget(app(auth));
    await tester.ensureVisible(find.text('Continuar com Google'));
    await tester.tap(find.text('Continuar com Google'));
    await tester.pump();
    auth.google.completeError(const AuthCancelled());
    await tester.pump();
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
