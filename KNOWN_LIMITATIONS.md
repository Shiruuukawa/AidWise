# Known limitations

Applies to AidWise v1.1.5.

## Medical scope

- AidWise provides general first-aid education, not diagnosis, treatment, medication prescriptions or certified first-aid training.
- The 84-guide library is finite. Not every injury, symptom combination or medical condition is covered.
- Medical content, chatbot guidance and translations require qualified healthcare review before formal campus deployment.
- In an emergency, seek professional assistance immediately. Do not wait for the chatbot.

## Chatbot

- Mr. P. Wise uses predefined rules and local data, not a general-purpose LLM.
- Ambiguous wording, complex descriptions, uncommon slang and typos may be misunderstood.
- Context matching is limited and may fail in long or multi-topic conversations.
- Emergency detection is rule-based and may miss or incorrectly flag messages.
- The assistant cannot examine a patient, assess vital signs or guarantee the suitability of a guide.

## Language support

English and Filipino are supported, including Taglish chat input. All 84 guide titles have Filipino translations, but only 54 guide bodies are translated. The remaining 30 use English fallback. Some interface text also remains in English.

## Platform and connectivity

- The APK targets Android smartphones and tablets. The separate website is not equivalent to a native iOS build.
- Android 7.0 or newer is the documented target minimum, subject to the actual APK manifest and compatibility testing.
- 3 GB RAM and 200 MB free storage are provisional recommendations, not measured minimums.
- Voice input depends on the device's speech recognition service and may require internet access.
- Update checks and external links require internet access. Updates are downloaded and installed manually through GitHub Releases.
- The update checker compares major, minor and patch numbers, not build-number-only changes.

## Local data and security

Chat history is limited to 50 conversations and stored in local preferences without separate app-level encryption. No account-based synchronization is provided. Clearing app data can remove saved content.

The inspected release build configuration uses debug signing. Production signing and migration require planning before formal distribution.

## Campus information

AidWise is designed primarily for CCT. Campus maps, clinic availability and contact details may change. Verify these details with campus personnel. The app is not a live emergency dispatch service.

## Outstanding verification

Complete device compatibility, automated test execution and clinical review records are pending. See [TESTING.md](TESTING.md) and [MEDICAL_SOURCES.md](MEDICAL_SOURCES.md).
