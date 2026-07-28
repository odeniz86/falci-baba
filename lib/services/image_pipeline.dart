import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Kamera/galeri → kırp → sıkıştır.
class ImagePipeline {
  ImagePipeline({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<File?> pickCropCompress({
    required ImageSource source,
    String title = 'Fincanı çerçevele',
  }) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return null;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: const Color(0xFF2A1F2E),
          toolbarWidgetColor: const Color(0xFFE8D5C0),
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: title),
      ],
    );
    final path = cropped?.path ?? picked.path;
    return compress(File(path));
  }

  Future<File> compress(File input) async {
    final dir = await getTemporaryDirectory();
    final outPath = p.join(
      dir.path,
      'cup_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    final result = await FlutterImageCompress.compressAndGetFile(
      input.absolute.path,
      outPath,
      quality: 65,
      minWidth: 768,
      minHeight: 768,
      format: CompressFormat.jpeg,
    );
    return result != null ? File(result.path) : input;
  }
}
