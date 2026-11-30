import 'package:email_validator/email_validator.dart';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';

/// Centralized form field validators using `package:email_validator`.
class AppValidators {
  AppValidators._();

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.nameRequiredError;
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AppStrings.emailRequiredError;
    }
    if (!EmailValidator.validate(trimmed)) {
      return AppStrings.emailInvalidError;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.passwordRequiredError;
    }
    if (value.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordLengthError;
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return AppStrings.confirmPasswordRequiredError;
    }
    if (value != password) {
      return AppStrings.passwordsDoNotMatchError;
    }
    return null;
  }
}
