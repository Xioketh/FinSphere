import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Feature Imports
import 'package:finsphere_mobile/features/chatbot/screens/chat_screen.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/state/auth_provider.dart';
import '../../../core/network/api_service.dart'; 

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
      // The body changes instantly based on the current index
      body: screens[currentIndex],
      
      // Floating Action Button for the Chatbot (Visible on all tabs!)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade900,
        child: const Icon(Icons.chat_bubble, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatScreen()),
          );
        },
      ),

      // The Material 3 Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(bottomNavIndexProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Locator'),
          NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'Compare'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Learn'),
        ],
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('FinSphere Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: aiDataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text('AI Engine Offline:\n$err', textAlign: TextAlign.center),
        ),
        data: (aiResult) {
          final profileType = aiResult['profile_type'] ?? 'Standard Profile';
          final recs = aiResult['recommendations'] as Map<String, dynamic>? ?? {};

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // AI Profile Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade900, Colors.blue.shade700],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI CLASSIFICATION',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      profileType.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Based on your profile, we recommend the following portfolio structure:',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Suggested Products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Render the recommended products
              _buildRecCard(Icons.savings, 'Savings Strategy', recs['savings']?.toString() ?? 'N/A'),
              _buildRecCard(Icons.lock_clock, 'Fixed Deposits', recs['fixed_deposits']?.toString() ?? 'N/A'),
              _buildRecCard(Icons.trending_up, 'Investments', recs['investments']?.toString() ?? 'N/A'),
              _buildRecCard(Icons.monetization_on, 'Credit & Loans', recs['loans']?.toString() ?? 'N/A'),
              
              // Add some bottom padding so the FAB doesn't cover the last card
              const SizedBox(height: 80), 
            ],
          );
        },
      ),
    );
  }

  Widget _buildRecCard(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade50,
          child: Icon(icon, color: Colors.blue.shade900),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}