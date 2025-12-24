import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../config/app_constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isClient => _currentUser?.role == AppConstants.roleClient;
  bool get isHost => _currentUser?.role == AppConstants.roleHost;

  // Inicializar provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Verificar si hay una sesión activa
      final user = await _authService.getCurrentUserData();
      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;
        await _saveUserRole(user.role);
      }
    } catch (e) {
      _currentUser = null;
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registrar cliente
  Future<UserModel> registerClient({
    required String email,
    required String password,
    required String name,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.registerClient(
        email: email,
        password: password,
        name: name,
      );

      // No iniciamos sesión automáticamente después del registro
      _isLoading = false;
      notifyListeners();
      
      return user;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Registrar host
  Future<UserModel> registerHost({
    required String email,
    required String password,
    required String name,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.registerHost(
        email: email,
        password: password,
        name: name,
      );

      // No iniciamos sesión automáticamente después del registro
      _isLoading = false;
      notifyListeners();
      
      return user;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Iniciar sesión
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.signIn(
        email: email,
        password: password,
      );

      _currentUser = user;
      _isAuthenticated = true;
      await _saveUserRole(user.role);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _currentUser = null;
      _isAuthenticated = false;
      await _clearUserRole();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Recuperar contraseña
  Future<void> resetPassword(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Actualizar perfil
  Future<void> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateUserProfile(
        userId: _currentUser!.id,
        name: name,
        avatarUrl: avatarUrl,
      );

      // Actualizar el usuario actual
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Guardar rol del usuario en SharedPreferences
  Future<void> _saveUserRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserRole, role);
    if (_currentUser != null) {
      await prefs.setString(AppConstants.keyUserId, _currentUser!.id);
    }
  }

  // Limpiar rol del usuario
  Future<void> _clearUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyUserRole);
    await prefs.remove(AppConstants.keyUserId);
  }

  // Obtener rol guardado
  Future<String?> getSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyUserRole);
  }
}

