# Testing

This document covers AidWise v1.1.5 (build 6). Automated tests and device checks should be repeated before each release.

## Automated checks

From the repository's `aidwise/` directory, run:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --release
```

For device testing, connect an Android device and run `flutter run`. Install and smoke-test the release APK separately.

## Existing test suites

| File | Coverage | Test declarations |
| --- | --- | ---: |
| `test/local_assistant_test.dart` | Guide coverage, language handling, intent matching, context, safety, typos, out-of-scope responses and translations | 46 |
| `test/chat_store_test.dart` | Conversation expiry and saved history | 2 |
| `test/update_service_test.dart` | Version comparison, latest release and failure handling | 3 |

These are declarations counted in the inspected source archive, not passed tests.

## Manual acceptance checks

| Area | Expected result |
| --- | --- |
| Installation and launch | APK installs; app opens without crashing. |
| Guides and search | All 84 guide entries load; search, body-part selection, sources and warning signs display correctly. |
| Language | English and Filipino settings persist; untranslated guides display their English fallback notice. |
| NLP | English, Filipino and Taglish inputs match relevant guides; ambiguous requests ask for clarification. |
| Safety | Urgent messages direct the user to medical assistance; unsupported or unrelated questions do not receive invented medical guidance. |
| Offline | With Wi-Fi and mobile data off, guides and typed chat remain usable. |
| Voice | Permission prompts work; denied permission or unavailable speech service does not prevent typed chat. |
| History and preferences | Saving, relaunching, replying, deletion and Clear Data behave as expected. |
| Campus assistance | Clinic map, emergency contacts and external links work; verify contact details with campus personnel without placing test emergency calls. |
| Updates | Settings > Check for updates handles current, newer, missing and unavailable releases; View releases opens the correct page. |
| Compatibility | Test phones and tablets across Android versions, small screens, limited storage and low memory. |
| Upgrade | Install a newer APK signed with the same key over a previous version; verify saved data and version display. |

## Recorded results

| Check | Status |
| --- | --- |
| v1.1.5 BuildFix ZIP integrity | Passed during documentation preparation. |
| Bundled data JSON parsing | Passed, all 17 JSON files under `assets/data/`. |
| Guide and translation inventory | Confirmed: 84 guides, 84 Filipino titles and 54 Filipino guide bodies. |
| Flutter analyzer | Developer previously reported “No issues found” after local fixes; current repository not independently re-analyzed. |
| Automated tests | 51 declarations found; execution not verified during documentation preparation. |
| Release APK and device compatibility | Complete logs and device matrix not available; pending verification. |
| Medical content review | Qualified healthcare review not documented; pending. |

No Flutter or Dart SDK was available in the documentation environment. Static checks do not establish runtime correctness or clinical safety.

## Test record template

| Date | Version/build | Device / Android | Test case | Result | Tester / evidence |
| --- | --- | --- | --- | --- | --- |
| — | — | — | — | Not run | — |

Use Pass, Fail, Blocked or Not run. Attach sanitized logs or screenshots. Do not mark a test as passed without evidence. Never use real patient information in test chats.
