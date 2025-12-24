import 'package:flutter/material.dart';
import '../../data/models/host_model.dart';
import '../../data/repositories/host_repository.dart';

class HostProvider with ChangeNotifier {
  final HostRepository _hostRepository = HostRepository();
  
  List<HostModel> _hosts = [];
  HostModel? _currentHost;
  bool _isLoading = false;
  String? _error;

  List<HostModel> get hosts => _hosts;
  HostModel? get currentHost => _currentHost;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Crear perfil de host
  Future<void> createHost({
    required String userId,
    required String name,
    required int age,
    required String city,
    required String description,
    required double pricePerHour,
    required List<String> services,
    required String avatarUrl,
    List<String>? photos,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final host = await _hostRepository.createHost(
        userId: userId,
        name: name,
        age: age,
        city: city,
        description: description,
        pricePerHour: pricePerHour,
        services: services,
        avatarUrl: avatarUrl,
        photos: photos,
      );

      _currentHost = host;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Obtener todos los hosts
  Future<void> fetchAllHosts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hosts = await _hostRepository.getAllHosts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener host por ID
  Future<void> fetchHostById(String hostId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentHost = await _hostRepository.getHostById(hostId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener host por user ID
  Future<HostModel?> fetchHostByUserId(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentHost = await _hostRepository.getHostByUserId(userId);
      _isLoading = false;
      notifyListeners();
      return _currentHost;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Actualizar perfil de host
  Future<void> updateHost({
    required String hostId,
    String? name,
    int? age,
    String? city,
    String? description,
    double? pricePerHour,
    List<String>? services,
    String? avatarUrl,
    List<String>? photos,
    bool? isActive,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _hostRepository.updateHost(
        hostId: hostId,
        name: name,
        age: age,
        city: city,
        description: description,
        pricePerHour: pricePerHour,
        services: services,
        avatarUrl: avatarUrl,
        photos: photos,
        isActive: isActive,
      );

      // Actualizar el host actual si es el que se está editando
      if (_currentHost?.id == hostId) {
        await fetchHostById(hostId);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Buscar hosts por ciudad
  Future<void> searchByCity(String city) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hosts = await _hostRepository.searchHostsByCity(city);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener hosts mejor calificados
  Future<void> fetchTopRatedHosts({int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hosts = await _hostRepository.getTopRatedHosts(limit: limit);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

