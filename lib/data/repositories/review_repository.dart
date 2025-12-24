import '../../core/supabase_config.dart';
import '../models/review_model.dart';
import 'host_repository.dart';

class ReviewRepository {
  final _reviews = SupabaseConfig.reviews;
  final _hostRepository = HostRepository();

  // Crear reseña
  Future<ReviewModel> createReview({
    required String bookingId,
    required String clientId,
    required String hostId,
    required int rating,
    String? comment,
  }) async {
    try {
      // Verificar que no exista ya una reseña para esta reserva
      final existingReview = await _reviews
          .select()
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (existingReview != null) {
        throw Exception('Ya has dejado una reseña para esta reserva');
      }

      final response = await _reviews.insert({
        'booking_id': bookingId,
        'client_id': clientId,
        'host_id': hostId,
        'rating': rating,
        'comment': comment,
      }).select('*, users(name, avatar_url)').single();

      final reviewData = Map<String, dynamic>.from(response);
      if (response['users'] != null) {
        reviewData['client_name'] = response['users']['name'];
        reviewData['client_avatar_url'] = response['users']['avatar_url'];
      }

      // Actualizar el rating del host manualmente (por si el trigger no funciona)
      await _updateHostRating(hostId);

      return ReviewModel.fromJson(reviewData);
    } catch (e) {
      throw Exception('Error al crear reseña: $e');
    }
  }

  // Obtener reseñas de un host
  Future<List<ReviewModel>> getHostReviews(String hostId) async {
    try {
      final response = await _reviews
          .select('*, users(name, avatar_url)')
          .eq('host_id', hostId)
          .order('created_at', ascending: false);

      return (response as List).map((review) {
        final reviewData = Map<String, dynamic>.from(review);
        if (review['users'] != null) {
          reviewData['client_name'] = review['users']['name'];
          reviewData['client_avatar_url'] = review['users']['avatar_url'];
        }
        return ReviewModel.fromJson(reviewData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener reseñas: $e');
    }
  }

  // Verificar si ya existe una reseña para una reserva
  Future<bool> hasReviewForBooking(String bookingId) async {
    try {
      final response = await _reviews
          .select()
          .eq('booking_id', bookingId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  // Obtener reseña por booking ID
  Future<ReviewModel?> getReviewByBookingId(String bookingId) async {
    try {
      final response = await _reviews
          .select('*, users(name, avatar_url)')
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (response == null) return null;

      final reviewData = Map<String, dynamic>.from(response);
      if (response['users'] != null) {
        reviewData['client_name'] = response['users']['name'];
        reviewData['client_avatar_url'] = response['users']['avatar_url'];
      }

      return ReviewModel.fromJson(reviewData);
    } catch (e) {
      return null;
    }
  }

  // Actualizar el rating del host basado en todas sus reseñas
  Future<void> _updateHostRating(String hostId) async {
    try {
      // Obtener todas las reseñas del host
      final reviews = await getHostReviews(hostId);
      
      if (reviews.isEmpty) {
        // Si no hay reseñas, establecer rating en 0
        await _hostRepository.updateHostRating(
          hostId: hostId,
          rating: 0.0,
          reviewCount: 0,
        );
        return;
      }

      // Calcular el promedio de ratings
      final totalRating = reviews.fold<double>(
        0.0,
        (sum, review) => sum + review.rating,
      );
      final averageRating = totalRating / reviews.length;
      final reviewCount = reviews.length;

      // Actualizar el host
      await _hostRepository.updateHostRating(
        hostId: hostId,
        rating: averageRating,
        reviewCount: reviewCount,
      );
    } catch (e) {
      // Si falla, no lanzar error para no interrumpir la creación de la reseña
      print('Error al actualizar rating del host: $e');
    }
  }
}

