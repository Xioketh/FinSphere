import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/comparison_provider.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch our real-time database stream
    final comparisonAsync = ref.watch(comparisonStreamProvider);

    return DefaultTabController(
      length: 3, // Three main financial categories
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Compare Rates'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.lock_clock), text: 'Fixed Deposits'),
              Tab(icon: Icon(Icons.savings), text: 'Savings Accounts'),
              Tab(icon: Icon(Icons.monetization_on), text: 'Loans'),
            ],
          ),
        ),
        body: comparisonAsync.when(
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
                  products.where((p) => p.category == 'fixed_deposit').toList(),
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
    );
  }

  // Helper method to build a clean, unified card layout list
  Widget _buildProductList(List<FinancialProduct> filteredProducts) {
    if (filteredProducts.isEmpty) {
      return const Center(
        child: Text(
          'No active rates listed for this category.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final product = filteredProducts[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.institution,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${product.rate}% p.a.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  product.productName,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Min. Deposit: LKR ${product.minAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (product.tenureMonths != null)
                      Text(
                        'Tenure: ${product.tenureMonths} Months',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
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
