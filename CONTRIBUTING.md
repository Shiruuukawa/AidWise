# Contributing to AidWise

AidWise is a student-developed first-aid application for the City College of Tagaytay. These guidelines apply to the development team and proposed contributions. Repository maintainers decide which changes to accept.

## Getting started

Install Flutter with Dart compatible with `aidwise/pubspec.yaml`, the Android SDK and Git.

```bash
git clone https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-.git
cd AidWise-First-Aid-Guide-Mobile-Application-/aidwise
flutter pub get
flutter run
```

## Team workflow

1. Sync your local `main` branch before starting work.
2. Create a branch for one feature or fix, such as `feature/guide-search` or `fix/chat-context`.
3. Preserve unrelated functionality, design and data.
4. Format, analyze and test your changes.
5. Commit with a clear message and open a pull request into `main`.
6. Request review from another team member before merging. Resolve conflicts and review feedback.

```bash
git switch main
git pull origin main
git switch -c feature/your-feature
```

After editing, run from `aidwise/`:

```bash
dart format .
flutter analyze
flutter test
```

Then stage the intended files, commit and push your branch.

## Development standards

- Follow the existing Flutter and Dart structure and naming conventions.
- Keep changes small. Add regression tests for bug fixes and NLP behavior.
- Preserve offline operation of core guides and typed conversations.
- Keep English and Filipino data consistent. Label untranslated content.
- Do not commit credentials, signing keys, personal health information, local IDE settings or build output.
- Keep `pubspec.lock` tracked. Explain dependency changes in the pull request.
- Do not add unrelated AI services or data collection without team approval and privacy review.

## Medical content

Medical edits require authoritative references, a second team review and qualified healthcare review before campus deployment. Do not introduce diagnoses, unverified treatment advice or remove emergency warning signs. See [MEDICAL_SOURCES.md](MEDICAL_SOURCES.md).

## Before release

Update the version and build number, verify displayed version and update checker, run the checks in [TESTING.md](TESTING.md), and have a maintainer approve the APK and release notes. See [SECURITY.md](SECURITY.md) for signing and reporting guidance.
