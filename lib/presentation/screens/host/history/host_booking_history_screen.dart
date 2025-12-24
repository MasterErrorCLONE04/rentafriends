import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/host_provider.dart';
import '../../../../data/repositories/booking_repository.dart';
import '../../../../data/models/booking_model.dart';
import '../../../../utils/date_formatter.dart';

class HostBookingHistoryScreen extends StatefulWidget {
  const HostBookingHistoryScreen({super.key});

  @override
  State<HostBookingHistoryScreen> createState() =>
      _HostBookingHistoryScreenState();
}

class _HostBookingHistoryScreenState extends State<HostBookingHistoryScreen>
    with SingleTickerProviderStateMixin {
  final BookingRepository _bookingRepository = BookingRepository();

  List<BookingModel> _allBookings = [];
  List<BookingModel> _filteredBookings = [];
  bool _isLoading = false;
  String? _error;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        _applyFilter(_tabController.index);
      });
    }
  }

  void _applyFilter(int index) {
    switch (index) {
      case 0:
        _filteredBookings = _allBookings;
        break;
      case 1:
        _filteredBookings = _allBookings
            .where((b) => b.status == AppConstants.bookingPending)
            .toList();
        break;
      case 2:
        _filteredBookings = _allBookings
            .where((b) => b.status == AppConstants.bookingAccepted)
            .toList();
        break;
      case 3:
        _filteredBookings = _allBookings
            .where((b) => b.status == AppConstants.bookingCompleted)
            .toList();
        break;
      case 4:
        _filteredBookings = _allBookings
            .where((b) =>
                b.status == AppConstants.bookingCancelled ||
                b.status == AppConstants.bookingRejected)
            .toList();
        break;
    }
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final hostProvider = context.read<HostProvider>();

      if (authProvider.currentUser == null) {
        throw Exception('Usuario no autenticado');
      }

      final host = hostProvider.currentHost ??
          await hostProvider.fetchHostByUserId(authProvider.currentUser!.id);

      if (host == null) {
        throw Exception('No se encontró el perfil de host');
      }

      _allBookings = await _bookingRepository.getHostBookings(host.id);
      _allBookings.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      _applyFilter(_tabController.index);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.bookingPending:
        return AppColors.warning;
      case AppConstants.bookingAccepted:
        return AppColors.success;
      case AppConstants.bookingRejected:
        return AppColors.error;
      case AppConstants.bookingCompleted:
        return AppColors.primary;
      case AppConstants.bookingCancelled:
        return AppColors.textTertiary;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case AppConstants.bookingPending:
        return 'Pendiente';
      case AppConstants.bookingAccepted:
        return 'Aceptada';
      case AppConstants.bookingRejected:
        return 'Rechazada';
      case AppConstants.bookingCompleted:
        return 'Completada';
      case AppConstants.bookingCancelled:
        return 'Cancelada';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Citas'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Todas'),
            Tab(text: 'Pendientes'),
            Tab(text: 'Aceptadas'),
            Tab(text: 'Completadas'),
            Tab(text: 'Canceladas'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error al cargar historial',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadBookings,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _filteredBookings.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 80,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay citas',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tu historial de citas aparecerá aquí',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadBookings,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredBookings.length,
                        itemBuilder: (context, index) {
                          final booking = _filteredBookings[index];
                          return _BookingHistoryCard(
                            booking: booking,
                            statusColor: _getStatusColor(booking.status),
                            statusText: _getStatusText(booking.status),
                          );
                        },
                      ),
                    ),
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  final BookingModel booking;
  final Color statusColor;
  final String statusText;

  const _BookingHistoryCard({
    required this.booking,
    required this.statusColor,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar del cliente
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  backgroundImage: booking.clientAvatarUrl != null
                      ? CachedNetworkImageProvider(booking.clientAvatarUrl!)
                      : null,
                  child: booking.clientAvatarUrl == null
                      ? Text(
                          booking.clientName?.substring(0, 1).toUpperCase() ??
                              'C',
                          style: const TextStyle(color: Colors.white),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.clientName ?? 'Cliente',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormatter.formatDateTime(booking.bookingDate),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Duración',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${booking.hours} ${booking.hours == 1 ? 'hora' : 'horas'}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '€${booking.totalPrice.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notas',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.notes!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

