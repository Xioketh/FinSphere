import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/comparison_provider.dart';
import '../../../core/theme/app_colors.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch our real-time database stream
    final comparisonAsync = ref.watch(comparisonStreamProvider);

    return DefaultTabController(
      length: 3, // Three main financial categories
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: AppColors.primaryBlue,
          shape: const CircleBorder(),
          elevation: 4,
          child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
        ),
        body: Stack(
          children: [
            // Top background gradient
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 300,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryCyan.withOpacity(0.15),
                      AppColors.background.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Custom App Bar
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      top: 16.0,
                      bottom: 24.0,
                    ),
                    child: Row(
                      children: [
                        // Container(
                        //   decoration: const BoxDecoration(
                        //     color: AppColors.logoBackground,
                        //     shape: BoxShape.circle,
                        //   ),
                        //   child: IconButton(
                        //     icon: const Icon(Icons.arrow_back, color: Colors.white),
                        //     onPressed: () => Navigator.pop(context),
                        //   ),
                        // ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Compare Rates',
                                style: TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'Find the best fixed deposit offers',
                                style: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Container(
                        //   decoration: BoxDecoration(
                        //     color: AppColors.background,
                        //     shape: BoxShape.circle,
                        //     border: Border.all(
                        //       color: AppColors.inputBackground,
                        //       width: 1.5,
                        //     ),
                        //   ),
                        //   child: IconButton(
                        //     icon: const Icon(Icons.tune, color: AppColors.textLight),
                        //     onPressed: () {},
                        //   ),
                        // ),
                      ],
                    ),
                  ),

                  // Custom Tab Bar
                  Builder(
                    builder: (context) {
                      final tabController = DefaultTabController.of(context);
                      return AnimatedBuilder(
                        animation: tabController,
                        builder: (context, _) {
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: [
                                _buildCustomTab(
                                  title: 'Fixed\nDeposits',
                                  icon: Icons.pie_chart_outline,
                                  index: 0,
                                  tabController: tabController,
                                ),
                                const SizedBox(width: 12),
                                _buildCustomTab(
                                  title: 'Savings\nAccounts',
                                  icon: Icons.adjust,
                                  index: 1,
                                  tabController: tabController,
                                ),
                                const SizedBox(width: 12),
                                _buildCustomTab(
                                  title: 'Loans',
                                  icon: Icons.attach_money,
                                  index: 2,
                                  tabController: tabController,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // TabBarView
                  Expanded(
                    child: comparisonAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Center(
                        child: Text(
                          'Error loading market data:\n$err',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      data: (products) {
                        return TabBarView(
                          children: [
                            // Tab 1: Fixed Deposits
                            _buildProductList(
                              products
                                  .where((p) => p.category == 'fixed_deposit')
                                  .toList(),
                            ),
                            // Tab 2: Savings Accounts
                            _buildProductList(
                              products.where((p) => p.category == 'savings').toList(),
                            ),
                            // Tab 3: Loans
                            _buildProductList(
                              products.where((p) => p.category == 'loan').toList(),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTab({
    required String title,
    required IconData icon,
    required int index,
    required TabController tabController,
  }) {
    final isSelected = tabController.index == index;
    return GestureDetector(
      onTap: () => tabController.animateTo(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryCyan.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.inputBackground,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.textDark : AppColors.textLight,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                height: 1.2,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.textDark : AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a clean, unified card layout list
  Widget _buildProductList(List<FinancialProduct> filteredProducts) {
    if (filteredProducts.isEmpty) {
      return const Center(
        child: Text(
          'No active rates listed for this category.',
          style: TextStyle(color: AppColors.textLight),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final product = filteredProducts[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16.0),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.textLight.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.institution,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.productName,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F9F1), // Light mint green
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${product.rate}% p.a.',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10C68F), // Mint green
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Divider(height: 1, color: AppColors.inputBackground),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Min. Deposit: LKR ${product.minAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                    if (product.tenureMonths != null)
                      Text(
                        'Tenure: ${product.tenureMonths} Months',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
