import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/config.dart';

class PhotoPage {
  const PhotoPage({required this.items, required this.hasMore, required this.fileToken});

  final List<RecordModel> items;
  final bool hasMore;

  /// Token curto para ler arquivos protegidos (as fotos nunca têm URL pública).
  final String fileToken;
}

class PhotoService {
  PhotoService(this.pb);

  final PocketBase pb;
  final _picker = ImagePicker();

  Future<PhotoPage> page(int page, {int perPage = 30}) async {
    final result = await pb.collection('photos').getList(page: page, perPage: perPage, sort: '-created');
    final token = await pb.files.getToken();
    return PhotoPage(items: result.items, hasMore: page < result.totalPages, fileToken: token);
  }

  Uri thumbUrl(RecordModel photo, String token) =>
      pb.files.getURL(photo, photo.getStringValue('image'), thumb: '400x0', token: token);

  /// Abre câmera/galeria já redimensionando e comprimindo; null se a pessoa desistiu.
  Future<XFile?> pick(ImageSource source) => _picker.pickImage(
        source: source,
        maxWidth: AppConfig.photoMaxSide,
        maxHeight: AppConfig.photoMaxSide,
        imageQuality: AppConfig.photoQuality,
      );

  Future<void> upload(XFile file, {String caption = ''}) async {
    final bytes = await file.readAsBytes();
    await pb.collection('photos').create(
      body: {'caption': caption},
      files: [http.MultipartFile.fromBytes('image', bytes, filename: file.name)],
    );
  }
}
