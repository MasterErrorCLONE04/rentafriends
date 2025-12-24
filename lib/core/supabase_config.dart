import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_constants.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static GoTrueClient get auth => client.auth;

  static SupabaseQueryBuilder get users => client.from(AppConstants.usersTable);

  static SupabaseQueryBuilder get hosts => client.from(AppConstants.hostsTable);

  static SupabaseQueryBuilder get bookings =>
      client.from(AppConstants.bookingsTable);

  static SupabaseQueryBuilder get chats =>
      client.from(AppConstants.chatsTable);

  static SupabaseQueryBuilder get messages =>
      client.from(AppConstants.messagesTable);

  static SupabaseQueryBuilder get favorites =>
      client.from(AppConstants.favoritesTable);

  static SupabaseQueryBuilder get reviews =>
      client.from(AppConstants.reviewsTable);

  static SupabaseStorageClient get storage => client.storage;
}
