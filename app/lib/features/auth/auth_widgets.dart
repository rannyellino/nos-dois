import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';

/// Coluna centralizada com largura de leitura confortável (celular grande e tablet não esticam o formulário).
class AuthBody extends StatelessWidget {
  const AuthBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

/// Mensagem de erro do formulário, anunciada pelo leitor de tela assim que aparece.
class FormMessage extends StatelessWidget {
  const FormMessage(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(Icons.error_outline, color: scheme.onErrorContainer)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão principal que mostra progresso e fica desativado enquanto a ação roda.
class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.busy, required this.onPressed});

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? Semantics(
              label: 'Aguarde',
              child: const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          : Text(label),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.autofillHint,
    this.helperText,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String autofillHint;
  final String? helperText;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autofillHints: [widget.autofillHint],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: 'Senha',
        helperText: widget.helperText,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Mostrar senha' : 'Esconder senha',
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: (v) =>
          (!AppConfig.testLogin && (v == null || v.length < 8)) ? 'A senha precisa de pelo menos 8 caracteres.' : null,
    );
  }
}

String? validateEmail(String? v) {
  if (AppConfig.testLogin) return null;
  final t = v?.trim() ?? '';
  return (t.isEmpty || !t.contains('@') || t.startsWith('@') || t.endsWith('@')) ? 'Digite um e-mail válido.' : null;
}

/// Depois de entrar, volta para a raiz: quem decide a próxima tela é o app pela sessão.
void backToRoot(BuildContext context) => Navigator.of(context).popUntil((route) => route.isFirst);
