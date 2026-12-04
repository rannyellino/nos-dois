import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/errors.dart';
import '../rhythm/rhythm_card.dart';
import '../rhythm/rhythm_service.dart';
import 'activity_card.dart';
import 'today_service.dart';

/// Tela "Hoje": data e saudação, atividade do dia, ritmo do casal e conversa do dia, nessa ordem.
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.today,
    required this.rhythm,
    required this.userName,
    required this.inviteCode,
    this.clock = DateTime.now,
  });

  final TodayService today;
  final RhythmService rhythm;
  final String userName;

  /// Código do casal para o aviso de convite enquanto o par não entrou.
  final Future<String> Function() inviteCode;
  final DateTime Function() clock;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late Future<(TodayData, Rhythm)> _future = _load();
  String? _busyId;

  Future<(TodayData, Rhythm)> _load() async {
    final results = await Future.wait([widget.today.fetch(), widget.rhythm.fetch()]);
    return (results[0] as TodayData, results[1] as Rhythm);
  }

  Future<void> _reload() async {
    final next = _load();
    // Bloco com chaves: a seta devolveria o Future e o setState recusa.
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _complete(TodayItem item, {required String notice}) async {
    setState(() => _busyId = item.id);
    try {
      await widget.today.complete(item.id);
      await _reload();
      if (mounted) _snack(notice);
    } catch (e) {
      if (mounted) _snack(friendlyError(e));
    } finally {
      if (mounted) setState(() => _busyId = null);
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
      await widget.today.respond(item.id, text);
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
      child: FutureBuilder<(TodayData, Rhythm)>(
        future: _future,
        builder: (context, snap) {
          final header = _Header(date: widget.clock(), name: firstName(widget.userName));
          if (snap.hasError) {
            return _Body(children: [header, _ErrorBox(text: friendlyError(snap.error!), onRetry: _reload)]);
          }
          if (!snap.hasData) {
            return _Body(children: [header, const _Skeleton()]);
          }
          final (data, rhythm) = snap.data!;
          final activity = data.slot('activity');
          final conversation = data.slot('conversation');
          return _Body(
            children: [
              header,
              if (!data.partnerJoined) ...[_InviteBanner(code: widget.inviteCode), const SizedBox(height: 16)],
              if (activity != null)
                ActivityCard(
                  item: activity,
                  busy: _busyId == activity.id,
                  onComplete: () => _complete(activity, notice: 'Atividade concluída. +10 diamantes!'),
                )
              else
                const _NoActivity(),
              const SizedBox(height: 16),
              RhythmCard(rhythm: rhythm),
              if (conversation != null) ...[
                const SizedBox(height: 16),
                _ConversationCard(
                  item: conversation,
                  busy: _busyId == conversation.id,
                  onDone: () => _complete(conversation, notice: 'Conversa marcada como feita.'),
                  onRespond: () => _respond(conversation),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
        // Sempre rolável para o "puxar para atualizar" funcionar mesmo com pouco conteúdo.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: children,
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.date, required this.name});

  final DateTime date;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            longDatePt(date).toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary, letterSpacing: 1.1),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            container: true,
            child: Text(name.isEmpty ? 'Olá.' : 'Olá, $name.', style: theme.textTheme.headlineLarge),
          ),
        ],
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.item, required this.busy, required this.onDone, required this.onRespond});

  final TodayItem item;
  final bool busy;
  final VoidCallback onDone;
  final VoidCallback onRespond;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CONVERSA DO DIA',
                style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            Semantics(header: true, container: true, child: Text(item.title, style: theme.textTheme.titleLarge)),
            const SizedBox(height: 8),
            Text(item.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(onPressed: onRespond, child: const Text('Registrar')),
                if (item.done)
                  const FilledButton.tonal(onPressed: null, child: Text('Conversa feita'))
                else
                  FilledButton.tonal(onPressed: busy ? null : onDone, child: const Text('Marcar como feita')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoActivity extends StatelessWidget {
  const _NoActivity();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Hoje não tem atividade nova. Amanhã chega outra.',
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
        ),
      ),
    );
  }
}

/// Espaço dos cartões enquanto carrega, para a tela não pular quando os dados chegam.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    Widget block(double h) => Container(
          height: h,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
        );
    return Semantics(
      label: 'Carregando as sugestões de hoje',
      child: Column(children: [block(420), block(170)]),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.text, required this.onRetry});

  final String text;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Tentar de novo')),
        ],
      ),
    );
  }
}

/// Enquanto o par não entrou, mostra o código para convidar (vira o botão "Convidar" na barra de cima depois).
class _InviteBanner extends StatelessWidget {
  const _InviteBanner({required this.code});

  final Future<String> Function() code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<String>(
          future: code(),
          builder: (context, snap) => Text(
            snap.hasData
                ? 'Seu par ainda não entrou. Mande o código ${snap.data} para seu par digitar em "Já tenho um código".'
                : 'Seu par ainda não entrou.',
            style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
          ),
        ),
      ),
    );
  }
}
