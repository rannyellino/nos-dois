import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nos_dois/core/theme.dart';

/// Razão de contraste WCAG 2.x entre duas cores opacas.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final entry in {'claro': AppTheme.light(), 'escuro': AppTheme.dark()}.entries) {
    final s = entry.value.colorScheme;
    // Cada par de texto sobre o fundo em que ele aparece no app.
    final pairs = <String, (Color, Color)>{
      'onSurface/surface': (s.onSurface, s.surface),
      'onSurface/surfaceContainerLow': (s.onSurface, s.surfaceContainerLow),
      'onSurface/surfaceContainerLowest': (s.onSurface, s.surfaceContainerLowest),
      'onSurface/surfaceContainerHigh': (s.onSurface, s.surfaceContainerHigh),
      'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
      'onSurfaceVariant/surfaceContainerLow': (s.onSurfaceVariant, s.surfaceContainerLow),
      'onSurfaceVariant/surfaceContainerLowest': (s.onSurfaceVariant, s.surfaceContainerLowest),
      'onSurfaceVariant/surfaceContainerHigh (dia da semana)': (s.onSurfaceVariant, s.surfaceContainerHigh),
      'onPrimary/primary': (s.onPrimary, s.primary),
      'onPrimaryContainer/primaryContainer': (s.onPrimaryContainer, s.primaryContainer),
      'onSurface/primaryContainer (chip selecionado)': (s.onSurface, s.primaryContainer),
      'onSecondary/secondary': (s.onSecondary, s.secondary),
      'onSecondaryContainer/secondaryContainer': (s.onSecondaryContainer, s.secondaryContainer),
      'primary/surface (botão de texto)': (s.primary, s.surface),
      'secondary/surface': (s.secondary, s.surface),
      'error/surface': (s.error, s.surface),
      'error/surfaceContainerLowest (erro no campo)': (s.error, s.surfaceContainerLowest),
      'onError/error': (s.onError, s.error),
      'onErrorContainer/errorContainer': (s.onErrorContainer, s.errorContainer),
      'onInverseSurface/inverseSurface (aviso)': (s.onInverseSurface, s.inverseSurface),
    };
    group('tema ${entry.key}', () {
      for (final p in pairs.entries) {
        test('${p.key} >= 4,5:1', () {
          final ratio = contrast(p.value.$1, p.value.$2);
          expect(ratio, greaterThanOrEqualTo(4.5), reason: '${p.key} = ${ratio.toStringAsFixed(2)}');
        });
      }
      test('borda dos campos >= 3:1 (elemento que não é texto)', () {
        expect(contrast(s.outline, s.surfaceContainerLowest), greaterThanOrEqualTo(3));
        expect(contrast(s.outline, s.surface), greaterThanOrEqualTo(3));
      });
      test('títulos na serifada (Gelasio) e corpo na sans (Selawik)', () {
        final t = entry.value.textTheme;
        expect(t.displaySmall?.fontFamily, AppTokens.fontDisplay);
        expect(t.headlineMedium?.fontFamily, AppTokens.fontDisplay);
        expect(t.bodyLarge?.fontFamily, AppTokens.fontText);
      });
    });
  }
}
