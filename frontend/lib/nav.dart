import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'cubits/auth/auth_cubit.dart';
import 'cubits/auth/auth_state.dart';
import 'models/user_model.dart';
import 'screens/Activity/activity_page.dart';
import 'screens/Create/create_page.dart';
import 'screens/Explore/explore_page.dart';
import 'screens/Home/home.dart';
import 'screens/Profile/profile.dart';
import 'widgets/hamburger_menu.dart';

class Nav extends StatefulWidget {
  static const String id = 'nav';
  const Nav({super.key});

  @override
  State<Nav> createState() => _NavState();
}

class _NavState extends State<Nav> {
  int _selectedIndex = 0;
  FeedSection _currentSection = FeedSection.inUniversity;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onItemTap(int index) {
    setState(() => _selectedIndex = index);
  }

  void _onSectionChanged(FeedSection section) {
    setState(() => _currentSection = section);
  }

  List<Widget> get _pages => [
        Home(section: _currentSection),
        const Explore(),
        const Create(),
        const Activity(),
        const Profile(),
      ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ));

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'welcome', (_) => false);
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user =
              state is AuthAuthenticated ? state.user : null;

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: Colors.white,
            drawer: HamburgerMenu(
              currentSection: _currentSection,
              onSectionChanged: _onSectionChanged,
              user: user,
            ),
            appBar: _selectedIndex == 0
                ? _buildHomeAppBar(user)
                : null,
            body: _pages[_selectedIndex],
            bottomNavigationBar: _buildBottomNav(),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildHomeAppBar(AppUser? user) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.black),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: GestureDetector(
        onTap: () => _scaffoldKey.currentState?.openDrawer(),
        child: _SectionLabel(section: _currentSection),
      ),
      actions: [
        IconButton(
          icon: const FaIcon(FontAwesomeIcons.paperPlane,
              color: Colors.black, size: 20),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    const items = [
      BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: ''),
      BottomNavigationBarItem(
          icon: Icon(Icons.search),
          activeIcon: Icon(Icons.search),
          label: ''),
      BottomNavigationBarItem(
          icon: Icon(Icons.add_box_outlined),
          activeIcon: Icon(Icons.add_box),
          label: ''),
      BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.heart, size: 22),
          activeIcon: FaIcon(FontAwesomeIcons.solidHeart, size: 22),
          label: ''),
      BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: ''),
    ];

    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onItemTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey.shade400,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      elevation: 8,
      items: items,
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
          style: const TextStyle(
            fontFamily: 'Metropolis',
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: isInUni ? Colors.black : Colors.blue.shade600,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isInUni ? 'IN UNI' : 'BETWEEN',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.keyboard_arrow_down,
            size: 18, color: Colors.grey.shade500),
      ],
    );
  }
}
