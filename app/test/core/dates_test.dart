import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/dates.dart';

void main() {
  test('localDateKey formata com zero à esquerda', () {
    expect(localDateKey(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
  });
}
