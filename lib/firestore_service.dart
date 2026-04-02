import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _postsCollection = 'posts';

  Stream<QuerySnapshot<Map<String, dynamic>>> postsStream() {
    return _db
        .collection(_postsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<DocumentReference<Map<String, dynamic>>> addPost({
    required String title,
    required String text,
    required String authorEmail,
    String? imageUrl,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'text': text,
      'authorEmail': authorEmail,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      data['imageUrl'] = imageUrl.trim();
    }

    return _db.collection(_postsCollection).add(data);
  }

  Future<void> updatePost({
    required String postId,
    required String title,
    required String text,
    String? imageUrl,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'text': text,
    };

    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      data['imageUrl'] = imageUrl.trim();
    } else {
      // Если поле очищено - удаляем документное поле, чтобы не хранить пустую строку.
      data['imageUrl'] = FieldValue.delete();
    }

    await _db.collection(_postsCollection).doc(postId).update(data);
  }

  Future<Map<String, dynamic>?> getPost(String postId) async {
    final doc = await _db.collection(_postsCollection).doc(postId).get();
    return doc.data();
  }

  Future<void> deletePost(String postId) async {
    await _db.collection(_postsCollection).doc(postId).delete();
  }
}