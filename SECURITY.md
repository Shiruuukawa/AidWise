# Security policy

AidWise prioritizes the safety of its users and their locally stored information.

## Supported versions

| Version | Status |
| --- | --- |
| 1.1.5 | Documentation baseline; report issues affecting this version |
| Earlier versions | Upgrade to the latest available stable release |

The project is student-maintained. No fixed security support period or response time is guaranteed.

## Reporting a vulnerability

Report suspected vulnerabilities privately to the AidWise maintainers. Use the repository's [Security page](https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-/security) and its private vulnerability reporting option if enabled.

If private reporting is unavailable, contact a maintainer through an established team or campus communication channel. Do not post exploit details, screenshots containing private chats, keys or personal information in public issues. A dedicated security email has not been designated in this policy.

Include the affected version, device and Android version, a description, safe reproduction steps, impact and sanitized evidence. Use test data only. Do not access other users' devices or data.

Maintainers should acknowledge the report when available, reproduce the issue, assess impact, prepare a fix, test it and coordinate disclosure after remediation.

## Security practices

- Never commit signing credentials, tokens, passwords or sensitive user data.
- Review dependencies and permissions before release.
- Use trusted APKs from [GitHub Releases](https://github.com/Shiruuukawa/AidWise-First-Aid-Guide-Mobile-Application-/releases).
- Preserve the application ID and release signing identity across compatible updates.
- Use a securely managed production signing key for formal distribution. The inspected v1.1.5 build configuration still uses debug signing; the published APK's certificate has not been verified. Plan migration carefully because a different signing certificate normally prevents an in-place update.
- Treat local chat history as sensitive. It is not separately encrypted by the app.
- Report unsafe medical content privately if immediate user harm is plausible; see [MEDICAL_SOURCES.md](MEDICAL_SOURCES.md).

This policy does not promise a vulnerability bounty or authorize testing against systems without permission.
