# Security Policy

## Files that are never committed

- Environment files (`.env`, `.env.*`; only `.env.example` is allowed) and `dart_defines*.json`
- Android signing files (`key.properties`, `*.jks`, `*.keystore`)
- Keys and certificates (`*.key`, `*.pem`, `*.p8`, `*.p12`, `*.pfx`, `*.cer`, `*.mobileprovision`)
- Service credentials (`secrets/`, `*service-account*.json`, `*-firebase-adminsdk-*.json`, `google-services.json`, `GoogleService-Info.plist`, `.dev.vars`)

## Keys in the app

Never put an API key or an R2 key in the app: anything shipped in it can be extracted, also when passed with `--dart-define`. The music host in `lib/core/constants/music_host.dart` is a public address, not a secret, so everything in that bucket must be fit to be public.

## User photos

User photos are private. Do not log them, and do not upload them anywhere except to an API the owner has approved.

## Reporting a problem

Report a vulnerability or a leaked secret privately to [@alisheraxmedov](https://github.com/alisheraxmedov) through GitHub. Do not open a public issue, and never paste a secret value into an issue, commit message, or comment.

Rotate a leaked key at once, then remove it from the history.
