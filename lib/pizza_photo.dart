import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

final Map<String, Uint8List> _photoCache = <String, Uint8List>{};

String? encodePizzaPhotoBase64(Uint8List bytes) {
  if (bytes.isEmpty) return null;
  return base64Encode(bytes);
}

Uint8List? tryDecodePizzaPhotoBase64(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final cached = _photoCache[raw];
  if (cached != null) return cached;
  try {
    final decoded = base64Decode(raw);
    if (_photoCache.length > 100) {
      _photoCache.clear();
    }
    _photoCache[raw] = decoded;
    return decoded;
  } catch (_) {
    return null;
  }
}

Widget buildPizzaImage(Map<String, dynamic> data, {double height = 160}) {
  final b64 = (data['photoBase64'] ?? '').toString();
  final decoded = tryDecodePizzaPhotoBase64(b64);
  if (decoded == null) return const SizedBox.shrink();

  return ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.memory(
      decoded,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
    ),
  );
}

bool pizzaHasImage(Map<String, dynamic> data) {
  final b64 = (data['photoBase64'] ?? '').toString();
  return b64.isNotEmpty;
}

