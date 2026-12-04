import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import 'rhythm_service.dart';

const _weekLetters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

/// "O ritmo de vocês": diamantes, dias seguidos e a semana de segunda a domingo.
class RhythmCard extends StatelessWidget {
  const RhythmCard({super.key, required this.rhythm});

  final Rhythm rhythm;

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
            Semantics(header: true, container: true, child: Text('O ritmo de vocês', style: theme.textTheme.titleLarge)),
            const SizedBox(height: 14),
            // Wrap: em tela estreita ou com fonte grande, os dias seguidos descem para a linha de baixo.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                _Diamonds(count: rhythm.diamonds),
                _Streak(days: rhythm.streak),
              ],
            ),
            if (rhythm.isNew) ...[
              const SizedBox(height: 12),
              Text(
                'Concluam a primeira atividade para começar a juntar diamantes.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            if (rhythm.week.length == 7) ...[
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++) _DayDot(day: rhythm.week[i], letter: _weekLetters[i]),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Diamonds extends StatelessWidget {
  const _Diamonds({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: '$count diamantes',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.diamond_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text('$count', style: theme.textTheme.headlineMedium),
          const SizedBox(width: 6),
          Text('diamantes', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = days == 1 ? '1 dia seguido' : '$days dias seguidos';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(Icons.local_fire_department_outlined, size: 18, color: scheme.onSecondaryContainer)),
          const SizedBox(width: 6),
          Text(text, style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSecondaryContainer)),
        ],
      ),
    );
  }
}

/// Um dia da semana: letra em cima e círculo com o dia do mês (✓ quando concluído). Não é tocável.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.day, required this.letter});

  final RhythmDay day;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = day.done ? 'concluída' : 'não concluída';
    final label = '${weekdayShortPt(day.date)}, ${day.day}${day.today ? ', hoje' : ''}: $status';
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Column(
        children: [
          Text(letter, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Container(
            key: ValueKey('day-${day.date}${day.done ? '-done' : ''}'),
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: day.done ? scheme.primary : scheme.surfaceContainerHigh,
              border: day.today ? Border.all(color: scheme.secondary, width: 2) : null,
            ),
            child: day.done
                ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
                : Text('${day.day}', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
