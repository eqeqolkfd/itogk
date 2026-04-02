import 'package:flutter/material.dart';

import '../firestore_service.dart';

class EditPostPage extends StatefulWidget {
  final String postId;
  const EditPostPage({super.key, required this.postId});

  @override
  State<EditPostPage> createState() => _EditPostPageState();
}

class _EditPostPageState extends State<EditPostPage> {
  final FirestoreService _firestoreService = FirestoreService();

  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await _firestoreService.getPost(widget.postId);
    if (!mounted) return;

    if (data != null) {
      _titleController.text = (data['title'] ?? '').toString();
      _textController.text = (data['text'] ?? '').toString();
      _imageUrlController.text = (data['imageUrl'] ?? '').toString();
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final title = _titleController.text.trim();
      final text = _textController.text.trim();
      final imageUrl = _imageUrlController.text.trim();

      if (title.isEmpty || text.isEmpty) {
        throw Exception('Заголовок и текст обязательны');
      }

      await _firestoreService.updatePost(
        postId: widget.postId,
        title: title,
        text: text,
        imageUrl: imageUrl.isEmpty ? null : imageUrl,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) _showError(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить пост?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await _firestoreService.deletePost(widget.postId);
    if (mounted) Navigator.of(context).pop();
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
      appBar: AppBar(
        title: const Text('Редактировать пост'),
        actions: [
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration:
                          const InputDecoration(labelText: 'Заголовок'),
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
                      decoration: const InputDecoration(
                        labelText: 'Картинка (URL, необязательно)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? 'Сохранение...' : 'Сохранить'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

