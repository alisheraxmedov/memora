import 'package:gal/gal.dart';

/// The phone's gallery.
interface class GalleryService {
  const GalleryService();

  /// Asks for permission first where the phone needs it.
  Future<bool> requestAccess() async =>
      await Gal.hasPermission() || await Gal.requestPermission();

  Future<void> saveVideo(String path) => Gal.putVideo(path);
}
