import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_bazar/app/app.dart';
import 'package:online_bazar/core/constants/app_constants.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    const channel = MethodChannel('plugins.flutter.io/shared_preferences');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getAll') {
        return <String, Object>{};
      }
      return true;
    });
  });

  testWidgets('Splash, Login, ForgotPassword, and SignUp navigation & validation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OnlineBazarApp());

    // Splash screen renders app name
    expect(find.text(AppConstants.appName), findsOneWidget);

    // Advance past the splash timer and settle navigation to LoginPage
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.welcomeBackTitle), findsOneWidget);

    // Forgot Password flow: Login -> Forgot Password -> validate empty email -> back to Login
    await tester.ensureVisible(find.text(AppStrings.forgotPassword));
    await tester.tap(find.text(AppStrings.forgotPassword));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.forgotPasswordTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.sendRecoveryLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emailRequiredError), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.logInLink));
    await tester.tap(find.text(AppStrings.logInLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.welcomeBackTitle), findsOneWidget);

    // Scroll to footer link and navigate to SignUpPage
    await tester.ensureVisible(find.text(AppStrings.signUpLink));
    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.createAccountTitle), findsOneWidget);
    expect(find.text(AppStrings.customerRole), findsOneWidget);
    expect(find.text(AppStrings.sellerRole), findsOneWidget);

    // Toggle role to Seller
    await tester.tap(find.text(AppStrings.sellerRole));
    await tester.pumpAndSettle();

    // Scroll to footer link and navigate back to LoginPage
    await tester.ensureVisible(find.text(AppStrings.logInLink));
    await tester.tap(find.text(AppStrings.logInLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.welcomeBackTitle), findsOneWidget);

    // Stop GoTrue auto-refresh periodic timer started during Supabase init
    if (Supabase.instance.isInitialized) {
      Supabase.instance.client.auth.stopAutoRefresh();
    }
  });
}
