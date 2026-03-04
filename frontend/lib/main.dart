import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/service_locator.dart';
import 'cubits/auth/auth_cubit.dart';
import 'cubits/auth/auth_state.dart';
import 'nav.dart';
import 'screens/Authenticate/welcome_screen.dart';
import 'screens/Authenticate/email_auth_screen.dart';
import 'screens/Authenticate/otp_screen.dart';
import 'screens/Authenticate/university_link_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await setupServiceLocator();
  runApp(const UniApp());
}

class UniApp extends StatelessWidget {
  const UniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit()..checkSession(),
      child: MaterialApp(
        title: 'UniApp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
          useMaterial3: true,
          fontFamily: 'Metropolis',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            foregroundColor: Colors.black,
          ),
          scaffoldBackgroundColor: Colors.white,
        ),
        home: const _AuthGate(),
        routes: {
          Welcome.id: (_) => const Welcome(),
          EmailAuthScreen.id: (_) => const EmailAuthScreen(),
          OtpScreen.id: (_) => const OtpScreen(),
          UniversityLinkScreen.id: (_) => const UniversityLinkScreen(),
          Nav.id: (_) => const Nav(),
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is AuthAuthenticated) return const Nav();
        return const Welcome();
      },
    );
  }
}
