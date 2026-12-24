import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_motion.dart';
import '../../domain/entities/connection_status.dart';
import '../viewmodels/connection_notice_view_model.dart';
import 'connection_card.dart';

/// Slides in from the top when the internet is gone or back. It is at the top
/// so that it never covers the buttons. A swipe up sends it away.
class ConnectionSnackBar extends ConsumerWidget {
  const ConnectionSnackBar({super.key});

  static final Tween<Offset> _slide = Tween(
    begin: const Offset(0, -1),
    end: Offset.zero,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(connectionNoticeViewModelProvider, (_, status) {
      if (status != null) unawaited(HapticFeedback.lightImpact());
    });
    final status = ref.watch(connectionNoticeViewModelProvider);
    return SafeArea(
      bottom: false,
      minimum: const EdgeInsets.only(top: 24),
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.morph),
        reverseDuration: AppMotion.of(context, AppMotion.fade),
        switchInCurve: AppMotion.morphCurve,
        switchOutCurve: AppMotion.morphCurve.flipped,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) => SlideTransition(
          position: animation.drive(_slide),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: status == null
            ? const SizedBox.shrink()
            : GestureDetector(
                key: ValueKey(status),
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < 0) {
                    ref
                        .read(connectionNoticeViewModelProvider.notifier)
                        .dismiss();
                  }
                },
                child: ConnectionCard(
                  isOnline: status == ConnectionStatus.online,
                ),
              ),
      ),
    );
  }
}
