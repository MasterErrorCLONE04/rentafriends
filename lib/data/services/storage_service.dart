import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../core/supabase_config.dart';
import '../../config/app_constants.dart';

class StorageService {
  final _storage = SupabaseConfig.storage;
  final _picker = ImagePicker();

  // Subir imagen de perfil
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = '${AppConstants.profileImagesBucket}/$fileName';

      await _storage
          .from(AppConstants.profileImagesBucket)
          .upload(path, imageFile);

      final imageUrl = _storage
          .from(AppConstants.profileImagesBucket)
          .getPublicUrl(path);

      return imageUrl;
    } catch (e) {
      throw Exception('Error al subir imagen: $e');
    }
  }

  // Subir foto de host
  Future<String> uploadHostImage({
    required String hostId,
    required File imageFile,
  }) async {
    try {
      final fileName = '$hostId-${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = '${AppConstants.hostImagesBucket}/$fileName';

      await _storage
          .from(AppConstants.hostImagesBucket)
          .upload(path, imageFile);

      final imageUrl = _storage
          .from(AppConstants.hostImagesBucket)
          .getPublicUrl(path);

      return imageUrl;
    } catch (e) {
      throw Exception('Error al subir imagen: $e');
    }
  }

  // Eliminar imagen
  Future<void> deleteImage({
    required String bucket,
    required String path,
  }) async {
    try {
      await _storage.from(bucket).remove([path]);
    } catch (e) {
      throw Exception('Error al eliminar imagen: $e');
    }
  }

  // Seleccionar imagen desde galería
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Error al seleccionar imagen: $e');
    }
  }

  // Tomar foto con cámara
  Future<File?> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Error al tomar foto: $e');
    }
  }

  // Seleccionar múltiples imágenes
  Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      return images.map((image) => File(image.path)).toList();
    } catch (e) {
      throw Exception('Error al seleccionar imágenes: $e');
    }
  }
}
