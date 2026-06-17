import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Data Model
class Article {
  final String id;
  final String title;
  final String category;
  final String content;
  final int readTime;

  Article({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.readTime,
  });

  factory Article.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Article(
      id: doc.id,
      title: data['title'] ?? 'Untitled Article',
      category: data['category'] ?? 'General',
      content: data['content'] ?? 'No content available.',
      readTime: data['read_time'] ?? 5,
    );
  }
}

// 2. The StreamProvider
final educationStreamProvider = StreamProvider<List<Article>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore.collection('education_articles').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => Article.fromFirestore(doc)).toList();
  });
});