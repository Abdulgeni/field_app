import 'package:field_app/domain/image_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognises WebP, JPEG and PNG from their first bytes', () {
    expect(
      sniffImageMime(<int>[
        0x52,
        0x49,
        0x46,
        0x46,
        1,
        2,
        3,
        4,
        0x57,
        0x45,
        0x42,
        0x50,
        9,
      ]),
      mimeWebp,
    );
    expect(sniffImageMime(<int>[0xFF, 0xD8, 0xFF, 0xE0, 0]), mimeJpeg);
    expect(
      sniffImageMime(<int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0]),
      mimePng,
    );
  });

  test('a RIFF file that is not WebP is not recognised', () {
    expect(
      sniffImageMime(<int>[
        0x52,
        0x49,
        0x46,
        0x46,
        1,
        2,
        3,
        4,
        0x57,
        0x41,
        0x56,
        0x45,
        9,
      ]),
      isNull,
    );
  });

  test('unknown and too-short data is not recognised', () {
    expect(sniffImageMime(<int>[]), isNull);
    expect(sniffImageMime(<int>[0xFF, 0xD8]), isNull);
    expect(sniffImageMime(List<int>.filled(12, 0)), isNull);
  });

  test('extensionForMime maps known types and falls back to bin', () {
    expect(extensionForMime(mimeWebp), 'webp');
    expect(extensionForMime(mimeJpeg), 'jpg');
    expect(extensionForMime(mimePng), 'png');
    expect(extensionForMime('application/pdf'), 'bin');
  });
}
