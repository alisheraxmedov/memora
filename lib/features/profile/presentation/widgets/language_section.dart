import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/app_language.dart';
import '../viewmodels/language_view_model.dart';
import 'language_row.dart';
import 'profile_card.dart';

/// The languages of the app. A tap changes the whole app at once.
class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageViewModelProvider);
    final viewModel = ref.read(languageViewModelProvider.notifier);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 10),
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.language,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        ProfileCard(
          children: [
            LanguageRow(
              title: context.l10n.languageSystem,
              isSelected: selected == null,
              onTap: () => viewModel.select(null),
            ),
            for (final language in AppLanguage.values)
              LanguageRow(
                title: language.title,
                isSelected: language == selected,
                onTap: () => viewModel.select(language),
              ),
          ],
        ),
      ],
    );
  }
}
