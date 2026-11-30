import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_card_container.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/success_notice_card.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSendRecoveryPressed(BuildContext context) {
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendPasswordReset(
      email: _emailController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.error && state.errorMessage != null) {
            AppSnackBar.showError(context, state.errorMessage!);
          }
        },
        builder: (context, state) {
          return AuthCardContainer(
            alignTop: true,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Top bar (back + "Account Recovery")
                  AuthTopBar(onBack: () => context.go(AppRoutes.login)),
                  const SizedBox(height: AppSizes.p32),

                  // 2. Header
                  AuthHeader(
                    icon: Icons.lock_reset_rounded,
                    title: AppStrings.forgotPasswordTitle,
                    subtitle: AppStrings.forgotPasswordSubtitle,
                  ),
                  const SizedBox(height: AppSizes.p32),

                  // 3. Registered email field
                  CustomTextField(
                    label: AppStrings.registeredEmailLabel,
                    hint: AppStrings.emailHint,
                    helperText: AppStrings.recoveryEmailHint,
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    uppercaseLabel: true,
                    validator: AppValidators.validateEmail,
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 4. Send Recovery Link button
                  CustomButton(
                    text: AppStrings.sendRecoveryLink,
                    trailingIcon: Icons.arrow_forward_rounded,
                    isLoading: state.isLoading,
                    onPressed: () => _onSendRecoveryPressed(context),
                  ),

                  // 5. Success notice (shown after Supabase sends recovery email)
                  if (state.status == AuthStatus.passwordResetSent)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.p16),
                      child: SuccessNoticeCard(
                        title: AppStrings.verificationSentTitle,
                        message: AppStrings.verificationSentMessage,
                      ),
                    ),
                  const SizedBox(height: AppSizes.p32),

                  // 6. Footer
                  AuthFooter(
                    promptText: AppStrings.rememberedPasswordPrompt,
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
