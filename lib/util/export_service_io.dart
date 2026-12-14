import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'export_result.dart';

class ExportService {
  static const MethodChannel _imageChannel = MethodChannel(
    'com.shamim.photoresizer/image',
  );

  /// Saves [bytes] to public Pictures (via Android MediaStore on API 29+ or
  /// legacy Pictures directory when permitted) and opens the share/save sheet.
  static Future<ExportResult> saveImage(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'image/jpeg',
  }) async {
    var savedToPictures = false;

    if (Platform.isAndroid) {
      try {
        final saved = await _imageChannel.invokeMethod<bool>(
          'saveToPictures',
          <String, Object?>{
            'bytes': bytes,
            'fileName': fileName,
            'mimeType': mimeType,
          },
        );
        savedToPictures = saved == true;
      } catch (_) {
        savedToPictures = false;
      }
    }

    try {
      final tempRoot = await getTemporaryDirectory();
      final exportDir = Directory('${tempRoot.path}/photo_resizer_exports');
      if (!exportDir.existsSync()) {
        exportDir.createSync(recursive: true);
      } else {
        await _cleanupOldTempFiles(exportDir);
      }

      final file = File(
        '${exportDir.path}/${DateTime.now().millisecondsSinceEpoch}_$fileName',
      );
      await file.writeAsBytes(bytes, flush: true);

      await Share.shareXFiles(
        [XFile(file.path, name: fileName, mimeType: mimeType)],
        subject: 'Photo Resizer export',
      );
      return ExportResult(
        success: true,
        savedToPictures: savedToPictures,
      );
    } catch (_) {
      return ExportResult(
        success: savedToPictures,
        savedToPictures: savedToPictures,
      );
    }
  }

  static Future<bool> saveBytes(Uint8List bytes, String fileName) async {
    final result = await saveImage(bytes, fileName);
    return result.success;
  }

  static Future<void> _cleanupOldTempFiles(Directory dir) async {
    try {
      final cutoff = DateTime.now().subtract(const Duration(hours: 1));
      await for (final entity in dir.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoff)) {
            await entity.delete();
          }
        }
      }
    } catch (_) {}
  }
}
