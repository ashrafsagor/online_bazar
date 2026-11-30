import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';

/// Configuration & helper class for Supabase initialization and client access.
class SupabaseConfig {
  SupabaseConfig._();

  static bool _isInitialized = false;

  /// Whether Supabase has been initialized with valid credentials.
  static bool get isInitialized => _isInitialized;

  /// Sanitizes environment values by trimming whitespace and surrounding quotes.
  static String _cleanEnvValue(String? value) {
    if (value == null) return '';
    return value.trim().replaceAll("'", '').replaceAll('"', '');
  }

  /// Returns the Supabase URL from `.env`
  static String get supabaseUrl =>
      _cleanEnvValue(dotenv.maybeGet(AppConstants.envSupabaseUrlKey));

  /// Returns the Supabase Anon Key from `.env`
  static String get supabaseAnonKey =>
      _cleanEnvValue(dotenv.maybeGet(AppConstants.envSupabaseAnonKey));

  /// Checks if the `.env` file has real credentials instead of placeholders.
  static bool get hasValidCredentials {
    return supabaseUrl.isNotEmpty &&
        supabaseAnonKey.isNotEmpty &&
        supabaseUrl != AppConstants.placeholderSupabaseUrl &&
        supabaseAnonKey != AppConstants.placeholderSupabaseAnonKey &&
        supabaseUrl.startsWith('http');
  }

  /// Loads `.env` and initializes Supabase safely with a timeout so it never hangs.
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await dotenv.load(fileName: AppConstants.envFileName);

      if (!hasValidCredentials) {
        debugPrint(
          '⚠️ [SupabaseConfig] Placeholder or empty credentials found in .env.',
        );
        return;
      }

      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      ).timeout(AppConstants.initTimeoutDuration);

      _isInitialized = true;
      debugPrint('✅ [SupabaseConfig] Supabase initialized successfully.');
    } catch (e) {
      debugPrint('❌ [SupabaseConfig] Failed to initialize Supabase: $e');
    }
  }

  /// Global accessor for the Supabase client.
  static SupabaseClient get client => Supabase.instance.client;

  /// Global accessor for Supabase Auth (`GoTrueClient`).
  static GoTrueClient get auth => Supabase.instance.client.auth;

  /// Returns the currently logged-in user, or null if not authenticated / not initialized.
  static User? get currentUser =>
      _isInitialized ? Supabase.instance.client.auth.currentUser : null;
}
