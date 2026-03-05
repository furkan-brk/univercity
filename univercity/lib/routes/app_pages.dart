import 'package:get/get.dart';
import 'package:unipp/features/auth/bindings/auth_binding.dart';
import 'package:unipp/features/auth/screens/email_auth_screen.dart';
import 'package:unipp/features/auth/screens/otp_screen.dart';
import 'package:unipp/features/auth/screens/university_link_screen.dart';
import 'package:unipp/features/auth/screens/welcome_screen.dart';
import 'package:unipp/features/gamification/screens/badges_screen.dart';
import 'package:unipp/features/gamification/screens/leaderboard_screen.dart';
import 'package:unipp/features/profile/screens/edit_profile_screen.dart';
import 'package:unipp/features/profile/screens/user_profile_screen.dart';
import 'package:unipp/nav.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = Routes.welcome;

  static final routes = [
    GetPage(
      name: Routes.welcome,
      page: () => const Welcome(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.emailAuth,
      page: () => const EmailAuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.otp,
      page: () => const OtpScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.universityLink,
      page: () => const UniversityLinkScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.nav,
      page: () => const Nav(),
    ),
    GetPage(
      name: Routes.editProfile,
      page: () => const EditProfile(),
    ),
    GetPage(
      name: Routes.userProfile,
      page: () => const UserProfileScreen(),
    ),
    GetPage(
      name: Routes.leaderboard,
      page: () => const LeaderboardScreen(),
    ),
    GetPage(
      name: Routes.badges,
      page: () => const BadgesScreen(),
    ),
  ];
}
