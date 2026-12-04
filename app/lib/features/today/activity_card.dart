import 'package:material_ui/material_ui.dart';

import 'today_service.dart';

/// Cartão da atividade do dia: foto (ou cabeçalho na cor da marca), título, descrição, duração, recompensa e o
/// botão de concluir. Concluir é definitivo, então o botão concluído fica desativado para os dois.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.item, required this.busy, required this.onComplete});

  final TodayItem item;
  final bool busy;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onCard = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(aspectRatio: 16 / 10, child: _Cover(item: item)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ATIVIDADE DE HOJE',
                  style: theme.textTheme.labelMedium?.copyWith(color: onCard, letterSpacing: 1.2),
                ),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  container: true,
                  child: Text(item.title, style: theme.textTheme.headlineSmall?.copyWith(color: onCard)),
                ),
                const SizedBox(height: 8),
                Text(item.description, style: theme.textTheme.bodyLarge?.copyWith(color: onCard)),
                const SizedBox(height: 14),
                _Facts(durationMin: item.durationMin, color: onCard),
                const SizedBox(height: 18),
                if (item.done)
                  // Desativado, mas legível: mostra uma situação, não uma ação apagada.
                  FilledButton.tonalIcon(
                    onPressed: null,
                    style: FilledButton.styleFrom(
                      disabledBackgroundColor: scheme.secondaryContainer,
                      disabledForegroundColor: scheme.onSecondaryContainer,
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Atividade concluída'),
                  )
                else
                  FilledButton(
                    onPressed: busy ? null : onComplete,
                    child: busy
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Text('Marcar como concluída'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.item});

  final TodayItem item;

  @override
  Widget build(BuildContext context) {
    final url = item.imageUrl;
    if (url == null) return const _ColorHeader();
    return Semantics(
      container: true,
      image: true,
      label: 'Foto da atividade: ${item.title}',
      child: Image.network(
        url,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        // Sem rede ou arquivo removido: mesmo cabeçalho de quando não há foto, sem buraco na tela.
        errorBuilder: (context, error, stack) => const _ColorHeader(),
        frameBuilder: (context, child, frame, sync) =>
            (sync || frame != null) ? child : const _ColorHeader(),
      ),
    );
  }
}

/// No lugar da foto: faixa na cor da marca com um ícone decorativo.
class _ColorHeader extends StatelessWidget {
  const _ColorHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ColoredBox(
        key: const ValueKey('activity-color-header'),
        color: scheme.primary,
        child: Center(child: Icon(Icons.favorite_border, size: 48, color: scheme.onPrimary)),
      ),
    );
  }
}

/// "25 min · +10 diamantes" (sem a duração quando ela não foi cadastrada).
class _Facts extends StatelessWidget {
  const _Facts({required this.durationMin, required this.color});

  final int durationMin;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(color: color);
    Widget fact(IconData icon, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 18, color: color)),
            const SizedBox(width: 6),
            Text(text, style: style),
          ],
        );
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        if (durationMin > 0) fact(Icons.schedule, '$durationMin min'),
        fact(Icons.diamond_outlined, '+10 diamantes'),
      ],
    );
  }
}
