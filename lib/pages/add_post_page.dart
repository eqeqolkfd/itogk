import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../firestore_service.dart';

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _addPost() async {
    setState(() => _loading = true);
    try {
      final user = _auth.currentUser;
      final email = user?.email;
      if (email == null) {
        throw Exception('Пользователь не авторизован');
      }

      final title = _titleController.text.trim();
      final text = _textController.text.trim();
      final imageUrl =
          _imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim();

      if (title.isEmpty || text.isEmpty) {
        throw Exception('Заголовок и текст обязательны');
      }

      await _firestoreService.addPost(
        title: title,
        text: text,
        authorEmail: email,
        imageUrl: imageUrl,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        _showError(e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ошибка'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить пост')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Заголовок'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _textController,
                decoration: const InputDecoration(labelText: 'Текст'),
                minLines: 3,
                maxLines: 6,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _imageUrlController,
                decoration:
                    const InputDecoration(labelText: 'Картинка (URL, необязательно)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _addPost,
                  child: Text(_loading ? 'Добавление...' : 'Добавить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

