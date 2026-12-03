import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/brand_mark.dart';
import '../../core/config.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

/// Página inicial de quem ainda não entrou: marca, o que o app faz e os caminhos para criar conta ou entrar.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.auth, this.showGoogle});

  final AuthService auth;

  /// Só para teste; no app vale [googleSignInAvailable].
  final bool? showGoogle;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with WidgetsBindingObserver {
  bool _waitingGoogle = false;
  String? _error;
  // O Future do Google não termina se a pessoa fechar o navegador; cada tentativa tem um número e só a atual conta.
  int _attempt = 0;
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _resumeTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Voltou do navegador sem resposta: dá alguns segundos para o login chegar e, se não vier, desiste em silêncio.
    if (state == AppLifecycleState.resumed && _waitingGoogle) {
      _resumeTimer?.cancel();
      _resumeTimer = Timer(const Duration(seconds: 5), _cancelGoogle);
    }
  }

  void _cancelGoogle() {
    if (!mounted) return;
    _resumeTimer?.cancel();
    setState(() {
      _attempt++;
      _waitingGoogle = false;
    });
  }

  Future<void> _google() async {
    final attempt = ++_attempt;
    setState(() {
      _waitingGoogle = true;
      _error = null;
    });
    String? error;
    try {
      await widget.auth.signInWithGoogle();
    } on AuthCancelled {
      // Desistiu na tela do Google: sem mensagem.
    } on AuthFailure catch (e) {
      error = e.message;
    }
    if (!mounted || attempt != _attempt) return;
    _resumeTimer?.cancel();
    setState(() {
      _waitingGoogle = false;
      _error = error;
    });
  }

  void _open(Widget screen) {
    setState(() => _error = null);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final showGoogle = widget.showGoogle ?? googleSignInAvailable();

    return Scaffold(
      body: AuthBody(
        children: [
          const SizedBox(height: 24),
          const Align(alignment: Alignment.centerLeft, child: BrandMark(size: 64)),
          const SizedBox(height: 32),
          Semantics(
            header: true,
            child: Text('Nós Dois', style: theme.textTheme.displayMedium?.copyWith(color: scheme.onSurface)),
          ),
          const SizedBox(height: 12),
          Text(
            'Um tempinho de vocês dois todo dia, sem precisar pensar no que fazer.',
            style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 32),
          const _Point(icon: Icons.favorite_border, text: 'Uma ideia por dia, pensada no que vocês dois curtem'),
          const _Point(icon: Icons.chat_bubble_outline, text: 'Perguntas para conversar sem pressa'),
          const _Point(icon: Icons.photo_camera_outlined, text: 'Até 3 fotos por dia no mural do casal'),
          const SizedBox(height: 32),
          if (AppConfig.testLogin) ...[
            Text(
              'Modo de teste: qualquer e-mail e senha entram.',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(color: scheme.secondary),
            ),
            const SizedBox(height: 12),
          ],
          if (_waitingGoogle)
            _WaitingGoogle(onCancel: _cancelGoogle)
          else ...[
            FilledButton(
              onPressed: () => _open(SignUpScreen(auth: widget.auth)),
              child: const Text('Criar conta com e-mail'),
            ),
            if (showGoogle) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _google, child: const Text('Continuar com Google')),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _open(SignInScreen(auth: widget.auth)),
              child: const Text('Já tenho conta'),
            ),
          ],
          FormMessage(_error),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          // Ícone decorativo: o texto ao lado já diz tudo.
          ExcludeSemantics(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 22, color: scheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

class _WaitingGoogle extends StatelessWidget {
  const _WaitingGoogle({required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                'Termine de entrar no Google. Quando acabar, o app continua sozinho.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: onCancel, child: const Text('Cancelar')),
          ],
        ),
      ),
    );
  }
}
