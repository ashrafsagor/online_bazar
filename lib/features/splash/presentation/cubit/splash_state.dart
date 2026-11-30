import '../../../../core/constants/app_routes.dart';

enum SplashStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
}

class SplashState {
  final SplashStatus status;
  final String postAuthRoute;

  const SplashState({
    this.status = SplashStatus.initial,
    this.postAuthRoute = AppRoutes.home,
  });

  bool get isCompleted =>
      status == SplashStatus.authenticated ||
      status == SplashStatus.unauthenticated;
}
