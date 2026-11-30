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
import '../widgets/auth_card_container.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import '../widgets/role_toggle.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignUpPressed(BuildContext context) {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signUpWithEmail(
      fullName: _nameController.text,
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
            AppSnackBar.showSuccess(context, AppStrings.signUpSuccessMessage);
            context.go(state.postAuthRoute);
          } else if (state.status == AuthStatus.signUpNeedsVerification) {
            AppSnackBar.showSuccess(
              context,
              AppStrings.signUpVerificationMessage,
            );
            context.go(AppRoutes.login);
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
                    title: AppStrings.createAccountTitle,
                    subtitle: AppStrings.signUpSubtitle,
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 2. Role Toggle (Customer / Seller)
                  RoleToggle(
                    selectedRole: state.selectedRole,
                    onRoleChanged: (role) =>
                        context.read<AuthCubit>().selectRole(role),
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 3. Full Name Field
                  CustomTextField(
                    label: AppStrings.fullNameLabel,
                    hint: AppStrings.fullNameHint,
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: AppValidators.validateName,
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 4. Email Field
                  CustomTextField(
                    label: AppStrings.emailLabel,
                    hint: AppStrings.emailHint,
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: AppValidators.validateEmail,
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 5. Password Field
                  CustomTextField(
                    label: AppStrings.passwordLabel,
                    hint: AppStrings.createPasswordHint,
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    validator: AppValidators.validatePassword,
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 6. Confirm Password Field
                  CustomTextField(
                    label: AppStrings.confirmPasswordLabel,
                    hint: AppStrings.confirmPasswordHint,
                    controller: _confirmPasswordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    validator: (value) => AppValidators.validateConfirmPassword(
                      value,
                      _passwordController.text,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 7. Primary Sign Up Button
                  CustomButton(
                    text: AppStrings.signUpButton,
                    backgroundColor: AppColors.primaryDark,
                    isLoading: state.isLoading,
                    onPressed: () => _onSignUpPressed(context),
                  ),
                  const SizedBox(height: AppSizes.p20),

                  // 8. Subtle "OR" Divider
                  const OrDivider(),
                  const SizedBox(height: AppSizes.p20),

                  // 9. Continue with Google Button
                  GoogleSocialButton(
                    onPressed: state.isLoading
                        ? null
                        : () => context.read<AuthCubit>().signInWithGoogle(),
                  ),
                  const SizedBox(height: AppSizes.p24),

                  // 10. Footer Section
                  AuthFooter(
                    promptText: AppStrings.alreadyHaveAccountPrompt,
                    actionText: AppStrings.logInLink,
                    onActionTap: () => context.go(AppRoutes.login),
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
