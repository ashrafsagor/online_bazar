import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../orders/data/repositories/orders_repository.dart';
import '../../../seller/data/repositories/seller_repository.dart';
import '../../presentation/widgets/role_toggle.dart';

/// Repository responsible for all Supabase Authentication operations.
class AuthRepository {
  const AuthRepository();

  /// Stores the most recent block reason when a blocked user is signed out.
  static String lastBlockReason = '';

  /// Ensures Supabase is initialized before making an auth request.
  Future<void> _ensureInitialized() async {
    if (!SupabaseConfig.isInitialized) {
      await SupabaseConfig.initialize();
    }
    if (!SupabaseConfig.isInitialized) {
      throw AuthException(AppStrings.supabaseNotInitializedError);
    }
  }

  /// Currently authenticated Supabase user, if any.
  User? get currentUser => SupabaseConfig.currentUser;

  /// Stream of auth state changes when Supabase is initialized.
  Stream<AuthState>? get onAuthStateChange =>
      SupabaseConfig.isInitialized ? SupabaseConfig.auth.onAuthStateChange : null;

  /// Sign in with Email and Password.
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _ensureInitialized();
    return SupabaseConfig.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Create a new account with Email, Password, Full Name, and Role (`customer` / `seller`).
  Future<AuthResponse> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    await _ensureInitialized();
    return SupabaseConfig.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        AppConstants.metaFullNameKey: fullName.trim(),
        AppConstants.metaRoleKey: role,
      },
    );
  }

  /// Sign in with Google OAuth via Supabase.
  Future<bool> signInWithGoogle() async {
    await _ensureInitialized();
    return SupabaseConfig.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: AppConstants.supabaseRedirectUrl,
    );
  }

  /// Send a password recovery link to the registered email address.
  Future<void> sendPasswordResetEmail({required String email}) async {
    await _ensureInitialized();
    await SupabaseConfig.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: AppConstants.supabaseRedirectUrl,
    );
  }

  /// Resolves the signed-in user's role (`customer` vs `seller`).
  Future<UserRole> resolveCurrentUserRole() async {
    final user = currentUser;
    if (user == null) return UserRole.customer;

    final metaRole = (user.userMetadata?[AppConstants.metaRoleKey] as String?)
        ?.trim()
        .toLowerCase();
    if (metaRole == AppConstants.roleSeller) {
      return UserRole.seller;
    }

    if (SupabaseConfig.isInitialized) {
      try {
        final profile = await SupabaseConfig.client
            .from(AppConstants.profilesTable)
            .select(AppConstants.metaRoleKey)
            .eq(AppConstants.colId, user.id)
            .maybeSingle();
        final dbRole = (profile?[AppConstants.metaRoleKey] as String?)
            ?.trim()
            .toLowerCase();
        if (dbRole == AppConstants.roleSeller) {
          return UserRole.seller;
        }
      } catch (_) {}
    }

    return UserRole.customer;
  }

  /// Checks whether the currently signed-in user is blocked by Admin.
  /// Gracefully returns false if the migration columns do not exist yet.
  Future<bool> _checkAndHandleBlockedUser() async {
    final user = currentUser;
    if (!SupabaseConfig.isInitialized || user == null) return false;

    try {
      final profile = await SupabaseConfig.client
          .from(AppConstants.profilesTable)
          .select('${AppConstants.colIsBlocked}, ${AppConstants.colBlockReason}')
          .eq(AppConstants.colId, user.id)
          .maybeSingle();

      final isBlocked = profile?[AppConstants.colIsBlocked] == true;
      if (isBlocked) {
        final reason =
            (profile?[AppConstants.colBlockReason] as String?)?.trim() ?? '';
        lastBlockReason = reason.isNotEmpty
            ? reason
            : 'Violation of Online Bazar Marketplace Terms & Policies.';
        await signOut();
        return true;
      }
    } catch (_) {
      // Safe fallback if `is_blocked` column has not been migrated yet.
    }
    return false;
  }

  /// Resolves the initial landing route after successful authentication.
  Future<String> resolvePostAuthRoute({UserRole? preferredRole}) async {
    if (await _checkAndHandleBlockedUser()) {
      return AppRoutes.blocked;
    }

    final role = preferredRole ?? await resolveCurrentUserRole();
    if (role != UserRole.seller) {
      return AppRoutes.home;
    }

    if (SellerRepository.hasCompletedOnboarding) {
      return AppRoutes.sellerDashboard;
    }

    final user = currentUser;
    if (SupabaseConfig.isInitialized && user != null) {
      try {
        final shop = await SupabaseConfig.client
            .from(AppConstants.shopsTable)
            .select(AppConstants.colDescription)
            .eq(AppConstants.colOwnerId, user.id)
            .maybeSingle();
        final desc = (shop?[AppConstants.colDescription] as String?) ?? '';
        if (desc.trim().isNotEmpty) {
          return AppRoutes.sellerDashboard;
        }
      } catch (_) {}
    }

    return AppRoutes.sellerOnboarding;
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    OrdersRepository.clearSession();
    SellerRepository.resetSession();
    if (!SupabaseConfig.isInitialized) return;
    await SupabaseConfig.auth.signOut();
  }
}
