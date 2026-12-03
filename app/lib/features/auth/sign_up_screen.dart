import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'auth_service.dart';
import 'auth_widgets.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Dado inválido nem sai do aparelho.
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.signUp(name: _name.text, email: _email.text, password: _password.text);
      TextInput.finishAutofillContext();
      if (mounted) backToRoot(context);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: AuthBody(
        children: [
          Text('Criar conta', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            'Cada um tem a sua conta. Depois vocês se ligam por um código.',
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Seu nome'),
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.givenName],
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Conte como podemos te chamar.' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: _password,
                    autofillHint: AutofillHints.newPassword,
                    helperText: 'Pelo menos 8 caracteres.',
                    onSubmitted: _submit,
                  ),
                ],
              ),
            ),
          ),
          FormMessage(_error),
          const SizedBox(height: 24),
          BusyButton(label: 'Criar conta', busy: _busy, onPressed: _submit),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(builder: (_) => SignInScreen(auth: widget.auth)),
                    ),
            child: const Text('Já tenho conta'),
          ),
        ],
      ),
    );
  }
}
