# Memora

Flutter app that:

1. turns user photos into a simple animated video with fitting background music;
2. makes a birthday poster from one or several photos, for sharing to Telegram and Instagram;
3. will use AI through a free API, if the owner finds a suitable one.

## Decided

- State management: Riverpod 3 (`flutter_riverpod`), without code generation. Do not add a second solution.
- Video encoder: `pro_video_editor` (native Media3 / AVFoundation). Do not add FFmpeg packages.
- Photos: `image_picker`. Audio file: `file_selector`. Playback: `just_audio`. Save: `gal`. Share: `share_plus`. Temp files: `path_provider`. Playing a finished video: `video_player`. Settings: `shared_preferences` (`SharedPreferencesAsync`).
- Wrap `image_picker`, `just_audio` and `pro_video_editor` in own services exposed as providers, so they can be replaced.
- No router package: the profile and the videos are plain pushed pages.
- UI kit: `material_ui`. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Design: one dark theme in `lib/core/theme/`; the editor is one page (`EditorPage`) that moves through the stages of `EditorStage`.
- Repositories get their implementations in `lib/features/editor/editor_providers.dart`; view models know the interfaces only.
- `SlideshowTimeline` holds the timing for both the preview and the exported video. Change it there, never in one of them.
- `Slideshow` says how photos with different animations follow each other, for both the preview and the export. A photo's animation is how it comes in; the first photo looks like the one after it.
- Texts and icons on photos are `PhotoOverlay`s in fractions of the photo. Their look is in `overlayTextStyle`, used by the preview and the export.
- Things drawn by both the preview and the export (frames, pendulum, reveal shapes) live in `lib/features/editor/drawing/`. Draw them there, never twice.
- Animations: most are `ClipTransitionType`s of the encoder. The pendulum, heart and star are one masked image layer each (`RenderPlan`), so that memory does not grow with the number of photos.
- What is chosen per photo (animation, filter and brightness, frame) is a `PhotoChoicesViewModel`: for all photos, or for the one aimed at.
- A frame never covers the photo: everything of a `FrameArt` stays outside its `window`. What is behind a frame is the same photo out of focus (`hasBackdrop`), never black. Which part of a photo is seen is its `PhotoPosition`, set by dragging it while the frames are open.
- A video has at most `VideoProject.maxPhotos` photos. Music that is shorter than the video repeats and fades out at the end.
- Languages: Uzbek, Russian, English, with `flutter gen-l10n`. Texts live in `lib/l10n/app_*.arb`; never write one in a widget, and add it to all three files. View models give out types, not texts.
- Finished videos are kept by `VideoStore` in the app's own folder; the files are the list, there is no database.
- Music comes from the phone or the internet, never from assets. The preview streams online music; the export downloads it first, because the encoder reads files only.
- Online music lies in a public Cloudflare R2 bucket: `catalog.json` at its top (format in `MusicCatalogService`) next to the songs. Its address is `musicHost` in `lib/core/constants/music_host.dart`; while there is no list on the host, the section is hidden. Never put an R2 key in the app.
- Connection: `lib/features/connection/`, with `internet_connection_checker_plus`. Never use `connectivity_plus`. `ConnectionWatcher` shows the snackbar over every page; what needs the internet continues by itself through `Ref.onInternetReturn`.

## Not decided yet

AI provider and backend.
Do not treat any of these as chosen.

## Commands

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter run`
- `flutter build apk --release`
- `flutter build appbundle --release`
- `flutter build ipa --release` (needs Apple signing)

Android release signing: create `android/key.properties` from `key.properties.example`; without it the build is debug-signed and not for Play Store.

## Workflow

- Start with the `flutter` skill (`.claude/skills/flutter`); it routes to the others.
- Use the `memora-developer` agent to implement and `memora-reviewer` to review.

## Rules

- Never hardcode or commit API keys. A key shipped in the app via `--dart-define` is still extractable.
- Music must be licensed for sharing.
- User photos are private: do not log them, and upload only to an API the owner approved.
- Before picking a package or API, verify its current status and free-tier limits in the official docs.

## Git

- Commit format as in `CONTRIBUTING.md`: `<type>(<scope>): AA - <description>`, one line, at most 72 characters.
- No AI attribution trailers.
- Commit or push only when the owner asks.
- `alisher/` is the owner's local folder and is ignored.
