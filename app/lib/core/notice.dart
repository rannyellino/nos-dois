import 'package:material_ui/material_ui.dart';

/// Aviso curto de confirmação ("Código copiado."). O visual vem do tema (snackBarTheme) e o leitor de tela anuncia
/// o texto. Troca o aviso anterior em vez de enfileirar.
void showNotice(BuildContext context, String text) => showNoticeOn(ScaffoldMessenger.of(context), text);

/// Mesmo aviso, para quem guardou o messenger antes de uma espera (a tela pode ter sido trocada no meio).
void showNoticeOn(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
