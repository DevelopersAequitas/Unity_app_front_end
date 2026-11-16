import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:unity_app/features/home/presentation/screens/create_post_screen.dart';

void main() {
  late Directory tempDir;
  late File exifRotatedInputFile;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('create_post_rotation_test_');

    // Create a 200x100 landscape buffer whose EXIF Orientation = 6 requires
    // a 90° clockwise rotation to appear upright (100x200 portrait).
    final raw = img.Image(width: 200, height: 100);
    for (var y = 0; y < raw.height; y++) {
      for (var x = 0; x < raw.width; x++) {
        if (x < 100 && y < 50) {
          raw.setPixelRgb(x, y, 255, 0, 0); // Top-Left -> upright Top-Right
        } else if (x >= 100 && y < 50) {
          raw.setPixelRgb(x, y, 0, 255, 0); // Top-Right -> upright Bottom-Right
        } else if (x < 100 && y >= 50) {
          raw.setPixelRgb(x, y, 0, 0, 255); // Bottom-Left -> upright Top-Left
        } else {
          raw.setPixelRgb(x, y, 255, 255, 0); // Bottom-Right -> upright Bottom-Left
        }
      }
    }
    raw.exif.imageIfd.orientation = 6;

    exifRotatedInputFile = File('${tempDir.path}${Platform.pathSeparator}input_exif6.jpg');
    await exifRotatedInputFile.writeAsBytes(
      img.encodeJpg(raw, quality: 100),
      flush: true,
    );
  });

  tearDownAll(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  void expectRed(img.Pixel p) {
    expect(p.r, greaterThan(200));
    expect(p.g, lessThan(55));
    expect(p.b, lessThan(55));
  }

  void expectGreen(img.Pixel p) {
    expect(p.r, lessThan(55));
    expect(p.g, greaterThan(200));
    expect(p.b, lessThan(55));
  }

  void expectBlue(img.Pixel p) {
    expect(p.r, lessThan(55));
    expect(p.g, lessThan(55));
    expect(p.b, greaterThan(200));
  }

  void expectYellow(img.Pixel p) {
    expect(p.r, greaterThan(200));
    expect(p.g, greaterThan(200));
    expect(p.b, lessThan(55));
  }

  test('bakes EXIF Orientation=6 into upright pixels even when quarterTurns is 0', () async {
    final resultFile = await CreatePostScreen.prepareImageForUpload(
      exifRotatedInputFile,
      0,
      outputDirectory: tempDir,
    );

    expect(resultFile.path.endsWith('.jpg'), isTrue);
    expect(resultFile.path, isNot(equals(exifRotatedInputFile.path)));

    final outBytes = await resultFile.readAsBytes();
    final decoded = img.decodeJpg(outBytes);
    expect(decoded, isNotNull);
    expect(decoded!.width, 100);
    expect(decoded.height, 200);
    expect(decoded.exif.imageIfd.hasOrientation, isFalse);

    expectBlue(decoded.getPixel(25, 50));
    expectRed(decoded.getPixel(75, 50));
    expectYellow(decoded.getPixel(25, 150));
    expectGreen(decoded.getPixel(75, 150));
  });

  test('rotates EXIF-baked image accurately for quarterTurns 1, 2, 3, and 4', () async {
    // quarterTurns = 1 (90° CW from upright 100x200 -> 200x100)
    final rot1File = await CreatePostScreen.prepareImageForUpload(
      exifRotatedInputFile,
      1,
      outputDirectory: tempDir,
    );
    expect(rot1File.path.endsWith('.jpg'), isTrue);
    final rot1 = img.decodeJpg(await rot1File.readAsBytes())!;
    expect(rot1.width, 200);
    expect(rot1.height, 100);
    expect(rot1.exif.imageIfd.hasOrientation, isFalse);
    expectYellow(rot1.getPixel(50, 25));
    expectBlue(rot1.getPixel(150, 25));
    expectGreen(rot1.getPixel(50, 75));
    expectRed(rot1.getPixel(150, 75));

    // quarterTurns = 2 (180° from upright 100x200 -> 100x200)
    final rot2File = await CreatePostScreen.prepareImageForUpload(
      exifRotatedInputFile,
      2,
      outputDirectory: tempDir,
    );
    expect(rot2File.path.endsWith('.jpg'), isTrue);
    final rot2 = img.decodeJpg(await rot2File.readAsBytes())!;
    expect(rot2.width, 100);
    expect(rot2.height, 200);
    expect(rot2.exif.imageIfd.hasOrientation, isFalse);
    expectGreen(rot2.getPixel(25, 50));
    expectYellow(rot2.getPixel(75, 50));
    expectRed(rot2.getPixel(25, 150));
    expectBlue(rot2.getPixel(75, 150));

    // quarterTurns = 3 (270° CW from upright 100x200 -> 200x100)
    final rot3File = await CreatePostScreen.prepareImageForUpload(
      exifRotatedInputFile,
      3,
      outputDirectory: tempDir,
    );
    expect(rot3File.path.endsWith('.jpg'), isTrue);
    final rot3 = img.decodeJpg(await rot3File.readAsBytes())!;
    expect(rot3.width, 200);
    expect(rot3.height, 100);
    expect(rot3.exif.imageIfd.hasOrientation, isFalse);
    expectRed(rot3.getPixel(50, 25));
    expectGreen(rot3.getPixel(150, 25));
    expectBlue(rot3.getPixel(50, 75));
    expectYellow(rot3.getPixel(150, 75));

    // quarterTurns = 4 (360° full circle -> still bakes EXIF into 100x200)
    final rot4File = await CreatePostScreen.prepareImageForUpload(
      exifRotatedInputFile,
      4,
      outputDirectory: tempDir,
    );
    expect(rot4File.path.endsWith('.jpg'), isTrue);
    final rot4 = img.decodeJpg(await rot4File.readAsBytes())!;
    expect(rot4.width, 100);
    expect(rot4.height, 200);
    expect(rot4.exif.imageIfd.hasOrientation, isFalse);
    expectBlue(rot4.getPixel(25, 50));
    expectRed(rot4.getPixel(75, 50));
    expectYellow(rot4.getPixel(25, 150));
    expectGreen(rot4.getPixel(75, 150));
  });
}
