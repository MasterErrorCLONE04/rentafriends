class AppConstants {
  // App Info
  static const String appName = 'RentalFriends';
  static const String appVersion = '1.0.0';

  // Supabase Config (IMPORTANTE: Reemplazar con tus credenciales reales)
  static const String supabaseUrl = 'https://pzakepidbqooclcmjkgf.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_hPr4spFMS5pDUvuy-HOd_w_FP5sMxKR';

  // Storage Buckets
  static const String profileImagesBucket = 'profile-images';
  static const String hostImagesBucket = 'host-images';

  // Database Tables
  static const String usersTable = 'users';
  static const String hostsTable = 'hosts';
  static const String bookingsTable = 'bookings';
  static const String chatsTable = 'chats';
  static const String messagesTable = 'messages';
  static const String favoritesTable = 'favorites';
  static const String reviewsTable = 'reviews';

  // User Roles
  static const String roleClient = 'client';
  static const String roleHost = 'host';

  // Booking Status
  static const String bookingPending = 'pending';
  static const String bookingAccepted = 'accepted';
  static const String bookingRejected = 'rejected';
  static const String bookingCompleted = 'completed';
  static const String bookingCancelled = 'cancelled';

  // Shared Preferences Keys
  static const String keyUserRole = 'user_role';
  static const String keyUserId = 'user_id';
  static const String keyOnboardingComplete = 'onboarding_complete';

  // Validation
  static const int minPasswordLength = 6;
  static const int minAge = 18;
  static const int maxDescriptionLength = 500;
  static const int maxNameLength = 50;
}
