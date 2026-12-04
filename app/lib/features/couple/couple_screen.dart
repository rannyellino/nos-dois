import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';
import '../../core/notice.dart';
import '../auth/auth_widgets.dart';
import 'couple_service.dart';

/// "O espaço de vocês": criar o espaço (e receber o código) ou entrar com o código do par. Obrigatório antes do
/// início, porque as sugestões dependem dos dois.
class CoupleScreen extends StatefulWidget {
  const CoupleScreen({super.key, required this.service, required this.onCreated, required this.onSignOut});

  final CoupleService service;

  /// Recebe o código assim que o espaço é criado, antes de a sessão recarregar e a tela trocar.
  final void Function(String code) onCreated;
  final VoidCallback onSignOut;

  @override
  State<CoupleScreen> createState() => _CoupleScreenState();
}

class _CoupleScreenState extends State<CoupleScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() => _run(() async {
        final code = await widget.service.create();
        widget.onCreated(code);
        await widget.service.refreshSession();
      });

  Future<void> _join() async {
    final code = _code.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'O código tem 6 letras e números.');
      return;
    }
    // Guardado antes: ao entrar, a sessão recarrega e esta tela sai, mas o aviso aparece na tela seguinte.
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await widget.service.join(code);
      showNoticeOn(messenger, 'Vocês estão conectados.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [TextButton(onPressed: _busy ? null : widget.onSignOut, child: const Text('Sair'))],
      ),
      body: AuthBody(
        children: [
          Semantics(
            header: true,
            container: true,
            child: Text('O espaço de vocês', style: theme.textTheme.displaySmall),
          ),
          const SizedBox(height: 10),
          Text(
            'Um de vocês cria o espaço e manda o código. O outro entra com ele.',
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          _Option(
            title: 'Criar espaço',
            text: 'Você recebe um código de 6 letras e números para mandar ao seu par.',
            child: FilledButton(onPressed: _busy ? null : _create, child: const Text('Criar espaço')),
          ),
          const SizedBox(height: 16),
          _Option(
            title: 'Entrar com código',
            text: 'Seu par já criou o espaço? Digite o código que recebeu.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _code,
                  decoration: const InputDecoration(labelText: 'Código do seu par', counterText: ''),
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [UpperCaseText()],
                  maxLength: 6,
                  autocorrect: false,
                  onSubmitted: (_) => _join(),
                ),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _busy ? null : _join, child: const Text('Entrar')),
              ],
            ),
          ),
          FormMessage(_error),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.title, required this.text, required this.child});

  final String title;
  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, container: true, child: Text(title, style: theme.textTheme.titleLarge)),
            const SizedBox(height: 6),
            Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Mostra o código em maiúsculas enquanto a pessoa digita (o servidor aceita os dois).
class UpperCaseText extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
