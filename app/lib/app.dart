import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import 'core/phone_frame.dart';
import 'core/theme.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/welcome_screen.dart';
import 'features/couple/couple_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/about_you_screen.dart';
import 'features/profile/profile_service.dart';

class NosDoisApp extends StatelessWidget {
  const NosDoisApp({super.key, required this.pb});

  final PocketBase pb;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nós Dois',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: kIsWeb ? previewThemeMode(Uri.base) : ThemeMode.system,
      // No navegador o app é só prévia do visual mobile: aparece numa moldura de celular.
      builder: kIsWeb ? (context, child) => PhoneFrame(child: child!) : null,
      home: _Gate(pb: pb),
    );
  }
}

/// Troca a tela da raiz sozinho quando a sessão muda (entrar, completar o perfil, formar o casal, sair).
class _Gate extends StatelessWidget {
  const _Gate({required this.pb});

  final PocketBase pb;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthStoreEvent>(
      stream: pb.authStore.onChange,
      builder: (context, _) {
        final user = pb.authStore.record;
        return switch (nextStep(signedIn: pb.authStore.isValid, user: user)) {
          AppStep.welcome => WelcomeScreen(auth: AuthService(pb)),
          AppStep.aboutYou => AboutYouScreen(
              key: ValueKey(user!.id),
              service: ProfileService(pb),
              initialName: user.getStringValue('name'),
              onSignOut: pb.authStore.clear,
            ),
          AppStep.couple => CoupleScreen(pb: pb),
          AppStep.home => HomeScreen(pb: pb),
        };
      },
    );
  }
}
