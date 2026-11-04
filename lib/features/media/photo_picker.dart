import 'package:image_picker/image_picker.dart';

/// Returns the source path of a photo the user chose, or null if they
/// cancelled. Production uses the system camera or gallery; tests inject
/// a fake that returns a fixture path.
abstract interface class PhotoPicker {
  /// Opens the system camera and returns the photo's path.
  /// Null if the user cancelled.
  Future<String?> pickFromCamera();

  /// Opens the system photo picker and returns the photo's path.
  /// Null if the user cancelled.
  Future<String?> pickFromGallery();
}

/// Production [PhotoPicker] backed by the `image_picker` plugin.
///
/// Photos are captured at a maximum 1600×1600 pixels with high quality
/// — the `ImageCompressor` in the repository will WebP-compress and
/// strip EXIF (including GPS) after this. The plugin needs no
/// `CAMERA` permission because it uses the system camera app's
/// `ACTION_IMAGE_CAPTURE` intent.
final class ImagePickerPhotoPicker implements PhotoPicker {
  const ImagePickerPhotoPicker();

  @override
  Future<String?> pickFromCamera() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 92,
    );
    return file?.path;
  }

  @override
  Future<String?> pickFromGallery() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 92,
    );
    return file?.path;
  }
}

/// Tests use this: returns null immediately, so no platform channel
/// is invoked and no permission dialog appears.
final class StubPhotoPicker implements PhotoPicker {
  StubPhotoPicker({this.cameraResult, this.galleryResult});

  /// What `pickFromCamera` returns. Null = user cancelled.
  final String? cameraResult;

  /// What `pickFromGallery` returns. Null = user cancelled.
  final String? galleryResult;

  @override
  Future<String?> pickFromCamera() async => cameraResult;

  @override
  Future<String?> pickFromGallery() async => galleryResult;
}
