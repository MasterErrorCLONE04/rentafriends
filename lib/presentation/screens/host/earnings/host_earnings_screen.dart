import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../config/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/host_provider.dart';
import '../../../../data/repositories/booking_repository.dart';
import '../../../../data/models/booking_model.dart';
import '../../../../utils/date_formatter.dart';

class HostEarningsScreen extends StatefulWidget {
  const HostEarningsScreen({super.key});

  @override
  State<HostEarningsScreen> createState() => _HostEarningsScreenState();
}

class _HostEarningsScreenState extends State<HostEarningsScreen> {
  final BookingRepository _bookingRepository = BookingRepository();
  
  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _error;
  
  double _totalEarnings = 0;
  double _weeklyEarnings = 0;
  double _monthlyEarnings = 0;
  int _totalBookings = 0;

  @override
  void initState() {
    super.initState();
    _loadEarnings();
  }

  Future<void> _loadEarnings() async {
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

      _bookings = await _bookingRepository.getHostBookings(host.id);
      
      // Calcular estadísticas
      final now = DateTime.now();
      final weekStart = now.subtract(const Duration(days: 7));
      final monthStart = DateTime(now.year, now.month, 1);

      _totalEarnings = _bookings
          .where((b) => b.isCompleted || b.isAccepted)
          .fold<double>(0, (sum, b) => sum + b.totalPrice);

      _weeklyEarnings = _bookings
          .where((b) =>
              (b.isCompleted || b.isAccepted) &&
              b.bookingDate.isAfter(weekStart))
          .fold<double>(0, (sum, b) => sum + b.totalPrice);

      _monthlyEarnings = _bookings
          .where((b) =>
              (b.isCompleted || b.isAccepted) &&
              b.bookingDate.isAfter(monthStart))
          .fold<double>(0, (sum, b) => sum + b.totalPrice);

      _totalBookings = _bookings
          .where((b) => b.isCompleted || b.isAccepted)
          .length;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Ganancias'),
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
                        'Error al cargar ganancias',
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
                        onPressed: _loadEarnings,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadEarnings,
                  child: CustomScrollView(
                    slivers: [
                      // Estadísticas principales
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Total de ganancias
                              Card(
                                color: AppColors.primary,
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Ganancias Totales',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: Colors.white70,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '€${_totalEarnings.toStringAsFixed(2)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineLarge
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _StatItem(
                                            label: 'Citas',
                                            value: '$_totalBookings',
                                            color: Colors.white70,
                                          ),
                                          _StatItem(
                                            label: 'Semanal',
                                            value: '€${_weeklyEarnings.toStringAsFixed(2)}',
                                            color: Colors.white70,
                                          ),
                                          _StatItem(
                                            label: 'Mensual',
                                            value: '€${_monthlyEarnings.toStringAsFixed(2)}',
                                            color: Colors.white70,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Tarjetas de resumen
                              Row(
                                children: [
                                  Expanded(
                                    child: _SummaryCard(
                                      icon: Icons.today,
                                      label: 'Esta Semana',
                                      value: '€${_weeklyEarnings.toStringAsFixed(2)}',
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SummaryCard(
                                      icon: Icons.calendar_month,
                                      label: 'Este Mes',
                                      value: '€${_monthlyEarnings.toStringAsFixed(2)}',
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Historial de Ganancias',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Lista de reservas con ganancias
                      if (_bookings
                          .where((b) => b.isCompleted || b.isAccepted)
                          .isEmpty)
                        SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.attach_money,
                                  size: 80,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No hay ganancias aún',
                                  style:
                                      Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Las ganancias de tus citas completadas aparecerán aquí',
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
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final completedBookings = _bookings
                                  .where((b) => b.isCompleted || b.isAccepted)
                                  .toList()
                                ..sort((a, b) =>
                                    b.bookingDate.compareTo(a.bookingDate));

                              if (index >= completedBookings.length) {
                                return null;
                              }

                              final booking = completedBookings[index];
                              return _EarningCard(booking: booking);
                            },
                            childCount: _bookings
                                .where((b) => b.isCompleted || b.isAccepted)
                                .length,
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EarningCard extends StatelessWidget {
  final BookingModel booking;

  const _EarningCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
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
                      booking.clientName?.substring(0, 1).toUpperCase() ?? 'C',
                      style: const TextStyle(color: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            // Información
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
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${booking.hours} ${booking.hours == 1 ? 'hora' : 'horas'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Ganancias
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '€${booking.totalPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: booking.isCompleted
                        ? AppColors.success.withAlpha(25)
                        : AppColors.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking.isCompleted ? 'Completada' : 'Aceptada',
                    style: TextStyle(
                      color: booking.isCompleted
                          ? AppColors.success
                          : AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

