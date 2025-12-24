import '../../core/supabase_config.dart';
import '../models/booking_model.dart';
import 'chat_repository.dart';

class BookingRepository {
  final _bookings = SupabaseConfig.bookings;

  // Crear nueva reserva
  Future<BookingModel> createBooking({
    required String clientId,
    required String hostId,
    required DateTime bookingDate,
    required int hours,
    required double totalPrice,
    String? notes,
  }) async {
    try {
      final bookingData = {
        'client_id': clientId,
        'host_id': hostId,
        'booking_date': bookingDate.toIso8601String(),
        'hours': hours,
        'total_price': totalPrice,
        'status': 'pending',
        'notes': notes,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _bookings.insert(bookingData).select().single();

      return BookingModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear reserva: $e');
    }
  }

  // Obtener reservas del cliente
  Future<List<BookingModel>> getClientBookings(String clientId) async {
    try {
      final response = await _bookings
          .select('*, hosts(name, avatar_url)')
          .eq('client_id', clientId)
          .order('booking_date', ascending: false);

      return (response as List).map((booking) {
        final bookingData = Map<String, dynamic>.from(booking);
        if (booking['hosts'] != null) {
          bookingData['host_name'] = booking['hosts']['name'];
          bookingData['host_avatar_url'] = booking['hosts']['avatar_url'];
        }
        return BookingModel.fromJson(bookingData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener reservas del cliente: $e');
    }
  }

  // Obtener solicitudes del host
  Future<List<BookingModel>> getHostBookings(String hostId) async {
    try {
      final response = await _bookings
          .select('*, users(name, avatar_url)')
          .eq('host_id', hostId)
          .order('created_at', ascending: false);

      return (response as List).map((booking) {
        final bookingData = Map<String, dynamic>.from(booking);
        if (booking['users'] != null) {
          bookingData['client_name'] = booking['users']['name'];
          bookingData['client_avatar_url'] = booking['users']['avatar_url'] ?? null;
        }
        return BookingModel.fromJson(bookingData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener solicitudes del host: $e');
    }
  }

  // Actualizar estado de reserva
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    try {
      await _bookings.update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', bookingId);

      // Si se acepta la reserva, crear/activar el chat automáticamente
      if (status == 'accepted') {
        try {
          final booking = await getBookingById(bookingId);
          if (booking != null) {
            final chatRepository = ChatRepository();
            await chatRepository.createOrGetChat(
              clientId: booking.clientId,
              hostId: booking.hostId,
              bookingId: bookingId,
            );
          }
        } catch (e) {
          // No fallar si no se puede crear el chat, solo loguear
          print('Error al crear chat después de aceptar reserva: $e');
        }
      }
    } catch (e) {
      throw Exception('Error al actualizar estado de reserva: $e');
    }
  }

  // Obtener reserva por ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final response = await _bookings
          .select('*, hosts(name, avatar_url), users(name)')
          .eq('id', bookingId)
          .single();

      final bookingData = Map<String, dynamic>.from(response);
      if (response['hosts'] != null) {
        bookingData['host_name'] = response['hosts']['name'];
        bookingData['host_avatar_url'] = response['hosts']['avatar_url'];
      }
      if (response['users'] != null) {
        bookingData['client_name'] = response['users']['name'];
      }

      return BookingModel.fromJson(bookingData);
    } catch (e) {
      return null;
    }
  }

  // Cancelar reserva
  Future<void> cancelBooking(String bookingId) async {
    try {
      await updateBookingStatus(
        bookingId: bookingId,
        status: 'cancelled',
      );
    } catch (e) {
      throw Exception('Error al cancelar reserva: $e');
    }
  }

  // Completar reserva
  Future<void> completeBooking(String bookingId) async {
    try {
      await updateBookingStatus(
        bookingId: bookingId,
        status: 'completed',
      );
    } catch (e) {
      throw Exception('Error al completar reserva: $e');
    }
  }

  // Obtener reservas pendientes del host
  Future<List<BookingModel>> getPendingHostBookings(String hostId) async {
    try {
      final response = await _bookings
          .select('*, users(name)')
          .eq('host_id', hostId)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return (response as List).map((booking) {
        final bookingData = Map<String, dynamic>.from(booking);
        if (booking['users'] != null) {
          bookingData['client_name'] = booking['users']['name'];
        }
        return BookingModel.fromJson(bookingData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener reservas pendientes: $e');
    }
  }

  // Obtener próximas citas del host
  Future<List<BookingModel>> getUpcomingHostBookings(String hostId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final response = await _bookings
          .select('*, users(name)')
          .eq('host_id', hostId)
          .eq('status', 'accepted')
          .gte('booking_date', now)
          .order('booking_date', ascending: true);

      return (response as List).map((booking) {
        final bookingData = Map<String, dynamic>.from(booking);
        if (booking['users'] != null) {
          bookingData['client_name'] = booking['users']['name'];
        }
        return BookingModel.fromJson(bookingData);
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener próximas citas: $e');
    }
  }
}

