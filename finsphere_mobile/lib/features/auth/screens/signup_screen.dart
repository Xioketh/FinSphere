import 'package:finsphere_mobile/features/auth/screens/profile_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Inside signup_screen.dart, update the _handleSignup method:
Future<void> _handleSignup() async {
  print('--- DEBUG: Initiating Signup ---');
  try {
    final authService = ref.read(authServiceProvider);
    print('--- DEBUG: Calling Firebase... ---');
    
    // Storing the credential to verify it actually returns something
    final userCredential = await authService.signUpWithEmailPassword(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    
    print('--- DEBUG: Firebase returned SUCCESS for: ${userCredential.user?.email} ---');

    if (mounted) {
      print('--- DEBUG: Navigating to Profile Setup ---');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
      );
    }
  } on Exception catch (e) {
    // Specifically catching and printing the raw exception to the terminal
    print('--- DEBUG FIREBASE EXCEPTION: $e ---');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  } catch (e) {
    print('--- DEBUG UNKNOWN ERROR: $e ---');
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            ElevatedButton(onPressed: _handleSignup, child: const Text('Register')),
          ],
        ),
      ),
    );
  }
}