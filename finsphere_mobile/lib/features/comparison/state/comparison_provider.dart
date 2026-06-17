import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Data Model representing a Financial Product
class FinancialProduct {
  final String id;
  final String institution;
  final String category;
  final String productName;
  final double rate;
  final double minAmount;
  final int? tenureMonths;

  FinancialProduct({
    required this.id,
    required this.institution,
    required this.category,
    required this.productName,
    required this.rate,
    required this.minAmount,
    this.tenureMonths,
  });

  // Factory constructor to parse Firestore Documents smoothly
  factory FinancialProduct.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FinancialProduct(
      id: doc.id,
      institution: data['institution'] ?? 'Unknown Bank',
      category: data['category'] ?? 'savings',
      productName: data['product_name'] ?? 'Standard Product',
      rate: (data['rate'] as num).toDouble(),
      minAmount: (data['min_amount'] as num).toDouble(),
      tenureMonths: data['tenure_months'],
    );
  }
}

// 2. The StreamProvider listening directly to the Firestore collection
final comparisonStreamProvider = StreamProvider<List<FinancialProduct>>((ref) {
  final firestore = FirebaseFirestore.instance;
  
  // We stream the entire collection. Filtering by tab will happen inside the UI layer.
  return firestore.collection('comparisons').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => FinancialProduct.fromFirestore(doc)).toList();
  });
});