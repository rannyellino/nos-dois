import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nos_dois/features/auth/auth_service.dart';
import 'package:pocketbase/pocketbase.dart';

/// PocketBase com HTTP falso: responde [status]/[body] a qualquer requisição (formato real conferido no servidor).
PocketBase fakePb(int status, Map<String, dynamic> body) => PocketBase(
      'http://pb.test',
      httpClientFactory: () => MockClient((_) async => http.Response(jsonEncode(body), status)),
    );

RecordModel user({List<String> interests = const [], String since = '', String couple = ''}) =>
    RecordModel({'id': 'u1', 'interests': interests, 'together_since': since, 'couple': couple});

void main() {
  group('nextStep', () {
    test('sem sessão vai para as boas-vindas', () {
      expect(nextStep(signedIn: false), AppStep.welcome);
    });
    test('perfil incompleto vai para "Sobre você", mesmo com casal', () {
      expect(nextStep(signedIn: true, user: user(couple: 'c1', since: '2020-01')), AppStep.aboutYou);
      expect(nextStep(signedIn: true, user: user(couple: 'c1', interests: ['i1'])), AppStep.aboutYou);
    });
    test('perfil completo sem casal vai para formar o casal', () {
      expect(nextStep(signedIn: true, user: user(interests: ['i1'], since: '2020-01')), AppStep.couple);
    });
    test('perfil completo com casal vai para a tela inicial', () {
      expect(nextStep(signedIn: true, user: user(interests: ['i1'], since: '2020-01', couple: 'c1')), AppStep.home);
    });
  });

  group('modo de teste', () {
    test('qualquer digitação vira credencial aceita, sempre igual', () {
      expect(testCredentials('Ana', '1'), (email: 'ana@teste.local', password: '10000000'));
      expect(testCredentials('', ''), (email: 'teste@teste.local', password: '00000000'));
      expect(testCredentials(' Bia@x.com ', 'senha-longa'), (email: 'bia@x.com', password: 'senha-longa'));
    });

    test('conta inexistente é criada e entra', () async {
      final paths = <String>[];
      var authCalls = 0;
      final pb = PocketBase('http://pb.test', httpClientFactory: () => MockClient((req) async {
            paths.add(req.url.path);
            if (req.url.path.endsWith('auth-with-password')) {
              authCalls++;
              if (authCalls == 1) {
                return http.Response(jsonEncode({'data': {}, 'message': 'Failed to authenticate.', 'status': 400}), 400);
              }
              return http.Response(jsonEncode({'token': 't', 'record': {'id': 'u1', 'collectionName': 'users'}}), 200);
            }
            return http.Response(jsonEncode({'id': 'u1'}), 200);
          }));
      await AuthService(pb, testMode: true).signIn(email: 'ana', password: '1');
      expect(paths, [
        '/api/collections/users/auth-with-password',
        '/api/collections/users/records',
        '/api/collections/users/auth-with-password',
      ]);
    });
  });

  group('AuthService', () {
    const failed = {'data': {}, 'message': 'Failed to authenticate.', 'status': 400};

    test('senha errada e e-mail sem conta dão a mesma mensagem', () async {
      final wrongPassword = AuthService(fakePb(400, failed)).signIn(email: 'ana@x.com', password: 'errada123');
      final unknownEmail = AuthService(fakePb(400, failed)).signIn(email: 'ninguem@x.com', password: 'qualquer1');
      for (final attempt in [wrongPassword, unknownEmail]) {
        await expectLater(
          attempt,
          throwsA(isA<AuthFailure>().having((e) => e.message, 'mensagem', AuthService.wrongCredentials)),
        );
      }
    });

    test('e-mail já cadastrado sugere "Já tenho conta"', () async {
      final pb = fakePb(400, {
        'data': {'email': {'code': 'validation_not_unique', 'message': 'Value must be unique.'}},
        'message': 'Failed to create record.',
        'status': 400,
      });
      await expectLater(
        AuthService(pb).signUp(name: 'Ana', email: 'ana@x.com', password: 'senha-123'),
        throwsA(isA<AuthFailure>().having((e) => e.message, 'mensagem', AuthService.emailTaken)),
      );
    });
  });
}
