import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/google_social_button.dart';
import '../../../../core/widgets/or_divider.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/auth_card_container.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed(BuildContext context) {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            if (state.postAuthRoute == AppRoutes.blocked) {
              context.go(
                AppRoutes.blocked,
                extra: AuthRepository.lastBlockReason,
              );
              return;
            }
            AppSnackBar.showSuccess(context, AppStrings.loginSuccessMessage);
            context.go(state.postAuthRoute);
          } else if (state.status == AuthStatus.error &&
              state.errorMessage != null) {
            AppSnackBar.showError(context, state.errorMessage!);
          }
        },
        builder: (context, state) {
          return AuthCardContainer(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Centered Header
                  AuthHeader(
                    title: AppStrings.welcomeBackTitle,
                    subtitle: AppStrings.loginSubtitle,
                  ),
                  const SizedBox(height: AppSizes.p32),

                  // 2. Email Field
                  CustomTextField(
                    label: AppStrings.emailLabel,
                    hint: AppStrings.emailHint,
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: AppValidators.validateEmail,
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 3. Password Field + Forgot Password
                  CustomTextField(
                    label: AppStrings.passwordLabel,
                    hint: AppStrings.passwordHint,
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    validator: AppValidators.validatePassword,
                  ),
                  const SizedBox(height: AppSizes.p8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => context.go(AppRoutes.forgotPassword),
                      child: Text(
                        AppStrings.forgotPassword,
                        style: const TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 4. Primary Log In Button
                  CustomButton(
                    text: AppStrings.logInButton,
                    isLoading: state.isLoading,
                    onPressed: () => _onLoginPressed(context),
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 5. Subtle "OR" Divider
                  const OrDivider(),
                  const SizedBox(height: AppSizes.p24),

                  // 6. Continue with Google Button
                  GoogleSocialButton(
                    onPressed: state.isLoading
                        ? null
                        : () => context.read<AuthCubit>().signInWithGoogle(),
                  ),
                  const SizedBox(height: AppSizes.p32),

                  // 7. Footer Section
                  AuthFooter(
                    promptText: AppStrings.noAccountPrompt,
                    actionText: AppStrings.signUpLink,
                    onActionTap: () => context.go(AppRoutes.signUp),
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
