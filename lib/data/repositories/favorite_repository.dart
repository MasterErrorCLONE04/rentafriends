import '../../core/supabase_config.dart';
import '../../config/app_constants.dart';

class FavoriteRepository {
  final _favorites = SupabaseConfig.favorites;

  // Agregar a favoritos
  Future<void> addFavorite({
    required String userId,
    required String hostId,
  }) async {
    try {
      await _favorites.insert({
        'user_id': userId,
        'host_id': hostId,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Si ya existe, no hacer nada (unique constraint)
      if (e.toString().contains('duplicate') || 
          e.toString().contains('unique')) {
        return;
      }
      throw Exception('Error al agregar a favoritos: $e');
    }
  }

  // Eliminar de favoritos
  Future<void> removeFavorite({
    required String userId,
    required String hostId,
  }) async {
    try {
      await _favorites
          .delete()
          .eq('user_id', userId)
          .eq('host_id', hostId);
    } catch (e) {
      throw Exception('Error al eliminar de favoritos: $e');
    }
  }

  // Verificar si está en favoritos
  Future<bool> isFavorite({
    required String userId,
    required String hostId,
  }) async {
    try {
      final response = await _favorites
          .select()
          .eq('user_id', userId)
          .eq('host_id', hostId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }

  // Obtener todos los favoritos del usuario
  Future<List<String>> getUserFavorites(String userId) async {
    try {
      final response = await _favorites
          .select('host_id')
          .eq('user_id', userId);

      return (response as List)
          .map((item) => item['host_id'] as String)
          .toList();
    } catch (e) {
      throw Exception('Error al obtener favoritos: $e');
    }
  }
}

