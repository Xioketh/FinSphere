import 'package:finsphere_mobile/features/auth/state/auth_provider.dart';
import 'package:finsphere_mobile/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// 1. Keep the provider the same
final profileDataProvider = StateProvider<Map<String, dynamic>>(
  (ref) => {'income': 50000.0, 'goal': 'emergency_fund', 'risk': 'low'},
);

// 2. Add a simple loading state provider to handle button presses smoothly
final profileLoadingProvider = StateProvider<bool>((ref) => false);

class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileDataProvider);
    final isLoading = ref.watch(profileLoadingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Financial Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Income: \$${profile['income'].toStringAsFixed(0)}'),
            // Fix Slider update pattern
            Slider(
              value: profile['income'],
              min: 10000,
              max: 500000,
              onChanged: isLoading 
                  ? null 
                  : (val) {
                      ref.read(profileDataProvider.notifier).state = {
                        ...profile,
                        'income': val,
                      };
                    },
            ),
            const SizedBox(height: 20),
            // Fix Dropdown update pattern
            DropdownButton<String>(
              value: profile['risk'],
              items: ['low', 'medium', 'high']
                  .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                  .toList(),
              onChanged: isLoading 
                  ? null 
                  : (val) {
                      ref.read(profileDataProvider.notifier).state = {
                        ...profile,
                        'risk': val!,
                      };
                    },
            ),
            const SizedBox(height: 40),
            // Updated button with loading states and debugging alerts
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final user = ref.read(authServiceProvider).currentUser;
                      
                      if (user == null) {
                        // Alert if the user session was dropped
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Error: No authenticated user session found!')),
                        );
                        return;
                      }

                      // Set loading state to true
                      ref.read(profileLoadingProvider.notifier).state = true;

                      try {
                        // Save to Firestore
                        await ref
                            .read(userServiceProvider)
                            .saveUserProfile(user, profile);

                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DashboardScreen(),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to save profile: $e')),
                          );
                        }
                      } finally {
                        // Ensure loading state resets if it fails
                        ref.read(profileLoadingProvider.notifier).state = false;
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Complete Setup'),
            ),
          ],
        ),
      ),
    );
  }
}