import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashState());

  Future<void> startSplash() async {
    emit(const SplashState(status: SplashStatus.loading));

    // Initialize Supabase in the background so it never blocks the splash timer
    unawaited(SupabaseConfig.initialize());

    // Show the splash screen for the configured duration (3 seconds)
    await Future.delayed(AppConstants.splashDuration);

    if (isClosed) return;

    final isLoggedIn = SupabaseConfig.currentUser != null;
    if (!isLoggedIn) {
      emit(const SplashState(status: SplashStatus.unauthenticated));
      return;
    }

    final postAuthRoute = await const AuthRepository().resolvePostAuthRoute();
    if (isClosed) return;

    emit(
      SplashState(
        status: SplashStatus.authenticated,
        postAuthRoute: postAuthRoute,
      ),
    );
  }
}
