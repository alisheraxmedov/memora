import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../videos/presentation/pages/videos_page.dart';
import '../../../videos/presentation/viewmodels/videos_view_model.dart';
import '../widgets/language_section.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_row.dart';

/// The person's videos and the settings of the app.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const ProfilePage());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final videos = ref.watch(videosViewModelProvider).value;
    return AppPage(
      title: l10n.profile,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          24 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          ProfileCard(
            children: [
              ProfileRow(
                title: l10n.myVideos,
                // Nothing is claimed until the videos are read.
                subtitle: videos == null
                    ? null
                    : videos.isEmpty
                    ? l10n.videosEmptyTitle
                    : l10n.videosSummary(
                        videos.videos.length,
                        videos.megabytes,
                      ),
                onTap: () => Navigator.push(context, VideosPage.route()),
              ),
            ],
          ),
          const LanguageSection(),
          const SizedBox(height: 20),
          ProfileCard(
            children: [
              ProfileRow(title: l10n.privacyTitle, subtitle: l10n.privacyText),
              ProfileRow(
                title: l10n.licenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Memora',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
