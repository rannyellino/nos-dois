import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/brand_title.dart';
import '../../core/notice.dart';
import '../couple/couple_service.dart';
import '../couple/invite_dialog.dart';
import '../photos/photos_screen.dart';
import '../profile/about_you_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/profile_service.dart';
import '../rhythm/rhythm_service.dart';
import '../today/today_screen.dart';
import '../today/today_service.dart';

/// Início de quem já tem casal: monta as três abas com os serviços reais.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.pb, this.inviteOnStart, this.onInviteShown});

  final PocketBase pb;
  final String? inviteOnStart;
  final VoidCallback? onInviteShown;

  @override
  Widget build(BuildContext context) {
    final profile = ProfileService(pb);
    return HomeShell(
      couple: CoupleService(pb),
      inviteOnStart: inviteOnStart,
      onInviteShown: onInviteShown,
      pages: [
        TodayScreen(
          today: TodayService(pb),
          rhythm: RhythmService(pb),
          userName: pb.authStore.record?.getStringValue('name') ?? '',
        ),
        PhotosScreen(pb: pb),
        ProfileScreen(
          load: profile.loadSummary,
          onEdit: (context) async {
            final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
              builder: (_) => AboutYouScreen(
                service: profile,
                initialName: '',
                initial: pb.authStore.record,
                onSignOut: pb.authStore.clear,
              ),
            ));
            return saved == true;
          },
          onSignOut: pb.authStore.clear,
        ),
      ],
    );
  }
}

/// Moldura do app: barra com a marca (e "Convidar" enquanto o par não entrou) e abas Hoje, Fotos e Perfil.
/// [IndexedStack] mantém o que cada aba já carregou.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.couple,
    required this.pages,
    this.inviteOnStart,
    this.onInviteShown,
  });

  final CoupleService couple;

  /// Hoje, Fotos e Perfil, nessa ordem.
  final List<Widget> pages;

  /// Código de um espaço recém-criado: abre o convite assim que a tela aparece.
  final String? inviteOnStart;
  final VoidCallback? onInviteShown;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  /// Pessoas no casal; nulo enquanto carrega (sem "Convidar" até saber).
  int? _members;
  Future<void> Function()? _stopWatching;

  @override
  void initState() {
    super.initState();
    _loadMembers();
    final code = widget.inviteOnStart;
    if (code != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onInviteShown?.call();
        showInviteDialog(context, code);
      });
    }
  }

  @override
  void dispose() {
    _stopWatching?.call();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    try {
      final count = await widget.couple.memberCount();
      if (!mounted) return;
      setState(() => _members = count);
      if (count < 2) _stopWatching = await widget.couple.watchPartnerJoined(_partnerJoined);
    } catch (_) {
      // Sem rede: fica sem "Convidar" até a próxima abertura; o resto do app segue normal.
    }
  }

  Future<void> _partnerJoined() async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _members = 2);
    showNoticeOn(messenger, 'Vocês estão conectados.');
    try {
      await widget.couple.refreshSession();
    } catch (_) {
      // A sessão recarrega na próxima abertura.
    }
  }

  Future<void> _invite() async {
    try {
      final code = await widget.couple.inviteCode();
      if (mounted) await showInviteDialog(context, code);
    } catch (_) {
      if (mounted) showNotice(context, 'Não deu para pegar o código. Confira a internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: const BrandTitle(),
        actions: [
          if (_members == 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(48, 40)),
                onPressed: _invite,
                child: const Text('Convidar'),
              ),
            ),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: _tab, children: widget.pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Hoje'),
          NavigationDestination(
              icon: Icon(Icons.photo_library_outlined), selectedIcon: Icon(Icons.photo_library), label: 'Fotos'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
