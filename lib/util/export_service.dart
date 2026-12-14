/// Platform-selecting facade for exporting the processed image.
///
/// On Android/iOS the bytes are written to public Pictures (via MediaStore on
/// Android 10+) and/or handed to the native share sheet.
/// On web a browser download is triggered instead.
export 'export_result.dart';
export 'export_service_io.dart' if (dart.library.html) 'export_service_web.dart';
