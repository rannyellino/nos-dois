import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'auth_service.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.signIn(email: _email.text, password: _password.text);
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
          Text('Que bom te ver', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text(
            'Entre com o e-mail e a senha da sua conta.',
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
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 16),
                  PasswordField(controller: _password, autofillHint: AutofillHints.password, onSubmitted: _submit),
                ],
              ),
            ),
          ),
          FormMessage(_error),
          const SizedBox(height: 24),
          BusyButton(label: 'Entrar', busy: _busy, onPressed: _submit),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(builder: (_) => SignUpScreen(auth: widget.auth)),
                    ),
            child: const Text('Ainda não tenho conta'),
          ),
        ],
      ),
    );
  }
}
