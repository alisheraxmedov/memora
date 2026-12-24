# Play Console: proposed answers

"DECIDE" marks a point the owner has to confirm.

## Data safety
**Does the app collect or share user data?** Proposed: No. DECIDE.

Evidence:
- Photos are picked (`photo_picker_service.dart`) and rendered on the device (`video_repository_impl.dart`); no code sends them anywhere.
- The only network code is `web_client.dart` (GET of `catalog.json` and songs from the R2 host), audio streaming of the chosen song, and `internet_check_service.dart` (`one.one.one.one`, `captive.apple.com`).
- `pubspec.yaml` has no analytics, ads, crash reporting or sign-in package.
- Sharing (`share_service.dart`) happens only on the user's action.

DECIDE: the hosts see the IP address. The proposal assumes IP used only to serve a request, not to locate or identify anyone, is not a declared data type. Check the current Data safety help text before submitting.

DECIDE: Android backup is on by default (no `android:allowBackup` in the manifest), so finished videos and the language choice can go to the user's Google backup. This is done by the system, not sent to the developer.

If the form asks anyway: encrypted in transit: yes (all addresses are HTTPS). Account deletion: not applicable, there are no accounts.

## Ads
No. There is no ad SDK in `pubspec.yaml`.

## App access
All functionality is available without special access. There is no login.

## Content rating (IARC questionnaire)
- Category: utility / tool (not a game, not social). DECIDE the exact category name shown.
- Violence, sexuality, profanity, drugs, gambling: No.
- Users interact or exchange content inside the app: No (only the system share sheet).
- Shares the user's location: No.
- Digital purchases: No (no billing package).

## Target audience
Proposed: 13 and over. DECIDE. The app is not designed specifically for children; including under-13 groups brings the Families policy requirements.

## Permissions
From `android/app/src/main/AndroidManifest.xml`: `INTERNET`, `WRITE_EXTERNAL_STORAGE` (up to Android 10, API 29). Libraries can merge more (for example `ACCESS_NETWORK_STATE`); check the list the console shows for the uploaded bundle.

## Other declarations
News app: No. Government app: No. Financial features: No. Health features: No. Advertising ID: No.
