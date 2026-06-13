import 'package:finsphere_mobile/features/auth/screens/profile_setup_screen.dart';
import 'package:finsphere_mobile/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'features/auth/state/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
// TODO: Replace this with your real dashboard/home screen import later.
// import 'features/dashboard/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: FinSphereApp()));
}

class FinSphereApp extends StatelessWidget {
  const FinSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinSphere',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text(
            'Authentication error:\n$error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }

        final hasCompletedSetup = ref.watch(
          userProfileStatusProvider(user.uid),
        );

        return hasCompletedSetup.when(
          loading: () => const CircularProgressIndicator(),
          error: (e, st) => Text('Error: $e'),
          data: (hasProfile) {
            if (!hasProfile) {
              // 3. Logged in, but NO profile -> Go to Setup
              return const ProfileSetupScreen();
            }

            // 4. Logged in AND has a profile -> Go to Home
            return const DashboardScreen();
          },
        );
      },
    );
  }
}
