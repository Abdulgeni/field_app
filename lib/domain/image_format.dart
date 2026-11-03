const String mimeWebp = 'image/webp';
const String mimeJpeg = 'image/jpeg';
const String mimePng = 'image/png';

bool _startsWith(List<int> bytes, int offset, List<int> expected) {
  if (bytes.length < offset + expected.length) return false;
  for (int i = 0; i < expected.length; i++) {
    if (bytes[offset + i] != expected[i]) return false;
  }
  return true;
}

/// Detects an image's real format from its first bytes, or null.
///
/// Never assume a format was produced — read the bytes.
String? sniffImageMime(List<int> bytes) {
  if (_startsWith(bytes, 0, <int>[0x52, 0x49, 0x46, 0x46]) &&
      _startsWith(bytes, 8, <int>[0x57, 0x45, 0x42, 0x50])) {
    return mimeWebp;
  }
  if (_startsWith(bytes, 0, <int>[0xFF, 0xD8, 0xFF])) return mimeJpeg;
  if (_startsWith(bytes, 0, <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ])) {
    return mimePng;
  }
  return null;
}

String extensionForMime(String mime) {
  switch (mime) {
    case mimeWebp:
      return 'webp';
    case mimeJpeg:
      return 'jpg';
    case mimePng:
      return 'png';
    default:
      return 'bin';
  }
}
