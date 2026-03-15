import 'package:get/get.dart';

// Onboarding Flow
import '../modules/splash/views/splash_view.dart';
import '../modules/splash/bindings/splash_binding.dart';

import '../modules/theme_selection/views/theme_selection_view.dart';
import '../modules/theme_selection/bindings/theme_selection_binding.dart';

import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';

import '../modules/welcome/views/welcome_view.dart';
import '../modules/welcome/bindings/welcome_binding.dart';

import '../modules/church_discovery/views/church_discovery_view.dart';
import '../modules/church_discovery/bindings/church_discovery_binding.dart';

import '../modules/church_setup/views/church_setup_view.dart';
import '../modules/church_setup/bindings/church_setup_binding.dart';

import '../modules/pricing_plans/views/pricing_plans_view.dart';
import '../modules/pricing_plans/bindings/pricing_plans_binding.dart';

// Authentication
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/verify_otp_view.dart';
import '../modules/auth/bindings/auth_binding.dart';

// Main App
import '../modules/main_layout/views/main_layout_view.dart';
import '../modules/main_layout/bindings/main_layout_binding.dart';

import '../modules/church/views/church_view.dart';
import '../modules/church/bindings/church_binding.dart';

import '../modules/content/views/content_view.dart';
import '../modules/content/bindings/content_binding.dart';

import '../modules/profile/views/profile_view.dart';
import '../modules/profile/bindings/profile_binding.dart';

import '../modules/bible/views/bible_view.dart';
import '../modules/bible/bindings/bible_binding.dart';
import '../modules/chat/views/chat_view.dart';
import '../modules/chat/bindings/chat_binding.dart';
import '../modules/events/views/events_view.dart';
import '../modules/events/bindings/events_binding.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/notifications/bindings/notifications_binding.dart';
import '../modules/donate/views/donate_view.dart';
import '../modules/donate/bindings/donate_binding.dart';
import '../modules/testimonies/views/testimonies_view.dart';
import '../modules/testimonies/bindings/testimonies_binding.dart';
import '../modules/commissions/views/commissions_view.dart';
import '../modules/commissions/bindings/commissions_binding.dart';

import 'app_routes.dart';

/// Application Pages Configuration
class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    // Splash
    GetPage(
      name: AppRoutes.initial,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),

    // Onboarding Flow
    GetPage(
      name: AppRoutes.themeSelection,
      page: () => const ThemeSelectionView(),
      binding: ThemeSelectionBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeView(),
      binding: WelcomeBinding(),
    ),
    GetPage(
      name: AppRoutes.churchDiscovery,
      page: () => const ChurchDiscoveryView(),
      binding: ChurchDiscoveryBinding(),
    ),
    GetPage(
      name: AppRoutes.churchSetup,
      page: () => const ChurchSetupView(),
      binding: ChurchSetupBinding(),
    ),
    GetPage(
      name: AppRoutes.pricingPlans,
      page: () => const PricingPlansView(),
      binding: PricingPlansBinding(),
    ),

    // Authentication
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.verifyOtp,
      page: () => const VerifyOtpView(),
      binding: AuthBinding(),
    ),

    // Main Layout (with bottom navigation)
    GetPage(
      name: AppRoutes.home,
      page: () => const MainLayoutView(),
      binding: MainLayoutBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainLayoutView(),
      binding: MainLayoutBinding(),
    ),

    // Church
    GetPage(
      name: AppRoutes.church,
      page: () => const ChurchView(),
      binding: ChurchBinding(),
    ),

    // Content
    GetPage(
      name: AppRoutes.content,
      page: () => const ContentView(),
      binding: ContentBinding(),
    ),
    GetPage(
      name: AppRoutes.contentList,
      page: () => const ContentView(),
      binding: ContentBinding(),
    ),

    // Profile
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),

    // Active feature routes
    GetPage(
      name: AppRoutes.chatRooms,
      page: () => const ChatView(),
      binding: ChatBinding(),
    ),
    GetPage(
      name: AppRoutes.events,
      page: () => const EventsView(),
      binding: EventsBinding(),
    ),

    // Bible
    GetPage(
      name: AppRoutes.bible,
      page: () => const BibleView(),
      binding: BibleBinding(),
    ),

    GetPage(
      name: AppRoutes.donate,
      page: () => const DonateView(),
      binding: DonateBinding(),
    ),
    GetPage(
      name: AppRoutes.testimonies,
      page: () => const TestimoniesView(),
      binding: TestimoniesBinding(),
    ),
    GetPage(
      name: AppRoutes.commissions,
      page: () => const CommissionsView(),
      binding: CommissionsBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),

    // TODO: Add other routes as modules are created
  ];
}
