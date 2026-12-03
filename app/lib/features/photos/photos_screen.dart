import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/config.dart';
import '../../core/errors.dart';
import 'photo_service.dart';

/// Mural de fotos do casal, paginado (carrega a próxima página ao chegar no fim).
class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key, required this.pb});

  final PocketBase pb;

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> {
  late final _service = PhotoService(widget.pb);
  final _items = <RecordModel>[];
  String _token = '';
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _uploading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final next = await _service.page(_page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _items.addAll(next.items);
        _hasMore = next.hasMore;
        _token = next.fileToken;
      });
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add(ImageSource source) async {
    final file = await _service.pick(source);
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      await _service.upload(file);
      await _refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _chooseSource() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tirar foto'),
              onTap: () {
                Navigator.pop(context);
                _add(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(context);
                _add(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploading ? null : _chooseSource,
        icon: _uploading
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.add_a_photo),
        label: Text(_uploading ? 'Enviando…' : 'Nova foto'),
        tooltip: 'Até ${AppConfig.maxPhotosPerDay} fotos por dia',
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_items.isEmpty && _loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Text(
            _error ?? 'Nenhuma foto ainda. Que tal registrar o momento de hoje?',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) _loadMore();
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final photo = _items[i];
          final caption = photo.getStringValue('caption');
          return Semantics(
            image: true,
            label: caption.isEmpty ? 'Foto do casal' : caption,
            child: Image.network(
              _service.thumbUrl(photo, _token).toString(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const Center(child: Icon(Icons.broken_image_outlined)),
            ),
          );
        },
      ),
    );
  }
}
