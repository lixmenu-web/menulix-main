import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/models/admin_session_model.dart';
import 'package:menulixapp/models/admin_statistics_model.dart';
import 'package:menulixapp/models/auth_user_model.dart';
import 'package:menulixapp/services/admin_repository.dart';
import 'package:menulixapp/services/api_config.dart';
import 'package:menulixapp/services/api_service.dart';
import 'package:menulixapp/services/auth_repository.dart';
import 'package:menulixapp/services/firebase_auth_client.dart';
import 'package:menulixapp/theme/app_theme.dart';
import 'package:menulixapp/view_models/dashboard_viewmodel.dart';
import 'package:menulixapp/view_models/session_viewmodel.dart';
import 'package:menulixapp/views/analytics_view.dart';
import 'package:menulixapp/views/owner_dashboard_view.dart';
import 'package:menulixapp/views/qr_code_view.dart';
import 'package:menulixapp/views/restaurant_registration_view.dart';

class _FakeFirebaseClient implements FirebaseAuthClient {
  final _stream = StreamController<AuthUserModel?>.broadcast();

  @override
  AuthUserModel? get currentUser => const AuthUserModel(
        uid: 'uid-1',
        email: 'owner@menulix.app',
        emailVerified: true,
      );

  @override
  Stream<AuthUserModel?> get authStateChanges => _stream.stream;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => 'tok-123';

  @override
  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async =>
      currentUser!;

  @override
  Future<AuthUserModel?> reloadCurrentUser() async => currentUser;

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      currentUser!;

  @override
  Future<AuthUserModel> signInWithGoogle() async => currentUser!;

  @override
  Future<void> signOut() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  AppTypography.useGoogleFonts = false;
  Get.testMode = true;

  tearDown(() {
    Get.reset();
  });

  DashboardViewModel createDashboardVm({
    required bool authorized,
    void Function(http.Request request)? onRequest,
  }) {
    final fakeAuth = _FakeFirebaseClient();
    final client = MockClient((request) async {
      onRequest?.call(request);
      if (request.url.path == '/api/bistro-delight/admin/bootstrap') {
        return http.Response(
          jsonEncode({
            'restaurant': {
              'id': 'rest-1',
              'slug': 'bistro-delight',
              'nameEn': 'Bistro Delight',
              'phoneNumber': '+9647501234567',
            },
          }),
          200,
        );
      }
      if (request.url.path == '/api/admin/statistics') {
        return http.Response(
          jsonEncode({
            'linkOpens': 240,
            'menuOpens': 195,
            'feedbackOpens': 32,
            'dailyOpens': [
              {'day': '2026-12-01', 'count': 40},
              {'day': '2026-12-02', 'count': 75},
              {'day': '2026-12-03', 'count': 125},
            ],
            'feedbackAverages': {
              'count': 12,
              'staffRating': 4.8,
              'serviceRating': 4.6,
              'hygieneRating': 4.9,
            },
            'menuCounts': {
              'sections': 3,
              'categories': 8,
              'items': 42,
              'activeItems': 38,
            },
          }),
          200,
        );
      }
      if (request.url.path == '/api/admin/settings' &&
          request.method == 'PUT') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'settings': {
              'id': 'rest-1',
              'slug': 'bistro-delight',
              'nameEn': body['nameEn'] ?? 'Bistro Delight',
              'phoneNumber': body['phoneNumber'],
            },
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final api = ApiService(
      config: ApiConfig(baseUrl: 'https://menulix.netlify.app'),
      client: client,
    );
    final authRepo = AuthRepositoryImpl(
      firebaseAuthClient: fakeAuth,
      apiService: api,
    );
    final sessionVm = SessionViewModel(
      authRepository: authRepo,
      apiService: api,
    );
    sessionVm.onInit();

    if (authorized) {
      sessionVm.setAuthorizedSession(
        user: fakeAuth.currentUser!,
        verifiedSession: const AdminSessionModel(
          authenticated: true,
          restaurantId: 'rest-1',
          restaurantSlug: 'bistro-delight',
          adminUserId: 'admin-1',
          firebaseUid: 'uid-1',
          emailVerified: true,
        ),
      );
    } else {
      sessionVm.setPendingOnboarding(fakeAuth.currentUser!);
    }

    final adminRepo = AdminRepositoryImpl(apiService: api);
    final vm = DashboardViewModel(
      adminRepository: adminRepo,
      sessionViewModel: sessionVm,
    );
    Get.put<DashboardViewModel>(vm);
    return vm;
  }

  test('AdminStatisticsModel parses backend payload accurately', () {
    final model = AdminStatisticsModel.fromJson({
      'linkOpens': 120,
      'menuOpens': 95,
      'feedbackOpens': 18,
      'dailyOpens': [
        {'day': '2026-12-01', 'count': 30},
      ],
      'feedbackAverages': {
        'count': 5,
        'staffRating': 4.5,
        'serviceRating': 4.5,
        'hygieneRating': 4.5,
      },
      'menuCounts': {
        'sections': 2,
        'categories': 6,
        'items': 25,
        'activeItems': 22,
      },
    });

    expect(model.linkOpens, 120);
    expect(model.menuOpens, 95);
    expect(model.feedbackCount, 5);
    expect(model.averageOverallRating, 4.5);
    expect(model.activeItemsCount, 22);
    expect(model.dailyOpens.length, 1);
  });

  testWidgets('OwnerDashboardView displays loaded restaurant and stats',
      (tester) async {
    final vm = createDashboardVm(authorized: true);
    await vm.loadDashboardData();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const OwnerDashboardView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bistro Delight'), findsOneWidget);
    expect(find.text(AppStrings.quickActionQr), findsOneWidget);
    expect(find.text('195'), findsOneWidget);
    expect(find.text('38'), findsOneWidget);
  });

  testWidgets('QrCodeView displays real public menu URL and actions',
      (tester) async {
    final vm = createDashboardVm(authorized: true);
    await vm.loadDashboardData();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const QrCodeView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.qrTitle), findsOneWidget);
    expect(
      find.text('${ApiConfig.frontendUrl}/bistro-delight'),
      findsOneWidget,
    );
    expect(find.text(AppStrings.downloadQrButton), findsOneWidget);
    expect(find.text(AppStrings.shareQrButton), findsOneWidget);
  });

  testWidgets('AnalyticsView displays real backend statistics and breakdown',
      (tester) async {
    final vm = createDashboardVm(authorized: true);
    await vm.loadDashboardData();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AnalyticsView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.analyticsTitle), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
    expect(find.text('195'), findsOneWidget);
    expect(find.text(AppStrings.menuBreakdownTitle), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets(
      'RestaurantRegistrationView renders onboarding form for unlinked admin',
      (tester) async {
    createDashboardVm(authorized: false);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const RestaurantRegistrationView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.restaurantRegTitle), findsOneWidget);
    expect(find.text(AppStrings.restaurantNameLabel), findsOneWidget);
    expect(find.text(AppStrings.saveAndContinueButton), findsOneWidget);
    expect(find.text(AppStrings.restaurantRegPendingNotice), findsNothing);
  });
}
