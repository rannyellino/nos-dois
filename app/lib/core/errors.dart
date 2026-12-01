import 'package:pocketbase/pocketbase.dart';

/// Mensagem para a pessoa ver: a do servidor quando existir (já vem em português), senão uma genérica.
String friendlyError(Object error) {
  if (error is ClientException) {
    if (error.statusCode == 0) return 'Sem conexão. Confira a internet e tente de novo.';
    final message = error.response['message'];
    if (message is String && message.isNotEmpty) return message;
  }
  return 'Algo deu errado. Tente de novo.';
}
