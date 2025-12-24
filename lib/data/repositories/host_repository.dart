import '../../core/supabase_config.dart';
import '../models/host_model.dart';

class HostRepository {
  final _hosts = SupabaseConfig.hosts;

  // Crear perfil de host
  Future<HostModel> createHost({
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
    try {
      final hostData = {
        'user_id': userId,
        'name': name,
        'age': age,
        'city': city,
        'description': description,
        'price_per_hour': pricePerHour,
        'services': services,
        'avatar_url': avatarUrl,
        'photos': photos ?? [],
        'is_active': true,
        'rating': 0.0,
        'review_count': 0,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _hosts.insert(hostData).select().single();

      return HostModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear perfil de host: $e');
    }
  }

  // Obtener todos los hosts activos
  Future<List<HostModel>> getAllHosts() async {
    try {
      final response = await _hosts
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((host) => HostModel.fromJson(host))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener hosts: $e');
    }
  }

  // Obtener host por ID
  Future<HostModel?> getHostById(String hostId) async {
    try {
      final response = await _hosts.select().eq('id', hostId).single();

      return HostModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // Obtener host por user ID
  Future<HostModel?> getHostByUserId(String userId) async {
    try {
      final response = await _hosts.select().eq('user_id', userId).single();

      return HostModel.fromJson(response);
    } catch (e) {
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
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (age != null) updates['age'] = age;
      if (city != null) updates['city'] = city;
      if (description != null) updates['description'] = description;
      if (pricePerHour != null) updates['price_per_hour'] = pricePerHour;
      if (services != null) updates['services'] = services;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (photos != null) updates['photos'] = photos;
      if (isActive != null) updates['is_active'] = isActive;

      await _hosts.update(updates).eq('id', hostId);
    } catch (e) {
      throw Exception('Error al actualizar host: $e');
    }
  }

  // Buscar hosts por ciudad
  Future<List<HostModel>> searchHostsByCity(String city) async {
    try {
      final response = await _hosts
          .select()
          .eq('is_active', true)
          .ilike('city', '%$city%')
          .order('rating', ascending: false);

      return (response as List)
          .map((host) => HostModel.fromJson(host))
          .toList();
    } catch (e) {
      throw Exception('Error al buscar hosts: $e');
    }
  }

  // Buscar hosts por rango de precio
  Future<List<HostModel>> searchHostsByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      final response = await _hosts
          .select()
          .eq('is_active', true)
          .gte('price_per_hour', minPrice)
          .lte('price_per_hour', maxPrice)
          .order('price_per_hour', ascending: true);

      return (response as List)
          .map((host) => HostModel.fromJson(host))
          .toList();
    } catch (e) {
      throw Exception('Error al buscar hosts: $e');
    }
  }

  // Obtener hosts mejor calificados
  Future<List<HostModel>> getTopRatedHosts({int limit = 10}) async {
    try {
      final response = await _hosts
          .select()
          .eq('is_active', true)
          .order('rating', ascending: false)
          .limit(limit);

      return (response as List)
          .map((host) => HostModel.fromJson(host))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener hosts mejor calificados: $e');
    }
  }

  // Actualizar rating y review_count del host
  Future<void> updateHostRating({
    required String hostId,
    required double rating,
    required int reviewCount,
  }) async {
    try {
      await _hosts.update({
        'rating': rating,
        'review_count': reviewCount,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', hostId);
    } catch (e) {
      throw Exception('Error al actualizar rating del host: $e');
    }
  }
}

