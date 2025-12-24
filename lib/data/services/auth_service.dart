import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/supabase_config.dart';
import '../../config/app_constants.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth = SupabaseConfig.auth;
  final _users = SupabaseConfig.users;

  // Obtener usuario actual
  User? get currentUser => _auth.currentUser;

  String? get currentUserId => currentUser?.id;

  // Stream de cambios de autenticación
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  // Registrar usuario cliente
  Future<UserModel> registerClient({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Crear usuario en Supabase Auth
      final AuthResponse response = await _auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Error al crear usuario');
      }

      // Crear registro en tabla users
      final userData = {
        'id': response.user!.id,
        'email': email,
        'name': name,
        'role': AppConstants.roleClient,
        'created_at': DateTime.now().toIso8601String(),
      };

      await _users.insert(userData);

      return UserModel.fromJson(userData);
    } catch (e) {
      throw Exception('Error al registrar usuario: $e');
    }
  }

  // Registrar usuario host
  Future<UserModel> registerHost({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Crear usuario en Supabase Auth
      final AuthResponse response = await _auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Error al crear usuario');
      }

      // Crear registro en tabla users
      final userData = {
        'id': response.user!.id,
        'email': email,
        'name': name,
        'role': AppConstants.roleHost,
        'created_at': DateTime.now().toIso8601String(),
      };

      await _users.insert(userData);

      return UserModel.fromJson(userData);
    } catch (e) {
      throw Exception('Error al registrar host: $e');
    }
  }

  // Iniciar sesión
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Error al iniciar sesión');
      }

      // Obtener datos del usuario
      final userData = await _users
          .select()
          .eq('id', response.user!.id)
          .single();

      return UserModel.fromJson(userData);
    } catch (e) {
      throw Exception('Error al iniciar sesión: $e');
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Error al cerrar sesión: $e');
    }
  }

  // Recuperar contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Error al enviar correo de recuperación: $e');
    }
  }

  // Obtener datos del usuario actual
  Future<UserModel?> getCurrentUserData() async {
    try {
      if (currentUserId == null) return null;

      final userData = await _users.select().eq('id', currentUserId!).single();

      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  // Actualizar perfil de usuario
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _users.update(updates).eq('id', userId);
    } catch (e) {
      throw Exception('Error al actualizar perfil: $e');
    }
  }
}
