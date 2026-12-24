import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/editor_view_model.dart';

/// The title and the closing button that all sheets share.
class SheetFrame extends ConsumerWidget {
  const SheetFrame({
    super.key,
    required this.title,
    this.hint,
    required this.child,
  });

  final String title;

  /// What can be done on the photo while the sheet is open.
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          height: 68,
          padding: const EdgeInsets.only(left: 24, right: 12),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (hint case final hint?)
                        Text(
                          hint,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
              PillButton.primary(
                label: context.l10n.done,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  textStyle: Theme.of(context).textTheme.titleMedium,
                ),
                onPressed: ref.read(editorViewModelProvider.notifier).showEdit,
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    ),
  );
}
