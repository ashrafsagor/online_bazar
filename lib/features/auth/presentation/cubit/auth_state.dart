import '../../../../core/constants/app_routes.dart';
import '../widgets/role_toggle.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  signUpNeedsVerification,
  passwordResetSent,
  error,
}

class AuthState {
  final AuthStatus status;
  final UserRole selectedRole;
  final String postAuthRoute;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.selectedRole = UserRole.customer,
    this.postAuthRoute = AppRoutes.home,
    this.errorMessage,
  });

  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    UserRole? selectedRole,
    String? postAuthRoute,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      selectedRole: selectedRole ?? this.selectedRole,
      postAuthRoute: postAuthRoute ?? this.postAuthRoute,
      errorMessage: errorMessage,
    );
  }
}
