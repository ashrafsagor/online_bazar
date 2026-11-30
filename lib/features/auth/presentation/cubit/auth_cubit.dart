import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/constants/app_strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/role_toggle.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<sb.AuthState>? _authSubscription;

  AuthCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? const AuthRepository(),
        super(const AuthState()) {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authSubscription = _authRepository.onAuthStateChange?.listen((data) async {
      if (isClosed) return;
      if (data.event == sb.AuthChangeEvent.signedIn && data.session != null) {
        final nextRoute = await _authRepository.resolvePostAuthRoute();
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            postAuthRoute: nextRoute,
          ),
        );
      } else if (data.event == sb.AuthChangeEvent.signedOut) {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    });
  }

  /// Updates the selected role (Customer / Seller) on the Sign Up screen.
  void selectRole(UserRole role) {
    emit(state.copyWith(selectedRole: role, status: AuthStatus.initial));
  }

  /// Signs in an existing user with Email and Password.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final response = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );
      if (isClosed) return;

      if (response.session != null) {
        final nextRoute = await _authRepository.resolvePostAuthRoute();
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            postAuthRoute: nextRoute,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            errorMessage: AppStrings.unexpectedAuthError,
          ),
        );
      }
    } on sb.AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.error, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }

  /// Registers a new user with Full Name, Email, Password, and selected Role.
  Future<void> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final response = await _authRepository.signUpWithEmail(
        fullName: fullName,
        email: email,
        password: password,
        role: state.selectedRole.name,
      );
      if (isClosed) return;

      // If email auto-confirm is enabled in Supabase, session is returned immediately.
      // Otherwise, Supabase sends a verification email first.
      if (response.session != null) {
        final nextRoute = await _authRepository.resolvePostAuthRoute(
          preferredRole: state.selectedRole,
        );
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            postAuthRoute: nextRoute,
          ),
        );
      } else {
        emit(state.copyWith(status: AuthStatus.signUpNeedsVerification));
      }
    } on sb.AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.error, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }

  /// Initiates Google OAuth sign-in flow.
  Future<void> signInWithGoogle() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      await _authRepository.signInWithGoogle();
      if (isClosed) return;
      // OAuth opens external browser; reset loading state while awaiting redirect callback.
      emit(state.copyWith(status: AuthStatus.initial));
    } on sb.AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.error, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }

  /// Sends a password reset link to the given email address.
  Future<void> sendPasswordReset({required String email}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      await _authRepository.sendPasswordResetEmail(email: email);
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.passwordResetSent));
    } on sb.AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.error, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      await _authRepository.signOut();
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    } on sb.AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.error, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
