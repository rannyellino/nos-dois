import 'package:material_ui/material_ui.dart';

import 'brand_mark.dart';
import 'theme.dart';

/// Símbolo + "Nós Dois" na barra de cima, lidos juntos como "Nós Dois".
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      header: true,
      label: 'Nós Dois',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(size: 32),
          const SizedBox(width: 10),
          Text('Nós Dois', style: theme.textTheme.titleLarge?.copyWith(fontFamily: AppTokens.fontDisplay, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }
}
