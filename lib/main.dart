import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/app_theme.dart';
import 'config/app_constants.dart';
import 'config/app_routes.dart';
import 'core/supabase_config.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/host_provider.dart';
import 'presentation/providers/favorite_provider.dart';
import 'presentation/providers/booking_provider.dart';
import 'presentation/providers/chat_provider.dart';
import 'presentation/providers/review_provider.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_type_screen.dart';
import 'presentation/screens/auth/register_client_screen.dart';
import 'presentation/screens/auth/register_host_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/client/client_main_screen.dart';
import 'presentation/screens/host/host_main_screen.dart';
import 'presentation/screens/host/earnings/host_earnings_screen.dart';
import 'presentation/screens/host/history/host_booking_history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase
  await SupabaseConfig.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HostProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'ES'),
        ],
        home: const AppInitializer(),
        routes: {
          AppRoutes.onboarding: (context) => const OnboardingScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.registerType: (context) => const RegisterTypeScreen(),
          AppRoutes.registerClient: (context) => const RegisterClientScreen(),
          AppRoutes.registerHost: (context) => const RegisterHostScreen(),
          AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
          AppRoutes.clientHome: (context) => const ClientMainScreen(),
          AppRoutes.hostDashboard: (context) => const HostMainScreen(),
          AppRoutes.hostEarnings: (context) => const HostEarningsScreen(),
          AppRoutes.hostBookingHistory: (context) => const HostBookingHistoryScreen(),
          // Rutas dinámicas se manejan con Navigator.push
        },
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Verificar si el onboarding ya fue completado
      final prefs = await SharedPreferences.getInstance();
      final onboardingComplete = prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;

      if (!mounted) return;

      if (!onboardingComplete) {
        // Mostrar onboarding
        Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
        return;
      }

      // Inicializar AuthProvider
      final authProvider = context.read<AuthProvider>();
      await authProvider.initialize();

      if (!mounted) return;

      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
        // Usuario autenticado, redirigir según su rol
        if (authProvider.isClient) {
          Navigator.pushReplacementNamed(context, AppRoutes.clientHome);
        } else if (authProvider.isHost) {
          Navigator.pushReplacementNamed(context, AppRoutes.hostDashboard);
        } else {
          // Rol desconocido, ir a login
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
      } else {
        // Usuario no autenticado, ir a login
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    } catch (e) {
      if (mounted) {
        // Error durante la inicialización, ir a login
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6B9D), Color(0xFFE91E63)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Cargando ${AppConstants.appName}...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
