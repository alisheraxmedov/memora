import 'package:image_picker/image_picker.dart';

/// The phone's own photo picker.
interface class PhotoPickerService {
  PhotoPickerService(this._picker);

  /// Larger photos are shrunk on import; the video is only 1920 px tall.
  static const double _maxSide = 2160;

  final ImagePicker _picker;

  Future<List<String>> pick({required int limit}) async {
    final files = await _picker.pickMultiImage(
      limit: limit,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      requestFullMetadata: false,
    );
    return [for (final file in files) file.path];
  }

  /// Android only; other phones throw [UnimplementedError].
  Future<List<String>> retrieveLost() async {
    final lost = await _picker.retrieveLostData();
    return [for (final file in lost.files ?? const <XFile>[]) file.path];
  }
}
