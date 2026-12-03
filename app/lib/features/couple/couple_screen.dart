import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/errors.dart';
import 'couple_service.dart';

/// Primeiro passo depois do login: criar o casal (e passar o código) ou entrar com o código do parceiro.
class CoupleScreen extends StatefulWidget {
  const CoupleScreen({super.key, required this.pb});

  final PocketBase pb;

  @override
  State<CoupleScreen> createState() => _CoupleScreenState();
}

class _CoupleScreenState extends State<CoupleScreen> {
  late final _service = CoupleService(widget.pb);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vamos juntar vocês dois'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _busy ? null : widget.pb.authStore.clear,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Começar um casal', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Você recebe um código para enviar ao seu par.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : () => _run(_service.create),
              child: const Text('Criar nosso casal'),
            ),
            const SizedBox(height: 40),
            Text('Já tenho um código', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              decoration: const InputDecoration(labelText: 'Código do seu par'),
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              onSubmitted: (_) => _run(() => _service.join(_code.text)),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _busy ? null : () => _run(() => _service.join(_code.text)),
              child: const Text('Entrar no casal'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
