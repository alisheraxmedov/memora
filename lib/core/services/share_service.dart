import 'package:share_plus/share_plus.dart';

/// The phone's own share sheet.
interface class ShareService {
  const ShareService();

  Future<void> shareVideo(String path) => SharePlus.instance.share(
    ShareParams(files: [XFile(path, mimeType: 'video/mp4')]),
  );
}
