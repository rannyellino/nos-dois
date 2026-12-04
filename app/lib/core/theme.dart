import 'package:material_ui/material_ui.dart';

/// Tokens da marca (paleta do protótipo web: ameixa, coral e creme). Só este arquivo usa as cores cruas; os widgets
/// leem `Theme.of(context).colorScheme`.
abstract final class AppTokens {
  static const radiusCard = 22.0;
  static const radiusField = 14.0;
  static const space = 8.0;

  // Visual do vídeo de referência (ref/): títulos em Georgia e texto em Segoe UI. As duas são da Microsoft e não podem
  // ir no app; Gelasio tem as medidas da Georgia e Selawik é a substituta livre da Segoe UI (ambas OFL).
  static const fontText = 'Selawik';
  static const fontDisplay = 'Gelasio';

  // `ColorScheme` montado à mão porque `fromSeed` recalcula os tons e perde o creme do protótipo.
  // Contraste de cada par de texto/fundo conferido em test/core/theme_test.dart (>= 4,5:1).
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF693C62),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF0E5ED),
    onPrimaryContainer: Color(0xFF50254A),
    secondary: Color(0xFFA64E49),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF5DED8),
    onSecondaryContainer: Color(0xFF6E2A26),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFAF6F1),
    onSurface: Color(0xFF30202E),
    onSurfaceVariant: Color(0xFF6C5967),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFCF9),
    surfaceContainer: Color(0xFFF6F0EA),
    surfaceContainerHigh: Color(0xFFF1E9E4),
    surfaceContainerHighest: Color(0xFFEBE2DD),
    outline: Color(0xFF8A7785),
    outlineVariant: Color(0xFFE9DFDF),
    inverseSurface: Color(0xFF30202E),
    onInverseSurface: Color(0xFFFAF6F1),
    inversePrimary: Color(0xFFE2B8D8),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  // Escuro desenhado à parte (não é o claro invertido): fundo ameixa bem escuro e destaques claros e menos saturados.
  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFE2B8D8),
    onPrimary: Color(0xFF3E1838),
    primaryContainer: Color(0xFF50254A),
    onPrimaryContainer: Color(0xFFF6DDEF),
    secondary: Color(0xFFF2A9A2),
    onSecondary: Color(0xFF4A1612),
    secondaryContainer: Color(0xFF6B2B27),
    onSecondaryContainer: Color(0xFFFFDAD5),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF1D1420),
    onSurface: Color(0xFFF3E9EE),
    onSurfaceVariant: Color(0xFFCDB9C6),
    surfaceContainerLowest: Color(0xFF170F19),
    surfaceContainerLow: Color(0xFF251A28),
    surfaceContainer: Color(0xFF2A1F2D),
    surfaceContainerHigh: Color(0xFF33263A),
    surfaceContainerHighest: Color(0xFF3D2F44),
    outline: Color(0xFF9A8494),
    outlineVariant: Color(0xFF4A3A47),
    inverseSurface: Color(0xFFF3E9EE),
    onInverseSurface: Color(0xFF30202E),
    inversePrimary: Color(0xFF693C62),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );
}

/// Única fonte de cor e tipografia do app.
class AppTheme {
  static ThemeData light() => _build(AppTokens.light);
  static ThemeData dark() => _build(AppTokens.dark);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: AppTokens.fontText);
    final text = _textTheme(base.textTheme);
    const pill = StadiumBorder();
    const buttonText = TextStyle(fontFamily: AppTokens.fontText, fontSize: 16, fontWeight: FontWeight.w700);
    final fieldRadius = BorderRadius.circular(AppTokens.radiusField);

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      // Área de toque mínima de 48 dp em todo botão.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: pill, textStyle: buttonText),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: pill,
          textStyle: buttonText,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: pill, textStyle: buttonText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: fieldRadius),
        enabledBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.outline)),
        focusedBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.error, width: 2)),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      // Avisos curtos numa faixa ameixa escura acima das abas, como no vídeo de referência.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
      ),
    );
  }

  /// Títulos de destaque na serifada da marca; o resto na sans (16 no corpo, entrelinha 1,5).
  static TextTheme _textTheme(TextTheme base) {
    TextStyle? display(TextStyle? s) =>
        s?.copyWith(fontFamily: AppTokens.fontDisplay, fontWeight: FontWeight.w400, letterSpacing: -0.3);
    return base.copyWith(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.5),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
