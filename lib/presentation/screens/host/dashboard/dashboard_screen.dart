import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/host_provider.dart';
import '../../../../data/repositories/booking_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final BookingRepository _bookingRepository = BookingRepository();

  int _pendingRequests = 0;
  int _todayAppointments = 0;
  double _weeklyEarnings = 0;
  bool _isLoadingStats = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser != null) {
        _loadHostAndStats(authProvider.currentUser!.id);
      }
    });
  }

  Future<void> _loadHostAndStats(String userId) async {
    final hostProvider = context.read<HostProvider>();
    await hostProvider.fetchHostByUserId(userId);
    final host = hostProvider.currentHost;
    if (host != null) {
      await _loadStats(host.id);
    }
  }

  Future<void> _loadStats(String hostId) async {
    setState(() {
      _isLoadingStats = true;
    });

    try {
      final bookings = await _bookingRepository.getHostBookings(hostId);
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      final weekStart = now.subtract(const Duration(days: 7));

      _pendingRequests = bookings.where((b) => b.status == 'pending').length;

      _todayAppointments = bookings
          .where(
            (b) =>
                b.status == 'accepted' &&
                b.bookingDate.isAfter(todayStart) &&
                b.bookingDate.isBefore(todayEnd),
          )
          .length;

      _weeklyEarnings = bookings
          .where(
            (b) =>
                (b.status == 'completed' || b.status == 'accepted') &&
                b.bookingDate.isAfter(weekStart),
          )
          .fold<double>(0, (sum, b) => sum + b.totalPrice);
    } catch (_) {
      // En caso de error dejamos los valores en 0
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final hostProvider = context.watch<HostProvider>();
    final host = hostProvider.currentHost;
    final displayName =
        authProvider.currentUser?.name.split(' ').first ?? 'Host';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: hostProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : host == null
          ? const Center(child: Text('Error al cargar datos del host'))
          : RefreshIndicator(
              onRefresh: () async {
                if (authProvider.currentUser != null) {
                  await _loadHostAndStats(authProvider.currentUser!.id);
                }
              },
              child: SafeArea(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // AppBar personalizado
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                displayName.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Mi Panel',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined),
                              onPressed: () {
                                // TODO: Notificaciones
                              },
                            ),
                          ],
                        ),
                      ),

                      // Tarjeta grande superior con gradiente
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'BIENVENIDA DE NUEVO',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Hola, $displayName',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Este es tu resumen de hoy',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Estado actual (Disponible / No disponible)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withAlpha(30),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_circle,
                                      color: AppColors.success,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Estado actual',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        host.isActive
                                            ? 'Disponible'
                                            : 'No disponible',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Switch(
                                    value: host.isActive,
                                    activeColor: Colors.white,
                                    activeTrackColor: AppColors.secondary,
                                    onChanged: (value) async {
                                      await context
                                          .read<HostProvider>()
                                          .updateHost(
                                            hostId: host.id,
                                            isActive: value,
                                          );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Cuadrícula de estadísticas (2x2)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.inbox_outlined,
                                title: 'Solicitudes',
                                value: _isLoadingStats
                                    ? '...'
                                    : '$_pendingRequests',
                                color: AppColors.warning,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.event_available_outlined,
                                title: 'Citas hoy',
                                value: _isLoadingStats
                                    ? '...'
                                    : '$_todayAppointments',
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.payments_outlined,
                                title: 'Semanal',
                                value: _isLoadingStats
                                    ? '...'
                                    : '\$${_weeklyEarnings.toStringAsFixed(0)}',
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.star_outline,
                                title: 'Calificación',
                                value: host.rating.toStringAsFixed(1),
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Próximas citas header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Próximas Citas',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            TextButton(
                              onPressed: () {
                                // TODO: Navegar a calendario
                              },
                              child: const Text('Ver calendario'),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _EmptyState(
                          icon: Icons.event,
                          message: 'No tienes citas próximas',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppColors.textTertiary),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
