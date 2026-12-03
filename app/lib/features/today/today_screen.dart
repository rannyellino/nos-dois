import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/errors.dart';
import '../couple/couple_service.dart';
import 'today_service.dart';

const _slotLabels = {
  'activity': 'Atividade do dia',
  'conversation': 'Conversa do dia',
  'entertainment': 'Para assistir/ouvir',
};

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.pb});

  final PocketBase pb;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late final _service = TodayService(widget.pb);
  late Future<TodayData> _future = _service.fetch();

  Future<void> _reload() async {
    final next = _service.fetch();
    setState(() => _future = next);
    await next;
  }

  Future<void> _markDone(TodayItem item) async {
    try {
      await _service.setStatus(item.id, item.done ? 'pending' : 'done');
      await _reload();
    } catch (e) {
      if (mounted) _snack(friendlyError(e));
    }
  }

  Future<void> _respond(TodayItem item) async {
    final controller = TextEditingController();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        // Sobe junto com o teclado para o campo não ficar escondido.
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 5,
              maxLength: 2000,
              decoration: const InputDecoration(labelText: 'Como foi? O que você pensou?'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    try {
      await _service.respond(item.id, text);
      if (mounted) _snack('Guardado para vocês dois.');
    } catch (e) {
      if (mounted) _snack(friendlyError(e));
    }
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<TodayData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _Message(text: friendlyError(snap.error!), onRetry: _reload);
          }
          final data = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!data.partnerJoined) _InviteBanner(pb: widget.pb),
              if (data.items.isEmpty)
                const _Message(text: 'Ainda não há sugestões cadastradas para hoje.'),
              for (final item in data.items) ...[
                _TodayCard(item: item, onDone: () => _markDone(item), onRespond: () => _respond(item)),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.item, required this.onDone, required this.onRespond});

  final TodayItem item;
  final VoidCallback onDone;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_slotLabels[item.slot] ?? '', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(item.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(item.description),
            if (item.durationMin > 0) ...[
              const SizedBox(height: 8),
              Text('Cerca de ${item.durationMin} min', style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onDone,
                  icon: Icon(item.done ? Icons.check_circle : Icons.check_circle_outline),
                  label: Text(item.done ? 'Feito!' : 'Marcar como feito'),
                ),
                OutlinedButton.icon(
                  onPressed: onRespond,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Registrar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Enquanto o parceiro não entrou, mostra o código para convidar.
class _InviteBanner extends StatelessWidget {
  const _InviteBanner({required this.pb});

  final PocketBase pb;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String>(
            future: CoupleService(pb).inviteCode(),
            builder: (context, snap) => Text(
              snap.hasData
                  ? 'Seu par ainda não entrou. Envie o código ${snap.data} para ele(a) entrar em "Já tenho um código".'
                  : 'Seu par ainda não entrou.',
              style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Tentar de novo')),
          ],
        ],
      ),
    );
  }
}
