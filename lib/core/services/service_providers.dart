import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'share_service.dart';
import 'video_store.dart';
import 'web_client.dart';

// Services that belong to no single feature.

final shareServiceProvider = Provider((ref) => const ShareService());

final videoStoreProvider = Provider((ref) => const VideoStore());

final webClientProvider = Provider<WebClient>((ref) {
  final client = WebClient();
  ref.onDispose(client.dispose);
  return client;
});
