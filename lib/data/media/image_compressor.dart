import 'dart:typed_data';

import 'package:field_app/domain/image_format.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// A compressed photo ready to be stored.
final class CompressedImage {
  const CompressedImage({required this.bytes, required this.mimeType});
  final Uint8List bytes;
  final String mimeType;
}

/// Thrown when a photo could not be compressed.
final class ImageCompressionException implements Exception {
  const ImageCompressionException(this.message);
  final String message;
  @override
  String toString() => 'ImageCompressionException: $message';
}

/// Turns a source photo into the bytes that will be stored and uploaded.
abstract interface class ImageCompressor {
  Future<CompressedImage> compress(String sourcePath);
}

/// Production [ImageCompressor]: WebP via `flutter_image_compress`.
///
/// EXIF metadata (including GPS) is dropped. If a device cannot produce
/// WebP the plugin may return another format; the stored MIME type always
/// reflects what was really produced.
final class FlutterImageCompressor implements ImageCompressor {
  const FlutterImageCompressor({this.quality = 80, this.maxDimension = 1600});
  final int quality;
  final int maxDimension;

  @override
  Future<CompressedImage> compress(String sourcePath) async {
    final Uint8List? output;
    try {
      output = await FlutterImageCompress.compressWithFile(
        sourcePath,
        format: CompressFormat.webp,
        quality: quality,
        minWidth: maxDimension,
        minHeight: maxDimension,
        keepExif: false,
      );
    } on Object catch (error) {
      throw ImageCompressionException(
        'compression failed: ${error.runtimeType}',
      );
    }
    if (output == null || output.isEmpty) {
      throw const ImageCompressionException('compression returned no data');
    }
    final String? mime = sniffImageMime(output);
    if (mime == null) {
      throw const ImageCompressionException('unrecognised image output');
    }
    return CompressedImage(bytes: output, mimeType: mime);
  }
}
