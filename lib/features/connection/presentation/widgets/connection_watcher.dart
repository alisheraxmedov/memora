import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../viewmodels/connection_view_model.dart';
import 'connection_snack_bar.dart';

/// Follows the internet while the app is on screen and tells about it above
/// every page.
class ConnectionWatcher extends ConsumerStatefulWidget {
  const ConnectionWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectionWatcher> createState() => _ConnectionWatcherState();
}

class _ConnectionWatcherState extends ConsumerState<ConnectionWatcher> {
  late final AppLifecycleListener _lifecycle;

  ConnectionViewModel get _connection =>
      ref.read(connectionViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _connection.pause(),
      onShow: () => _connection.resume(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _connection.resume();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      const Positioned(top: 0, left: 0, right: 0, child: ConnectionSnackBar()),
    ],
  );
}
