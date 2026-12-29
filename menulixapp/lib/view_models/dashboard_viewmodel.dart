import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/admin_statistics_model.dart';
import '../models/restaurant_model.dart';
import '../services/admin_repository.dart';
import '../services/api_config.dart';
import '../services/api_service.dart';
import '../views/app_routes.dart';
import 'session_viewmodel.dart';

/// Shared ViewModel for Phase 2 Owner Dashboard, Restaurant Registration,
/// QR Code, and Analytics screens.
class DashboardViewModel extends GetxController {
  DashboardViewModel({
    required AdminRepository adminRepository,
    required SessionViewModel sessionViewModel,
  })  : _adminRepository = adminRepository,
        _sessionViewModel = sessionViewModel;

  final AdminRepository _adminRepository;
  final SessionViewModel _sessionViewModel;

  // Restaurant & analytics state
  final Rxn<RestaurantModel> restaurant = Rxn<RestaurantModel>();
  final Rx<AdminStatisticsModel> statistics =
      AdminStatisticsModel.empty().obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString successMessage = RxnString();
  final RxInt currentTabIndex = 0.obs;

  // Restaurant Registration form state
  final TextEditingController restaurantNameController =
      TextEditingController();
  final TextEditingController contactPhoneController = TextEditingController();
  final RxnString restaurantNameError = RxnString();
  final RxnString selectedCuisine = RxnString();
  final RxnString selectedLocation = RxnString();

  static const List<String> cuisineOptions = [
    'Middle Eastern',
    'Mediterranean',
    'Italian',
    'Burgers & Grill',
    'Cafe & Bakery',
    'Asian',
    'Fast Casual',
    'Other',
  ];

  static const List<String> locationOptions = [
    'Erbil',
    'Sulaymaniyah',
    'Duhok',
    'Baghdad',
    'Basra',
    'Other',
  ];

  String get restaurantSlug =>
      restaurant.value?.slug.isNotEmpty == true
          ? restaurant.value!.slug
          : (_sessionViewModel.session.value?.restaurantSlug ?? '');

  String get restaurantName {
    final name = restaurant.value?.nameEn;
    if (name != null && name.isNotEmpty) return name;
    final slug = restaurantSlug;
    return slug.isNotEmpty ? slug : AppStrings.appName;
  }

  String get publicMenuUrl {
    final slug = restaurantSlug;
    if (slug.isEmpty) return ApiConfig.frontendUrl;
    return '${ApiConfig.frontendUrl}/$slug';
  }

  bool get isAuthorized =>
      _sessionViewModel.status.value == AuthStatus.authorized;

  bool get isPendingOnboarding =>
      _sessionViewModel.status.value == AuthStatus.pendingOnboarding;

  @override
  void onInit() {
    super.onInit();
    if (isAuthorized) {
      loadDashboardData();
    }
  }

  Future<void> loadDashboardData() async {
    if (!isAuthorized) return;
    final slug = _sessionViewModel.session.value?.restaurantSlug;
    if (slug == null || slug.isEmpty) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final results = await Future.wait<dynamic>([
        _adminRepository.fetchRestaurantBootstrap(slug),
        _adminRepository.fetchStatistics(),
      ]);

      final loadedRestaurant = results[0] as RestaurantModel;
      final loadedStats = results[1] as AdminStatisticsModel;

      restaurant.value = loadedRestaurant;
      statistics.value = loadedStats;

      if (restaurantNameController.text.isEmpty) {
        restaurantNameController.text = loadedRestaurant.nameEn;
      }
      if (contactPhoneController.text.isEmpty &&
          loadedRestaurant.phoneNumber != null) {
        contactPhoneController.text = loadedRestaurant.phoneNumber!;
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshStatistics() async {
    if (!isAuthorized) return;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      statistics.value = await _adminRepository.fetchStatistics();
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveRestaurantProfile() async {
    if (isSaving.value) return;

    final name = restaurantNameController.text.trim();
    if (name.isEmpty || name.length < 2) {
      restaurantNameError.value = AppStrings.restaurantNameRequiredError;
      return;
    }
    restaurantNameError.value = null;
    errorMessage.value = null;
    successMessage.value = null;

    isSaving.value = true;
    try {
      if (isAuthorized) {
        final updated = await _adminRepository.updateRestaurantSettings(
          nameEn: name,
          phoneNumber: contactPhoneController.text,
        );
        restaurant.value = updated;
        successMessage.value = AppStrings.restaurantSavedMessage;
        if (Get.key.currentState != null) {
          Get.offAllNamed<void>(AppRoutes.dashboard);
        }
        return;
      }

      // First-time restaurant registration for newly signed-up Firebase users
      final user = _sessionViewModel.firebaseUser.value;
      final result = await _adminRepository.registerRestaurant(
        nameEn: name,
        phoneNumber: contactPhoneController.text,
      );

      restaurant.value = result.restaurant;
      if (user != null) {
        _sessionViewModel.setAuthorizedSession(
          user: user,
          verifiedSession: result.session,
          restaurantInfo: result.restaurant,
        );
      }
      successMessage.value = AppStrings.restaurantSavedMessage;
      await loadDashboardData();
      if (Get.key.currentState != null) {
        Get.offAllNamed<void>(AppRoutes.dashboard);
      }
    } on ApiException catch (e) {
      // Handle 409 duplicate registration by restoring existing restaurant
      if (e.errorCode == 'RESTAURANT_ALREADY_REGISTERED' ||
          e.statusCode == 409) {
        final restored = await _sessionViewModel.revalidateCurrentUser(
          forceRefreshToken: true,
        );
        if (restored == AuthStatus.authorized) {
          await loadDashboardData();
          if (Get.key.currentState != null) {
            Get.offAllNamed<void>(AppRoutes.dashboard);
          }
          return;
        }
      }
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isSaving.value = false;
    }
  }

  void onBottomNavTap(int index) {
    currentTabIndex.value = index;
    switch (index) {
      case 0:
        break;
      case 1:
        // Menu management screens arrive in Phase 3.
        Get.snackbar(
          AppStrings.navMenu,
          'Menu management will be added in Phase 3.',
          snackPosition: SnackPosition.BOTTOM,
        );
        currentTabIndex.value = 0;
        break;
      case 2:
        Get.toNamed<void>(AppRoutes.analytics);
        currentTabIndex.value = 0;
        break;
      case 3:
        Get.toNamed<void>(AppRoutes.restaurantRegistration);
        currentTabIndex.value = 0;
        break;
    }
  }

  void goToQrCode() => Get.toNamed<void>(AppRoutes.qrCode);
  void goToAnalytics() => Get.toNamed<void>(AppRoutes.analytics);
  void goToRestaurantProfile() =>
      Get.toNamed<void>(AppRoutes.restaurantRegistration);

  Future<void> logout() async {
    await _sessionViewModel.logout();
    Get.offAllNamed<void>(AppRoutes.login);
  }

  @override
  void onClose() {
    restaurantNameController.dispose();
    contactPhoneController.dispose();
    super.onClose();
  }
}
