import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';
import '../../core/notice.dart';
import 'profile_service.dart';

/// Aba Perfil: o "Sobre você", o casal, "Editar" e, no fim, a conta ("Sair").
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.load, required this.onEdit, required this.onSignOut});

  final Future<ProfileSummary> Function() load;

  /// Abre a edição; devolve true se salvou.
  final Future<bool> Function(BuildContext context) onEdit;
  final VoidCallback onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<ProfileSummary> _future = widget.load();

  void _reload() {
    final next = widget.load();
    setState(() {
      _future = next;
    });
  }

  Future<void> _edit() async {
    final saved = await widget.onEdit(context);
    if (!saved || !mounted) return;
    _reload();
    showNotice(context, 'Perfil atualizado.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<ProfileSummary>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return ListView(padding: const EdgeInsets.all(24), children: [
            Text(friendlyError(snap.error!), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _reload, child: const Text('Tentar de novo')),
          ]);
        }
        final p = snap.data;
        if (p == null) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Semantics(header: true, container: true, child: Text(p.name, style: theme.textTheme.headlineLarge)),
            const SizedBox(height: 20),
            _Section(title: 'Sobre você', rows: [
              ('Interesses', p.interests.isEmpty ? notInformed : p.interests.join(', ')),
              ('Juntos desde', p.togetherSince),
              ('Filhos', p.children),
              ('Onde mora', p.location),
              ('Profissão', p.profession),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'Vocês dois', rows: [
              ('Seu par', p.partner),
              ('Casal junto desde', p.coupleSince),
            ]),
            const SizedBox(height: 20),
            FilledButton.tonal(onPressed: _edit, child: const Text('Editar')),
            const SizedBox(height: 40),
            // Espaço "Conta": desligar o vínculo e excluir a conta entram aqui (desligar-vinculo-e-excluir-conta).
            Semantics(
              header: true,
              container: true,
              child: Text('Conta', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: widget.onSignOut, child: const Text('Sair')),
            ),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, container: true, child: Text(title, style: theme.textTheme.titleLarge)),
            const SizedBox(height: 8),
            for (final (label, value) in rows)
              Semantics(
                container: true,
                label: '$label: $value',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      Text(value, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
