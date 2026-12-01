import 'package:flutter/material.dart';

/// Única fonte de cor do app: widgets usam `Theme.of(context).colorScheme`, nunca cor solta.
class AppTheme {
  static const _seed = Color(0xFFB4436C);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      // Área de toque mínima de 48 dp em todo botão.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }
}
