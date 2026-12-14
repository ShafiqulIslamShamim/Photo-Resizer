// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:typed_data';

import 'export_result.dart';

class ExportService {
  /// Triggers a browser download of the encoded image bytes.
  static Future<ExportResult> saveImage(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'image/jpeg',
  }) async {
    try {
      final blob = html.Blob(<Object>[bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..download = fileName
        ..style.display = 'none';
      html.document.body?.children.add(anchor);
      anchor.click();
      anchor.remove();
      Future<void>.delayed(const Duration(seconds: 1), () {
        html.Url.revokeObjectUrl(url);
      });
      return const ExportResult(success: true, downloaded: true);
    } catch (_) {
      return const ExportResult(success: false);
    }
  }

  static Future<bool> saveBytes(Uint8List bytes, String fileName) async {
    final result = await saveImage(bytes, fileName);
    return result.success;
  }
}
