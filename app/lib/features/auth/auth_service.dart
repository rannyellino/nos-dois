import 'package:flutter/foundation.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/errors.dart';
import '../profile/profile_service.dart';

/// Telas da raiz, na ordem em que a pessoa passa por elas.
enum AppStep { welcome, aboutYou, couple, home }

/// Para onde vai quem abre o app: sem sessão -> boas-vindas; perfil incompleto -> "Sobre você"; sem casal -> formar
/// o casal; senão a tela inicial.
AppStep nextStep({required bool signedIn, RecordModel? user}) {
  if (!signedIn || user == null) return AppStep.welcome;
  if (!ProfileService.isComplete(user)) return AppStep.aboutYou;
  if (user.getStringValue('couple').isEmpty) return AppStep.couple;
  return AppStep.home;
}

/// "Continuar com Google" só no Android: a App Store exige "Entrar com Apple" junto, que ainda não existe.
bool googleSignInAvailable() => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Erro de login/cadastro já com a mensagem que a pessoa vê.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A pessoa desistiu na tela do Google: volta sem mensagem de erro.
class AuthCancelled implements Exception {
  const AuthCancelled();
}

/// Modo de teste: transforma qualquer digitação numa credencial que o servidor aceita, sempre do mesmo jeito (a mesma
/// digitação entra de novo na mesma conta). Sem "@" vira `<texto>@teste.local`; senha curta é completada até 8.
({String email, String password}) testCredentials(String email, String password) {
  var e = email.trim().toLowerCase();
  if (!e.contains('@') || e.startsWith('@') || e.endsWith('@')) {
    final local = e.replaceAll(RegExp(r'[^a-z0-9._-]'), '');
    e = '${local.isEmpty ? 'teste' : local}@teste.local';
  }
  return (email: e, password: password.padRight(8, '0'));
}

class AuthService {
  AuthService(this.pb, {this.testMode = AppConfig.testLogin});

  final PocketBase pb;

  /// Ver [AppConfig.testLogin].
  final bool testMode;

  static const wrongCredentials = 'E-mail ou senha incorretos.';
  static const emailTaken = 'Esse e-mail já tem conta. Toque em "Já tenho conta" para entrar.';
  static const googleUnavailable = 'O login com Google ainda não está disponível. Use o e-mail por enquanto.';

  Future<void> signUp({required String name, required String email, required String password}) async {
    if (testMode) return _testEnter(email, password, name: name);
    try {
      await pb.collection('users').create(body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'passwordConfirm': password,
      });
    } on ClientException catch (e) {
      final data = e.response['data'];
      if (data is Map && data['email'] is Map) throw const AuthFailure(emailTaken);
      throw AuthFailure(friendlyError(e));
    }
    await signIn(email: email, password: password);
  }

  /// Modo de teste: entra se a conta existe; se não existe, cria e entra. Cadastro com e-mail que já tem conta também
  /// só entra. A única recusa é e-mail existente com outra senha.
  Future<void> _testEnter(String email, String password, {String? name}) async {
    final c = testCredentials(email, password);
    try {
      await pb.collection('users').authWithPassword(c.email, c.password);
      return;
    } on ClientException catch (e) {
      if (e.statusCode != 400) throw AuthFailure(friendlyError(e));
    }
    try {
      final fallbackName = c.email.split('@').first;
      await pb.collection('users').create(body: {
        'name': (name?.trim().isNotEmpty ?? false) ? name!.trim() : fallbackName,
        'email': c.email,
        'password': c.password,
        'passwordConfirm': c.password,
      });
    } on ClientException catch (e) {
      final data = e.response['data'];
      if (data is Map && data['email'] is Map) {
        throw const AuthFailure('Esse e-mail já tem conta com outra senha.');
      }
      throw AuthFailure(friendlyError(e));
    }
    try {
      await pb.collection('users').authWithPassword(c.email, c.password);
    } on ClientException catch (e) {
      throw AuthFailure(friendlyError(e));
    }
  }

  /// Mesma mensagem para e-mail sem conta e senha errada, para não revelar quem tem conta.
  Future<void> signIn({required String email, required String password}) async {
    if (testMode) return _testEnter(email, password);
    try {
      await pb.collection('users').authWithPassword(email.trim(), password);
    } on ClientException catch (e) {
      if (e.statusCode == 400) throw const AuthFailure(wrongCredentials);
      throw AuthFailure(friendlyError(e));
    }
  }

  /// Abre o Google no navegador e espera a resposta pelo realtime do PocketBase. Se a pessoa fechar o navegador sem
  /// autorizar, este Future não termina: quem chama oferece "Cancelar" (ver WelcomeScreen).
  Future<void> signInWithGoogle() async {
    try {
      await pb.collection('users').authWithOAuth2('google', (url) async {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      });
    } on ClientException catch (e) {
      final original = e.originalError;
      // Recusa na tela do Google chega como "OAuth2 redirect error" (StateError) no SDK.
      if (original is StateError) throw const AuthCancelled();
      if (original.toString().contains('missing provider')) throw const AuthFailure(googleUnavailable);
      throw AuthFailure(friendlyError(e));
    }
  }
}
