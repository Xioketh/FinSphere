import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Feature Imports
import 'package:finsphere_mobile/features/chatbot/screens/chat_screen.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/state/auth_provider.dart';
import '../../../core/network/api_service.dart'; 
import '../../../core/theme/app_colors.dart';

// Placeholders / Other Tabs
import '../../locator/screens/map_screen.dart';
import '../../comparison/screens/comparison_screen.dart';
import '../../education/screens/education_screen.dart';

// ------------------------------------------------------------------
// 1. STATE PROVIDERS
// ------------------------------------------------------------------

// Provider to track the active bottom navigation tab
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

// Provider that orchestrates the AI data fetch
final aiRecommendationsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final user = ref.read(authServiceProvider).currentUser;
  if (user == null) throw Exception("User not authenticated");

  // Fetch the user's profile from Firestore
  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();
      
  // SAFETY CHECK: Ensure the document actually exists before casting
  if (!userDoc.exists || userDoc.data() == null) {
    throw Exception("User profile not found in database.");
  }
  
  final data = userDoc.data()!;

  // Pipe that data into your Python ML Engine
  final apiService = ApiService();
  return await apiService.getRecommendations(
    income: (data['income'] as num).toDouble(),
    goal: data['savings_goal'] ?? 'General Savings', 
    risk: data['risk_preference'] ?? 'Moderate',     
  );
});

// ------------------------------------------------------------------
// 2. THE NAVIGATION SHELL (Main Dashboard)
// ------------------------------------------------------------------
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    // The screens that correspond to each tab
    final screens = [
      const HomeSummaryTab(),   // Tab 0: AI Recommendations
      const MapScreen(),        // Tab 1: Google Maps
      const ComparisonScreen(), // Tab 2: Rates & Data
      const EducationScreen(),  // Tab 3: Articles
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      // The body changes instantly based on the current index
      body: screens[currentIndex],
      
      // Floating Action Button for the Chatbot (Visible on all tabs!)
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryCyan,
        shape: const CircleBorder(),
        elevation: 6,
        child: const Icon(Icons.chat, color: AppColors.textDark),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatScreen()),
          );
        },
      ),

      // The Material 3 Navigation Bar
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primaryCyan.withOpacity(0.15),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: AppColors.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold);
            }
            return const TextStyle(color: AppColors.textLight, fontSize: 12, fontWeight: FontWeight.normal);
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.primaryCyan);
            }
            return const IconThemeData(color: AppColors.textLight);
          }),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            ref.read(bottomNavIndexProvider.notifier).state = index;
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.location_on_outlined), selectedIcon: Icon(Icons.location_on), label: 'Locator'),
            NavigationDestination(icon: Icon(Icons.compare_arrows_outlined), selectedIcon: Icon(Icons.compare_arrows), label: 'Compare'),
            NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Learn'),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// 3. THE HOME TAB (AI Recommendations UI)
// ------------------------------------------------------------------
class HomeSummaryTab extends ConsumerWidget {
  const HomeSummaryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiDataAsync = ref.watch(aiRecommendationsProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 0.9,
          colors: [
            Color(0xFFE0FCFF), // Light cyan glow
            Colors.white,
          ],
          stops: [0.0, 0.5],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
           backgroundColor: Colors.transparent,
           elevation: 0,
           leadingWidth: 64,
          //  leading: Padding(
          //    padding: const EdgeInsets.only(left: 16.0, top: 8, bottom: 8),
          //    child: CircleAvatar(
          //      backgroundColor: AppColors.logoBackground,
          //      child: IconButton(
          //        padding: EdgeInsets.zero,
          //        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          //        onPressed: () {
          //          if (Navigator.canPop(context)) Navigator.pop(context);
          //        },
          //      ),
          //    ),
          //  ),
           title: Row(
             children: [
               const CircleAvatar(
                 backgroundColor: AppColors.logoBackground,
                 radius: 18,
                 child: Text('F', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
               ),
               const SizedBox(width: 12),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('FinSphere Hub', style: TextStyle(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
                   const Text('AI-powered portfolio guidance', style: TextStyle(color: AppColors.textLight, fontSize: 12)),
                 ],
               ),
             ],
           ),
           actions: [
             Padding(
               padding: const EdgeInsets.only(right: 16.0, top: 8, bottom: 8),
               child: CircleAvatar(
                 backgroundColor: AppColors.primaryCyan.withOpacity(0.15),
                 child: IconButton(
                   padding: EdgeInsets.zero,
                   icon: const Icon(Icons.logout, color: AppColors.textDark, size: 20),
                   onPressed: () => ref.read(authServiceProvider).signOut(),
                 ),
               ),
             ),
           ],
        ),
        body: aiDataAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan)),
          error: (err, stack) => Center(
            child: Text('AI Engine Offline:\n$err', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDark)),
          ),
          data: (aiResult) {
            final profileType = aiResult['profile_type'] ?? 'Standard Profile';
            final recs = aiResult['recommendations'] as Map<String, dynamic>? ?? {};

            return ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                // AI Profile Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.logoBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI CLASSIFICATION',
                        style: TextStyle(
                          color: AppColors.primaryCyan,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        profileType.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Based on your profile, we recommend the\nfollowing portfolio structure:',
                        style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Suggested Products',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      '4 tailored options',
                      style: TextStyle(fontSize: 12, color: AppColors.textLight),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Render the recommended products
                _buildRecCard(Icons.savings_outlined, 'SAVINGS STRATEGY', recs['savings']?.toString() ?? 'N/A'),
                _buildRecCard(Icons.access_time, 'FIXED DEPOSITS', recs['fixed_deposits']?.toString() ?? 'N/A'),
                _buildRecCard(Icons.insights, 'INVESTMENTS', recs['investments']?.toString() ?? 'N/A'),
                _buildRecCard(Icons.monetization_on_outlined, 'CREDIT & LOANS', recs['loans']?.toString() ?? 'N/A'),
                
                // Add some bottom padding so the FAB doesn't cover the last card
                const SizedBox(height: 100), 
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryCyan.withOpacity(0.15),
              child: Icon(icon, color: AppColors.textDark, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11, 
                      color: AppColors.textLight,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            // const Icon(Icons.chevron_right, color: AppColors.iconColor),
          ],
        ),
      ),
    );
  }
}
