import 'package:material_ui/material_ui.dart';

/// Moldura de celular para a prévia no navegador: o produto é Android/iOS, e a web serve só para ver e apresentar o
/// visual mobile. Em tela estreita (o próprio celular) a moldura some e o app ocupa a tela.
/// Tema da prévia web: `?tema=claro` ou `?tema=escuro` força o tema para apresentar; sem parâmetro segue o sistema.
ThemeMode previewThemeMode(Uri url) => switch (url.queryParameters['tema']) {
      'claro' => ThemeMode.light,
      'escuro' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const width = 390.0;
  static const height = 844.0;
  static const _minWideScreen = 500.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _minWideScreen) return child;
        final scheme = Theme.of(context).colorScheme;
        final h = (constraints.maxHeight - 32).clamp(480.0, height);
        final media = MediaQuery.of(context);
        return ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: Center(
            child: Container(
              key: const ValueKey('phone-frame'),
              width: width,
              height: h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: scheme.outline, width: 2),
                boxShadow: [BoxShadow(color: scheme.shadow.withValues(alpha: 0.18), blurRadius: 32, offset: const Offset(0, 12))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(38),
                // As telas leem o tamanho da moldura, como num aparelho de 390 dp; recuo de status simulado no topo.
                child: MediaQuery(
                  data: media.copyWith(
                    size: Size(width, h),
                    padding: const EdgeInsets.only(top: 24, bottom: 16),
                    viewPadding: const EdgeInsets.only(top: 24, bottom: 16),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
