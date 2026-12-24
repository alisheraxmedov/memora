import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Asks before the photos and choices are lost. Closes with true to leave.
class LeaveDialog extends StatelessWidget {
  const LeaveDialog({super.key});

  @override
  Widget build(BuildContext context) => ConfirmDialog(
    title: context.l10n.leaveTitle,
    text: context.l10n.leaveText,
    confirmLabel: context.l10n.leave,
    cancelLabel: context.l10n.stay,
  );
}
