import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:photo_resizer/controllers/photo_controller.dart';
import 'package:photo_resizer/main.dart';
import 'package:photo_resizer/models/photo_models.dart';
import 'package:photo_resizer/screens/configure_screen.dart';
import 'package:photo_resizer/util/image_utils.dart';

Future<void> _loadTestImage(
  WidgetTester tester,
  PhotoController controller,
  Uint8List bytes,
  String name,
) async {
  final future = controller.setImage(bytes: bytes, name: name);
  await tester.pump();
  await future;
}

void main() {
  group('ImageUtils', () {
    test('parseDimensionsAndFormat reads PNG and JPEG headers', () {
      final sample = img.Image(width: 120, height: 80);
      final pngBytes = Uint8List.fromList(img.encodePng(sample));
      final jpgBytes = Uint8List.fromList(img.encodeJpg(sample));

      final pngInfo = ImageUtils.parseDimensionsAndFormat(pngBytes);
      expect(pngInfo, isNotNull);
      expect(pngInfo!.width, 120);
      expect(pngInfo.height, 80);
      expect(pngInfo.format, ExportFormat.png);

      final jpgInfo = ImageUtils.parseDimensionsAndFormat(jpgBytes);
      expect(jpgInfo, isNotNull);
      expect(jpgInfo!.width, 120);
      expect(jpgInfo.height, 80);
      expect(jpgInfo.format, ExportFormat.jpg);
    });

    test('compressBitmapToBytes flattens transparent pixels onto white for JPG', () {
      final transparent = img.Image(width: 10, height: 10, numChannels: 4);
      final jpgBytes = ImageUtils.compressBitmapToBytes(
        transparent,
        format: ExportFormat.jpg,
        quality: 95,
      );
      final decoded = img.decodeJpg(jpgBytes);
      expect(decoded, isNotNull);
      final p = decoded!.getPixel(0, 0);
      expect(p.r, greaterThan(240));
      expect(p.g, greaterThan(240));
      expect(p.b, greaterThan(240));
    });
  });

  group('PhotoController', () {
    testWidgets('selectPreset fits aspect ratios inside original dimensions without upscaling', (
      WidgetTester tester,
    ) async {
      final controller = PhotoController();
      final landscape = Uint8List.fromList(
        img.encodePng(img.Image(width: 400, height: 300)),
      );
      await _loadTestImage(tester, controller, landscape, 'test.png');

      controller.selectPreset('9:16');
      expect(int.parse(controller.targetWidthInput), lessThanOrEqualTo(400));
      expect(int.parse(controller.targetHeightInput), 300);

      controller.selectPreset('16:9');
      expect(int.parse(controller.targetWidthInput), 400);
      expect(int.parse(controller.targetHeightInput), 225);
      controller.dispose();
    });

    testWidgets('updatePresetSizeResolution handles zero custom mm safely', (
      WidgetTester tester,
    ) async {
      final controller = PhotoController();
      final sample = Uint8List.fromList(
        img.encodePng(img.Image(width: 400, height: 300)),
      );
      await _loadTestImage(tester, controller, sample, 'test.png');

      controller.selectPresetSize(kCustomPreset);
      controller.changePresetResolutionMode(PresetResolutionMode.maximum);
      controller.updateCustomMmWidth('0');
      controller.updateCustomMmHeight('0');

      expect(int.tryParse(controller.targetWidthInput), greaterThan(0));
      expect(int.tryParse(controller.targetHeightInput), greaterThan(0));
      controller.dispose();
    });
  });

  group('Widgets', () {
    testWidgets('PhotoResizerApp renders HomeScreen', (WidgetTester tester) async {
      await tester.pumpWidget(const PhotoResizerApp());
      await tester.pump();

      expect(find.text('Photo Resizer'), findsOneWidget);
      expect(find.byKey(const Key('gallery_button')), findsOneWidget);
      expect(find.byKey(const Key('camera_button')), findsOneWidget);
    });

    testWidgets('ConfigureScreen shows actual format label instead of hardcoded JPEG', (
      WidgetTester tester,
    ) async {
      final controller = PhotoController();
      final pngBytes = Uint8List.fromList(
        img.encodePng(img.Image(width: 100, height: 100)),
      );
      await _loadTestImage(tester, controller, pngBytes, 'avatar.png');

      await tester.pumpWidget(
        MaterialApp(
          home: ConfigureScreen(controller: controller),
        ),
      );

      expect(find.text('PNG File'), findsOneWidget);
      expect(find.text('JPEG File'), findsNothing);
      controller.dispose();
    });
  });
}
