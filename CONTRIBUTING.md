# Contributing to Memora

Memora is a proprietary project; see [LICENSE.md](LICENSE.md). What the app is: [README.md](README.md).

## Branches

- `feat/<short-description>`: new features or screens
- `fix/<short-description>`: bug fixes
- `chore/<short-description>`: tooling, dependencies, or documentation

## Commit messages

One line in English, at most 72 characters, with the author's initials (`AA` = Alisher Axmedov):

```
<type>(<scope>): AA - <description>
```

- `feat(editor): AA - add a new photo frame`
- `fix(videos): AA - keep the list after deleting a video`
- `chore(repo): AA - update gitignore`

Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`.
Scopes: `editor`, `videos`, `profile`, `connection`, `l10n`, `android`, `ios`, `repo`.

No commit body. Never add `Co-Authored-By`, `Generated with`, or any other AI attribution trailer.

## Before a pull request

```sh
dart format lib test
flutter analyze
flutter test
```

- Keep the change focused.
- Every text goes into all three of `lib/l10n/app_uz.arb`, `app_ru.arb` and `app_en.arb`, never into a widget.
- Commit no secrets; see [SECURITY.md](SECURITY.md).
