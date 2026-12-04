import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/features/profile/profile_service.dart';
import 'package:pocketbase/pocketbase.dart';

RecordModel user(Map<String, dynamic> data) => RecordModel({'id': 'u1', 'name': 'Ana Souza', ...data});

void main() {
  test('três situações dos opcionais: resposta, prefiro não dizer e não informado', () {
    final u = user({'children': 'no', 'profession': '', 'declined': ['profession'], 'state': ''});
    expect(describeAnswer(u, 'children'), 'Não');
    expect(describeAnswer(u, 'profession'), 'Prefiro não dizer');
    expect(describeAnswer(u, 'location'), 'Não informado');
  });

  test('onde mora com e sem cidade', () {
    expect(describeAnswer(user({'state': 'SP', 'city': 'Campinas'}), 'location'), 'Campinas, SP');
    expect(describeAnswer(user({'state': 'MG'}), 'location'), 'Minas Gerais');
  });

  test('casal sem data e par ainda sem entrar', () {
    final me = user({'together_since': '2019-03'});
    final s = ProfileSummary.from(user: me, interestNames: const ['Cinema'], couple: RecordModel({'id': 'c1'}), members: [me]);
    expect(s.coupleSince, 'Data não informada');
    expect(s.partner, 'Esperando seu par entrar');
    expect(s.togetherSince, 'março de 2019');
  });

  test('par com o primeiro nome e casal com data', () {
    final me = user({});
    final partner = RecordModel({'id': 'u2', 'name': 'Bruno Lima'});
    final s = ProfileSummary.from(
      user: me,
      interestNames: const [],
      couple: RecordModel({'id': 'c1', 'together_since': '2020-12'}),
      members: [me, partner],
    );
    expect(s.partner, 'Bruno');
    expect(s.coupleSince, 'dezembro de 2020');
    expect(s.togetherSince, 'Não informado');
  });

  test('rascunho preenchido a partir do perfil salvo', () {
    final d = ProfileDraft.fromRecord(user({
      'interests': ['i1', 'i2'],
      'together_since': '2018-11',
      'children': 'yes',
      'state': 'RJ',
      'city': 'Niterói',
      'profession': '',
      'declined': ['profession'],
    }));
    expect(d.name, 'Ana Souza');
    expect(d.interestIds, {'i1', 'i2'});
    expect((d.year, d.month), (2018, 11));
    expect((d.children, d.hasChildren), (Answer.answered, true));
    expect((d.location, d.state, d.city), (Answer.answered, 'RJ', 'Niterói'));
    expect(d.profession, Answer.declined);
    // Salvar sem mudar nada grava o mesmo perfil.
    final body = ProfileService.buildBody(d);
    expect(body['declined'], ['profession']);
    expect(body['city'], 'Niterói');
    expect(body['together_since'], '2018-11');
  });
}
