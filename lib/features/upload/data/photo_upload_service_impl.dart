import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/local_photo_store.dart';
import '../../../core/storage/storage_providers.dart';
import '../../catalog/domain/face_angle.dart';
import '../../catalog/domain/face_category.dart';
import '../../catalog/domain/face_reference.dart';
import '../domain/photo_upload_service.dart';
import 'image_compressor.dart';

part 'photo_upload_service_impl.g.dart';

/// Default [PhotoUploadService] backed by `image_picker`,
/// `flutter_image_compress`, and [LocalPhotoStore].
class PhotoUploadServiceImpl implements PhotoUploadService {
  PhotoUploadServiceImpl({
    required LocalPhotoStore photoStore,
    ImagePicker? picker,
    ImageCompressor? compressor,
    Uuid? uuid,
  }) : _photoStore = photoStore,
       _picker = picker ?? ImagePicker(),
       _compressor = compressor ?? const ImageCompressor(),
       _uuid = uuid ?? const Uuid();

  final LocalPhotoStore _photoStore;
  final ImagePicker _picker;
  final ImageCompressor _compressor;
  final Uuid _uuid;

  @override
  Future<PickedPhoto?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );
    if (file == null) {
      return null;
    }
    final bytes = await file.readAsBytes();
    final stem = _labelFromFilename(file.name);
    return PickedPhoto(bytes: bytes, suggestedLabel: stem);
  }

  @override
  Future<FaceReference> saveCompressedPhoto({
    required PickedPhoto photo,
    required FaceCategory category,
    required FaceAngle angle,
    required String label,
  }) async {
    final compressed = await _compressor.compress(photo.bytes);
    final id = 'user-${_uuid.v4()}';
    final location = await _photoStore.savePhoto(id: id, bytes: compressed);
    final trimmed = label.trim();
    return FaceReference(
      id: id,
      category: category,
      angle: angle,
      label: trimmed.isEmpty ? 'Mi foto' : trimmed,
      localPath: location,
      isUserUploaded: true,
    );
  }

  String _labelFromFilename(String name) {
    final dotIndex = name.lastIndexOf('.');
    final raw = dotIndex > 0 ? name.substring(0, dotIndex) : name;
    final cleaned = raw.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    return cleaned.isEmpty ? 'Mi foto' : cleaned;
  }
}

@Riverpod(keepAlive: true)
PhotoUploadService photoUploadService(Ref ref) {
  final store = ref.watch(localPhotoStoreProvider);
  return PhotoUploadServiceImpl(photoStore: store);
}
