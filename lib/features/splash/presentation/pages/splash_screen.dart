import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';
import '../widgets/splash_background_pattern.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _navigateToNext(BuildContext context, SplashState state) {
    if (!context.mounted) return;
    if (state.status == SplashStatus.authenticated) {
      if (state.postAuthRoute == AppRoutes.blocked) {
        context.go(AppRoutes.blocked, extra: AuthRepository.lastBlockReason);
        return;
      }
      context.go(state.postAuthRoute);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      lazy: false,
      create: (_) => SplashCubit()..startSplash(),
      child: BlocConsumer<SplashCubit, SplashState>(
        listenWhen: (previous, current) =>
            !previous.isCompleted && current.isCompleted,
        listener: (context, state) => _navigateToNext(context, state),
        builder: (context, state) {
          if (state.isCompleted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _navigateToNext(context, state);
            });
          }
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.splashGradient,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const SplashBackgroundPattern(),
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: AppConstants.splashAnimationDuration,
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.8 + (0.2 * value),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppLogo(),
                          const SizedBox(height: AppSizes.p24),
                          Text(
                            AppStrings.appName,
                            style: const TextStyle(
                              fontSize: AppSizes.fontDisplay,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: AppSizes.p8),
                          Text(
                            AppStrings.appTagline,
                            style: const TextStyle(
                              fontSize: AppSizes.fontBody,
                              fontWeight: FontWeight.w400,
                              color: AppColors.white70,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSizes.p40,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        SizedBox(
                          width: AppSizes.bottomBarWidth,
                          height: AppSizes.bottomBarHeight,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radius8,
                            ),
                            child: LinearProgressIndicator(
                              backgroundColor: AppColors.white.withAlpha(50),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.secondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.p16),
                        Text(
                          AppStrings.appVersion,
                          style: const TextStyle(
                            color: AppColors.white54,
                            fontSize: AppSizes.fontCaption,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
