# Privacy policy

Applies to the AidWise Android application, version 1.1.5. This policy describes the inspected application design. The separate project website is outside its scope.

## Information stored on your device

AidWise does not require an account. The application stores preferences (language, theme and onboarding), saved guide identifiers, first-aid kit selections, and up to 50 chat conversations with timestamps and message details in local app preferences.

Typed questions, conversation history and quoted messages are processed on the device using the bundled rule-based NLP engine. AidWise does not send typed conversations to an external AI provider. The inspected code does not implement an AidWise cloud chat service or analytics SDK.

Local preferences are not separately encrypted by AidWise. Avoid entering names, student IDs, contact details, medical records or other identifying information in the chatbot. Protect access to your device.

## Internet and permissions

| Feature | Data or permission |
| --- | --- |
| Check for updates | Connects to the public GitHub Releases API to obtain the latest release tag. GitHub receives normal connection metadata, such as IP address. Chat content is not included in the request. |
| External links | Opens websites or other supported external applications. Their own privacy practices apply. |
| Voice input | Requires microphone access when used. Device speech recognition may process audio online, depending on the device and provider. AidWise does not implement its own audio recording archive. |

Core guides and typed chat work without an internet connection. Microphone access is optional for typed use.

## Retention and deletion

Saved information stays on the device until removed or app data is cleared. Chat history is limited to 50 threads; older threads may be removed when the limit is reached.

Delete conversations individually or clear chat history through the app. Settings > Clear Data removes saved guides, kit selections and chat history. This action does not reset every preference. Android's app storage settings also allow removal of app data. The inspected Android manifest disables app backup.

## Third-party services

- [GitHub privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement)
- Device speech recognition and external websites are governed by their respective providers.

## Questions and changes

Contact the project maintainers through an established team or campus channel. Use the [repository](https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-) for non-sensitive project questions; do not submit personal information in public issues.

Review this policy whenever data storage, permissions, services or processing change. Campus approval and an appropriate privacy review are required before formal institutional deployment.
