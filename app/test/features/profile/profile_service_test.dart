import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/features/profile/profile_service.dart';
import 'package:pocketbase/pocketbase.dart';

ProfileDraft required() => ProfileDraft()
  ..name = ' Ana '
  ..interestIds.add('i1')
  ..year = 2019
  ..month = 4;

void main() {
  test('completo só com interesse e data', () {
    expect(ProfileService.isComplete(RecordModel({'interests': ['i1'], 'together_since': '2019-04'})), isTrue);
    expect(ProfileService.isComplete(RecordModel({'interests': <String>[], 'together_since': '2019-04'})), isFalse);
    expect(ProfileService.isComplete(RecordModel({'interests': ['i1'], 'together_since': ''})), isFalse);
  });

  test('mês com dois dígitos e nome sem espaços', () {
    final body = ProfileService.buildBody(required());
    expect(body['together_since'], '2019-04');
    expect(body['name'], 'Ana');
  });

  test('pular não grava nada no campo nem em "prefiro não dizer"', () {
    final body = ProfileService.buildBody(required());
    expect(body['children'], '');
    expect(body['state'], '');
    expect(body['city'], '');
    expect(body['profession'], '');
    expect(body['declined'], isEmpty);
  });

  test('"prefiro não dizer" limpa o valor e entra em declined', () {
    final d = required()
      ..children = Answer.declined
      ..hasChildren = true
      ..location = Answer.declined
      ..state = 'PE'
      ..city = 'Recife'
      ..profession = Answer.declined
      ..professionText = 'Designer';
    final body = ProfileService.buildBody(d);
    expect(body['children'], '');
    expect(body['state'], '');
    expect(body['city'], '');
    expect(body['profession'], '');
    expect(body['declined'], ['children', 'location', 'profession']);
  });

  test('respostas preenchidas vão para os campos', () {
    final d = required()
      ..children = Answer.answered
      ..hasChildren = false
      ..location = Answer.answered
      ..state = 'PE'
      ..city = ' Recife '
      ..profession = Answer.answered
      ..professionText = 'Designer';
    final body = ProfileService.buildBody(d);
    expect(body['children'], 'no');
    expect(body['state'], 'PE');
    expect(body['city'], 'Recife');
    expect(body['profession'], 'Designer');
    expect(body['declined'], isEmpty);
  });
}
