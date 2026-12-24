import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/service_providers.dart';
import 'data/repositories/saved_video_repository_impl.dart';
import 'domain/repositories/saved_video_repository.dart';

final savedVideoRepositoryProvider = Provider<SavedVideoRepository>(
  (ref) => SavedVideoRepositoryImpl(
    ref.watch(videoStoreProvider),
    ref.watch(shareServiceProvider),
  ),
);
