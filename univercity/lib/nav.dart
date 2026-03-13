import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/features/activity/screens/activity_screen.dart';
import 'package:unipp/features/create/screens/create_screen.dart';
import 'package:unipp/features/explore/screens/explore_screen.dart';
import 'package:unipp/features/feed/screens/home_screen.dart';
import 'package:unipp/features/profile/screens/profile_screen.dart';
import 'package:unipp/shared/widgets/hamburger_menu.dart';

class Nav extends StatefulWidget {
  static const String id = 'nav';
  const Nav({super.key});

  @override
  State<Nav> createState() => _NavState();
}

class _NavState extends State<Nav> {
  late int _selectedIndex;
  late FeedSection _currentSection;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<CurvedNavigationBarState> _navBarKey =
      GlobalKey<CurvedNavigationBarState>();
  late final AuthController _authController;
  late final Worker _logoutWorker;

  @override
  void initState() {
    super.initState();
    _selectedIndex = 0;
    _currentSection = FeedSection.inUniversity;
    _authController = Get.find<AuthController>();

    // BUG #8 FIX: Set platform config once in initState, not in build()
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.white,
      statusBarIconBrightness: Brightness.dark,
    ));

    _logoutWorker = ever(_authController.user, (AppUser? user) {
      if (user == null) {
        // Defer navigation to avoid conflicts with synchronous Obx rebuilds
        // triggered by the same user.value change.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.offAllNamed(Routes.welcome);
        });
      }
    });
  }

  @override
  void dispose() {
    _logoutWorker.dispose();
    super.dispose();
  }

  void _onSectionChanged(FeedSection section) {
    setState(() => _currentSection = section);
  }

  // Stable page references for Explore, Create, Activity, Profile
  // Home depends on _currentSection, so it's rebuilt when section changes
  static const _explore = Explore();
  static const _create = Create();
  static const _activity = Activity();
  static const _profile = Profile();

  List<Widget> get _pages => [
        Home(section: _currentSection),
        _explore,
        _create,
        _activity,
        _profile,
      ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = _authController.user.value;

      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.scaffoldBg,
        drawer: HamburgerMenu(
          currentSection: _currentSection,
          onSectionChanged: _onSectionChanged,
          user: user,
        ),
        appBar: _selectedIndex == 0 ? _buildHomeAppBar(user) : null,
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: _buildCurvedNav(),
      );
    });
  }

  PreferredSizeWidget _buildHomeAppBar(AppUser? user) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      leading: IconButton(
        tooltip: 'Menüyü aç',
        icon: const Icon(Icons.menu, color: AppColors.darkText,
            semanticLabel: 'Menü'),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: GestureDetector(
        onTap: () => _scaffoldKey.currentState?.openDrawer(),
        child: _SectionLabel(section: _currentSection),
      ),
      actions: [
        // Blog shortcut — Nallagram gradient circle button
        Semantics(
          label: 'Blog',
          button: true,
          child: GestureDetector(
            onTap: () => Get.toNamed(Routes.blog),
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: AppColors.instagramGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.notes_rounded,
                  color: AppColors.onPrimary, size: 18,
                  semanticLabel: 'Blog'),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Mesajlar',
          icon: const FaIcon(FontAwesomeIcons.paperPlane,
              color: AppColors.darkText, size: 20),
          onPressed: () => Get.toNamed(Routes.chat),
        ),
      ],
    );
  }

  Widget _buildCurvedNav() {
    final r = AppResponsive.of(context);
    final iconSize = r.navIconSize;
    final heartSize = r.scale(22);
    return CurvedNavigationBar(
      key: _navBarKey,
      index: _selectedIndex,
      height: r.scale(55),
      color: AppColors.white,
      backgroundColor: AppColors.scaffoldBg,
      buttonBackgroundColor: AppColors.primaryLight,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      items: [
        Icon(Icons.home, color: AppColors.darkText, size: iconSize,
            semanticLabel: 'Ana sayfa'),
        Icon(Icons.search, color: AppColors.darkText, size: iconSize,
            semanticLabel: 'Keşfet'),
        Icon(Icons.add_circle_outline, color: AppColors.darkText, size: iconSize,
            semanticLabel: 'Gönderi oluştur'),
        FaIcon(FontAwesomeIcons.heart, color: AppColors.darkText, size: heartSize,
            semanticLabel: 'Bildirimler'),
        Icon(Icons.person_outline, color: AppColors.darkText, size: iconSize,
            semanticLabel: 'Profil'),
      ],
      onTap: (index) => setState(() => _selectedIndex = index),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final FeedSection section;
  const _SectionLabel({required this.section});

  @override
  Widget build(BuildContext context) {
    final isInUni = section == FeedSection.inUniversity;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isInUni ? 'Akış' : 'Gündem',
          style: AppTextStyles.navTitle.copyWith(color: AppColors.darkText),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isInUni ? AppColors.secondary : AppColors.accent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isInUni ? 'IN UNI' : 'BETWEEN',
            style: AppTextStyles.badge,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.keyboard_arrow_down,
            size: 18, color: AppColors.textTertiary),
      ],
    );
  }
}
