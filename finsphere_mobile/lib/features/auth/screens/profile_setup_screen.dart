import 'package:finsphere_mobile/features/auth/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';

// 1. Keep the provider the same
final profileDataProvider = StateProvider<Map<String, dynamic>>(
  (ref) => {'income': 268517.0, 'goal': 'emergency_fund', 'risk': 'medium'},
);

// 2. Add a simple loading state provider to handle button presses smoothly
final profileLoadingProvider = StateProvider<bool>((ref) => false);

class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key});

  String formatCurrency(num amount) {
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '\$${amount.toInt().toString().replaceAllMapped(reg, (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileDataProvider);
    final isLoading = ref.watch(profileLoadingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.logoBackground,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            'F',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'FinSphere',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryCyan.withOpacity(0.5),
                      ),
                    ),
                    child: const Text(
                      'Secure AI Banking',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // Title
              const Text(
                'Financial Profile',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Help the AI tailor the best financial\nstrategies for you.',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),

              // Annual Income Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.inputBackground, width: 2),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Annual Income',
                          style: TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          formatCurrency(profile['income']),
                          style: const TextStyle(
                            color: Color(0xFF00E676), // Bright Green from design
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.primaryCyan,
                        inactiveTrackColor: AppColors.inputBackground,
                        thumbColor: Colors.white,
                        overlayColor: AppColors.primaryCyan.withOpacity(0.2),
                        trackHeight: 6.0,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 10.0, elevation: 4.0),
                      ),
                      child: Slider(
                        value: (profile['income'] as num).toDouble(),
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
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Savings Goal
              const Text(
                'Savings Goal',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _goalOptions
                    .map(
                      (goal) => _buildGoalButton(
                        context,
                        ref,
                        profile,
                        goal['label'] as String,
                        goal['value'] as String,
                        goal['icon'] as IconData,
                        isLoading,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 32),

              // Risk Preference
              const Text(
                'Risk Preference',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildRiskButton(context, ref, profile, 'Low', 'low', isLoading),
                  const SizedBox(width: 12),
                  _buildRiskButton(context, ref, profile, 'Medium', 'medium', isLoading),
                  const SizedBox(width: 12),
                  _buildRiskButton(context, ref, profile, 'High', 'high', isLoading),
                ],
              ),
              const SizedBox(height: 48),

              // Complete Setup Button
              PrimaryButton(
                text: 'Complete Setup',
                isLoading: isLoading,
                onPressed: () async {
                  final user = ref.read(authServiceProvider).currentUser;

                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Error: No authenticated user session found!')),
                    );
                    return;
                  }

                  ref.read(profileLoadingProvider.notifier).state = true;

                  try {
                    await ref
                        .read(userServiceProvider)
                        .saveUserProfile(user, profile);

                    if (context.mounted) {
                      ref.invalidate(userProfileStatusProvider(user.uid));
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save profile: $e')),
                      );
                    }
                  } finally {
                    ref.read(profileLoadingProvider.notifier).state = false;
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static final List<Map<String, Object>> _goalOptions = [
    {'label': 'Emergency Fund',  'value': 'emergency_fund',  'icon': Icons.shield_outlined},
    {'label': 'Buy a Car',       'value': 'buy_a_car',       'icon': Icons.directions_car_outlined},
    {'label': 'Education',       'value': 'education',       'icon': Icons.school_outlined},
    {'label': 'Wealth Building', 'value': 'wealth_building', 'icon': Icons.trending_up},
    {'label': 'Retirement',      'value': 'retirement',      'icon': Icons.beach_access_outlined},
  ];

  Widget _buildGoalButton(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> profile,
    String label,
    String value,
    IconData icon,
    bool isLoading,
  ) {
    final isSelected = profile['goal'] == value;
    return GestureDetector(
      onTap: isLoading
          ? null
          : () {
              ref.read(profileDataProvider.notifier).state = {
                ...profile,
                'goal': value,
              };
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryCyan : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.primaryCyan : AppColors.inputBackground,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryCyan.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.textDark : AppColors.textLight,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskButton(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> profile,
    String label,
    String value,
    bool isLoading,
  ) {
    final isSelected = profile['risk'] == value;
    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
                ref.read(profileDataProvider.notifier).state = {
                  ...profile,
                  'risk': value,
                };
              },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryCyan : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? AppColors.primaryCyan : AppColors.inputBackground,
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryCyan.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}