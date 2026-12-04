import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/dates.dart';

void main() {
  test('data por extenso em português', () {
    expect(longDatePt(DateTime(2026, 12, 1)), 'terça-feira, 1 de dezembro');
    expect(longDatePt(DateTime(2026, 3, 8)), 'domingo, 8 de março');
  });

  test('primeiro nome para a saudação', () {
    expect(firstName('Ana Souza'), 'Ana');
    expect(firstName('  Bia  '), 'Bia');
    expect(firstName(''), '');
  });

  test('nome curto do dia para leitor de tela', () {
    expect(weekdayShortPt('2026-11-30'), 'segunda');
    expect(weekdayShortPt('2026-12-05'), 'sábado');
  });
}
