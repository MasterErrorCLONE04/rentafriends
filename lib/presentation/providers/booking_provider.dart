import 'package:flutter/material.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/models/booking_model.dart';

class BookingProvider with ChangeNotifier {
  final BookingRepository _bookingRepository = BookingRepository();

  List<BookingModel> _clientBookings = [];
  bool _isLoading = false;
  String? _error;

  List<BookingModel> get clientBookings => _clientBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar reservas del cliente
  Future<void> loadClientBookings(String clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _clientBookings = await _bookingRepository.getClientBookings(clientId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear nueva reserva
  Future<BookingModel> createBooking({
    required String clientId,
    required String hostId,
    required DateTime bookingDate,
    required int hours,
    required double totalPrice,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final booking = await _bookingRepository.createBooking(
        clientId: clientId,
        hostId: hostId,
        bookingDate: bookingDate,
        hours: hours,
        totalPrice: totalPrice,
        notes: notes,
      );

      // Agregar a la lista local
      _clientBookings.insert(0, booking);
      _isLoading = false;
      notifyListeners();

      return booking;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Cancelar reserva
  Future<void> cancelBooking(String bookingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _bookingRepository.cancelBooking(bookingId);

      // Actualizar en la lista local
      final index = _clientBookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _clientBookings[index] = _clientBookings[index].copyWith(
          status: 'cancelled',
        );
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

  // Completar reserva
  Future<void> completeBooking(String bookingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _bookingRepository.completeBooking(bookingId);

      // Actualizar en la lista local
      final index = _clientBookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _clientBookings[index] = _clientBookings[index].copyWith(
          status: 'completed',
        );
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

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

