import 'package:material_ui/material_ui.dart';

import '../../core/errors/app_failure.dart';
import '../../l10n/failure_text.dart';
import '../../l10n/l10n.dart';

/// Tells what went wrong at the bottom of the page.
void showFailure(BuildContext context, AppFailure failure) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failure.text(context.l10n))));
