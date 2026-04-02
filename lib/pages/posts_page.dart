import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../firestore_service.dart';

class PostsPage extends StatelessWidget {
  PostsPage({super.key});

  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _formatCreatedAt(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) {
      // Без intl: просто обрезаем строковое представление.
      final s = value.toDate().toString();
      return s.length > 16 ? s.substring(0, 16) : s;
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Посты'),
        actions: [
          IconButton(
            onPressed: () async {
              await _auth.signOut();
              // Возвращаем на авторизацию после выхода.
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/posts/add');
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _firestoreService.postsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Постов пока нет'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final title = (data['title'] ?? '').toString();
              final text = (data['text'] ?? '').toString();
              final authorEmail = (data['authorEmail'] ?? '').toString();
              final createdAt = _formatCreatedAt(data['createdAt']);
              final imageUrl = (data['imageUrl'] ?? '').toString();

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(text),
                      const SizedBox(height: 8),
                      Text(
                        'Автор: $authorEmail',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (createdAt.isNotEmpty)
                        Text(
                          'Дата: $createdAt',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      if (imageUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Картинка: $imageUrl',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed(
                                '/posts/edit',
                                arguments: doc.id,
                              );
                            },
                            child: const Text('Изменить'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('Удалить пост?'),
                                    content:
                                        const Text('Это действие нельзя отменить.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: const Text('Отмена'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        child: const Text('Удалить'),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (ok != true) return;
                              await _firestoreService.deletePost(doc.id);
                            },
                            child: const Text('Удалить'),
                          ),
                        ],
                      ),
                    ],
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

