import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/education_provider.dart';
import 'article_detail_screen.dart';

class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articlesAsync = ref.watch(educationStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Education Hub'),
      ),
      body: articlesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (articles) {
          if (articles.isEmpty) {
            return const Center(child: Text('No articles available yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                clipBehavior: Clip.antiAlias, // Ensures the ripple effect stays inside the rounded corners
                child: InkWell(
                  // 1. The Navigation Trigger
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ArticleDetailScreen(article: article),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.category.toUpperCase(),
                          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          article.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.menu_book, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('${article.readTime} min read', style: const TextStyle(color: Colors.grey)),
                            const Spacer(),
                            const Text('Read More', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
                            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.blue),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}