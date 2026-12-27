import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/main.dart';
import 'package:menulixapp/services/validators.dart';
import 'package:menulixapp/theme/app_constants.dart';
import 'package:menulixapp/views/app_routes.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Validators', () {
    test('normalizes and validates restaurant slug', () {
      expect(Validators.validateSlug(''), AppStrings.slugRequiredError);
      expect(Validators.validateSlug('admin'), AppStrings.slugReservedError);
      expect(
        Validators.validateSlug('super-admin'),
        AppStrings.slugReservedError,
      );
      expect(
        Validators.validateSlug('invalid slug!'),
        AppStrings.slugInvalidFormatError,
      );
      expect(Validators.validateSlug('  Sample-Bistro '), isNull);
    });

    test('sanitizes and validates 4-digit PIN', () {
      expect(Validators.sanitizePin('1a2b3c4d5'), '1234');
      expect(Validators.validatePin(''), AppStrings.pinRequiredError);
      expect(Validators.validatePin('123'), AppStrings.pinLengthError);
      expect(Validators.validatePin('1234'), isNull);
    });
  });

  group('Splash -> Login Flow', () {
    testWidgets('shows splash for 5 seconds then replaces with login',
        (tester) async {
      await tester.pumpWidget(const MenulixApp());

      // Splash screen is visible initially.
      expect(Get.currentRoute, AppRoutes.splash);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(AppStrings.splashLoadingLabel), findsOneWidget);

      // Still on splash at 4 seconds.
      await tester.pump(const Duration(seconds: 4));
      expect(Get.currentRoute, AppRoutes.splash);

      // Navigates to login at 5 seconds.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
      expect(find.text(AppStrings.loginTitle), findsOneWidget);

      // Back button cannot return to Splash because Get.offNamed replaced it.
      final canPop = Navigator.of(tester.element(find.text(AppStrings.loginTitle)))
          .canPop();
      expect(canPop, isFalse);
    });

    testWidgets('validates slug and 4-digit PIN before enabling login',
        (tester) async {
      await tester.pumpWidget(const MenulixApp());
      await tester.pump(AppConstants.splashDuration);
      await tester.pumpAndSettle();

      final loginButtonFinder = find.widgetWithText(
        ElevatedButton,
        AppStrings.loginButton,
      );
      expect(tester.widget<ElevatedButton>(loginButtonFinder).onPressed, isNull);

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'sample-bistro');
      await tester.enterText(textFields.at(1), '12ab34');
      await tester.pump();

      // Non-digits stripped, button enabled now.
      expect(
        tester.widget<TextField>(textFields.at(1)).controller?.text,
        '1234',
      );
      expect(
        tester.widget<ElevatedButton>(loginButtonFinder).onPressed,
        isNotNull,
      );

      await tester.tap(loginButtonFinder);
      await tester.pump();

      expect(find.text(AppStrings.phaseOneNoticeTitle), findsOneWidget);
      expect(find.text(AppStrings.phaseOneNoticeMessage), findsOneWidget);
    });
  });
}
