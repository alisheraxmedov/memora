import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// A page with a title and a way back.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leadingWidth: 64,
        leading: Center(
          child: IconButton(
            tooltip: context.l10n.back,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(title, style: theme.textTheme.titleMedium),
      ),
      body: child,
    );
  }
}
