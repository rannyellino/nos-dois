/// Data local do aparelho no formato que o backend usa para o "dia" (YYYY-MM-DD).
String localDateKey([DateTime? now]) {
  final d = (now ?? DateTime.now()).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}
