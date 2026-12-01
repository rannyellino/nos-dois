import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';

import 'core/theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/couple/couple_screen.dart';
import 'features/home/home_screen.dart';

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
      home: _Gate(pb: pb),
    );
  }
}

/// Decide a tela pelo estado da sessão: sem login -> entrar; sem casal -> criar/entrar no casal; senão o app.
class _Gate extends StatelessWidget {
  const _Gate({required this.pb});

  final PocketBase pb;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthStoreEvent>(
      stream: pb.authStore.onChange,
      builder: (context, _) {
        final record = pb.authStore.record;
        if (!pb.authStore.isValid || record == null) return AuthScreen(pb: pb);
        if (record.getStringValue('couple').isEmpty) return CoupleScreen(pb: pb);
        return HomeScreen(pb: pb);
      },
    );
  }
}
