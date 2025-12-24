import 'package:flutter/material.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/models/review_model.dart';

class ReviewProvider with ChangeNotifier {
  final ReviewRepository _reviewRepository = ReviewRepository();

  List<ReviewModel> _hostReviews = [];
  bool _isLoading = false;
  String? _error;

  List<ReviewModel> get hostReviews => _hostReviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar reseñas de un host
  Future<void> loadHostReviews(String hostId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _hostReviews = await _reviewRepository.getHostReviews(hostId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear reseña
  Future<ReviewModel> createReview({
    required String bookingId,
    required String clientId,
    required String hostId,
    required int rating,
    String? comment,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final review = await _reviewRepository.createReview(
        bookingId: bookingId,
        clientId: clientId,
        hostId: hostId,
        rating: rating,
        comment: comment,
      );

      // Recargar las reseñas del host para asegurar que se muestren todas
      await loadHostReviews(hostId);

      _isLoading = false;
      notifyListeners();
      return review;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Verificar si ya existe reseña para una reserva
  Future<bool> hasReviewForBooking(String bookingId) async {
    try {
      return await _reviewRepository.hasReviewForBooking(bookingId);
    } catch (e) {
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

