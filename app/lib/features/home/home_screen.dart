import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../couple/couple_service.dart';
import '../photos/photos_screen.dart';
import '../rhythm/rhythm_service.dart';
import '../today/today_screen.dart';
import '../today/today_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.pb});

  final PocketBase pb;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Hoje' : 'Nossas fotos'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: widget.pb.authStore.clear,
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            TodayScreen(
              today: TodayService(widget.pb),
              rhythm: RhythmService(widget.pb),
              userName: widget.pb.authStore.record?.getStringValue('name') ?? '',
              inviteCode: CoupleService(widget.pb).inviteCode,
            ),
            PhotosScreen(pb: widget.pb),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Hoje'),
          NavigationDestination(icon: Icon(Icons.photo_outlined), selectedIcon: Icon(Icons.photo), label: 'Fotos'),
        ],
      ),
    );
  }
}
