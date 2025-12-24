import 'package:flutter/material.dart';
import '../../data/repositories/favorite_repository.dart';
import '../../data/repositories/host_repository.dart';
import '../../data/models/host_model.dart';

class FavoriteProvider with ChangeNotifier {
  final FavoriteRepository _favoriteRepository = FavoriteRepository();
  final HostRepository _hostRepository = HostRepository();

  List<String> _favoriteIds = [];
  List<HostModel> _favoriteHosts = [];
  bool _isLoading = false;
  String? _error;

  List<String> get favoriteIds => _favoriteIds;
  List<HostModel> get favoriteHosts => _favoriteHosts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar favoritos del usuario
  Future<void> loadFavorites(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favoriteIds = await _favoriteRepository.getUserFavorites(userId);
      
      // Cargar datos completos de los hosts favoritos
      _favoriteHosts = [];
      for (final hostId in _favoriteIds) {
        final host = await _hostRepository.getHostById(hostId);
        if (host != null) {
          _favoriteHosts.add(host);
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Agregar a favoritos
  Future<void> addFavorite({
    required String userId,
    required String hostId,
  }) async {
    try {
      await _favoriteRepository.addFavorite(
        userId: userId,
        hostId: hostId,
      );

      if (!_favoriteIds.contains(hostId)) {
        _favoriteIds.add(hostId);
        final host = await _hostRepository.getHostById(hostId);
        if (host != null) {
          _favoriteHosts.add(host);
        }
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Error al agregar a favoritos: $e');
    }
  }

  // Eliminar de favoritos
  Future<void> removeFavorite({
    required String userId,
    required String hostId,
  }) async {
    try {
      await _favoriteRepository.removeFavorite(
        userId: userId,
        hostId: hostId,
      );

      _favoriteIds.remove(hostId);
      _favoriteHosts.removeWhere((host) => host.id == hostId);
      notifyListeners();
    } catch (e) {
      throw Exception('Error al eliminar de favoritos: $e');
    }
  }

  // Verificar si está en favoritos
  Future<bool> isFavorite({
    required String userId,
    required String hostId,
  }) async {
    return await _favoriteRepository.isFavorite(
      userId: userId,
      hostId: hostId,
    );
  }

  // Verificar si está en favoritos (local)
  bool isFavoriteLocal(String hostId) {
    return _favoriteIds.contains(hostId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

