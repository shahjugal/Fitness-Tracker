import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Local app-directory progress photo store (Android/IO).
/// Keeps physique photos private to the app directory rather than cloud/public gallery.
class ProgressPhotoStore {
  ProgressPhotoStore([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<Directory?> _photosDir() async {
    if (kIsWeb) return null;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}progress_photos');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<String>> listPaths() async {
    try {
      final dir = await _photosDir();
      if (dir == null) return const [];
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png'))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
      return [for (final f in files) f.path];
    } on Object {
      return const [];
    }
  }

  Future<String?> addFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null) return null;
      final dir = await _photosDir();
      if (dir == null) return null;
      final ext = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final target = File(
        '${dir.path}${Platform.pathSeparator}photo_${DateTime.now().millisecondsSinceEpoch}.$ext',
      );
      await File(picked.path).copy(target.path);
      return target.path;
    } on Object {
      return null;
    }
  }

  Future<void> deletePath(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object {
      // Ignore cleanup errors.
    }
  }
}
