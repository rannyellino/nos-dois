import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/notice.dart';

/// Janela "Convidar sua dupla": o código grande e "Copiar código".
Future<void> showInviteDialog(BuildContext context, String code) => showDialog<void>(
      context: context,
      builder: (dialogContext) => InviteDialog(code: code, messengerContext: context),
    );

class InviteDialog extends StatelessWidget {
  const InviteDialog({super.key, required this.code, required this.messengerContext});

  final String code;

  /// Contexto da tela que abriu a janela: o aviso aparece nela, não atrás da janela.
  final BuildContext messengerContext;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(messengerContext);
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) Navigator.of(context).pop();
    showNoticeOn(messenger, 'Código copiado.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      title: Text('Convidar seu par', style: theme.textTheme.headlineSmall),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Mande este código. Seu par digita em "Entrar com código" e vocês ficam conectados.'),
          const SizedBox(height: 16),
          Semantics(
            container: true,
            label: 'Código ${code.split('').join(' ')}',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
              child: Text(
                code,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  letterSpacing: 6,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fechar')),
        FilledButton(onPressed: () => _copy(context), child: const Text('Copiar código')),
      ],
    );
  }
}
