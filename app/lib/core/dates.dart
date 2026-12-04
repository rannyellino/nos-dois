/// Data local do aparelho no formato que o backend usa para o "dia" (YYYY-MM-DD).
String localDateKey([DateTime? now]) {
  final d = (now ?? DateTime.now()).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

// Tabela própria em vez do pacote intl: só precisamos de dia da semana e mês em português.
const _weekdays = ['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'];
const _months = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

/// "terça-feira, 1 de dezembro".
String longDatePt(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day} de ${_months[d.month - 1]}';

/// Nome curto do dia para leitor de tela ("segunda", "sábado"), a partir de "YYYY-MM-DD".
String weekdayShortPt(String dateKey) {
  final name = _weekdays[DateTime.parse(dateKey).weekday - 1];
  return name.split('-').first;
}

/// Primeiro nome para a saudação; vazio quando não há nome.
String firstName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.first;
}
