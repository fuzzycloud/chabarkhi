# Signed Android releases

Until there is a Play Store listing, GitHub Releases is the distribution channel. The public installation guide points there. No release or Pages deployment has been published by adding these files; push the reviewed changes and complete the repository setup below first.

## One-time signing setup

Create a GitHub environment named **android-release** under repository Settings → Environments. Limit deployment to the trusted default branch and version tags. Environment protection/review rules are available if you want them. Pull-request checks never receive signing secrets.

Keep one release keystore for the lifetime of the sideloaded app. Use an existing maintained key if one exists. Otherwise create it locally; `keytool` prompts for passwords:

```sh
mkdir -p "$HOME/.local/share/chabarkhi-signing"
keytool -genkeypair -v \
  -keystore "$HOME/.local/share/chabarkhi-signing/chabarkhi-release.jks" \
  -alias chabarkhi -keyalg RSA -keysize 4096 -validity 10000
```

Back up the keystore and passwords separately in secure storage you control. Losing the signing identity prevents normal updates for existing installations. Do not commit them or place them in the app's assets.

Set these **environment secrets** on `android-release`:

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 of the complete keystore file |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | `chabarkhi`, or your existing alias |
| `ANDROID_KEY_PASSWORD` | Private-key password; commonly the same password for PKCS12 stores |

Generate the base64 value locally and paste it directly into the GitHub secret field:

```sh
base64 < "$HOME/.local/share/chabarkhi-signing/chabarkhi-release.jks" | tr -d '\n'
```

The workflow decodes the key into an owner-only runner temp file. Passwords are passed through environment variables only to signing steps. The key is removed even when the build fails and is never included in reports or artifacts. Actions are pinned to commit hashes.

## Publish a version

1. Increment both the version name and Android build number in `pubspec.yaml`. For example, `1.0.0+2` → `1.0.1+3`. Keep the application ID and signing key unchanged.
2. Run `flutter pub get`, then `bash tool/ci_checks.sh`. Commit the reviewed code, lockfile, docs, and workflow files.
3. Push the default branch, then push a tag matching the version name exactly:

```sh
git push origin master
git tag v1.0.1
git push origin v1.0.1
```

Use the actual version in your pubspec. A mismatched tag fails before signing material is prepared. Build numbers must increase for every distributed update; the workflow does not silently replace the pubspec value with a CI run counter.

The **Signed Android release** workflow reruns the same quality gate used by CI, builds with the release identity, verifies the APK signature, and rejects an APK requesting internet permission. A successful tag build creates a GitHub Release containing:

- `chabarkhi.apk`: one universal signed APK for the supported Android architectures.
- `SHA256SUMS`: SHA-256 checksums of the APK and report archive.
- `signing-certificate.txt`: public signer certificate fingerprints and signature verification results.
- `permissions.txt`: the APK's declared permissions.
- `chabarkhi-reports.zip`: HTML coverage with source lines, JUnit XML, raw test events, logs, screenshots, and a JSON summary.

Prerelease version tags (for example `v1.1.0-beta.1`) are marked as prereleases. Existing releases are not overwritten. Fix a failed build before publishing a new version; do not change the signing key to work around a configuration failure.

After the first stable release, these links remain useful:

- [Releases](https://github.com/fuzzycloud/chabarkhi/releases)
- [Latest APK](https://github.com/fuzzycloud/chabarkhi/releases/latest/download/chabarkhi.apk)
- [Latest reports](https://github.com/fuzzycloud/chabarkhi/releases/latest/download/chabarkhi-reports.zip)

## Build without publishing

Run **Signed Android release** manually from Actions → Run workflow. It runs checks and creates the `signed-android-release` artifact. Manual runs do not create a public release, even when a tag is selected. Signing secrets are still required.

For an ordinary local debug build, run `flutter build apk --debug`. Release builds deliberately fail if release signing is missing; there is no debug-key fallback.

To sign locally, copy `android/key.properties.example` to `android/key.properties` and fill it with your private values, using an absolute keystore path. This file is ignored. The equivalent environment variables are `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`; environment values take precedence.

```sh
flutter build apk --release
```

## Verify and update

Download the release files together and run:

```sh
sha256sum -c SHA256SUMS
apksigner verify --verbose --print-certs chabarkhi.apk
```

Compare the signing certificate fingerprint with the maintained release identity. A checksum checks download integrity; the signer identity determines which app can update an existing installation.

Install updates over the current app. Early debug previews have a different key and cannot be updated directly by the first maintained-key APK. Removing a preview also removes its local notes, so retain anything needed before doing so. A later Play Store transition must account for the app-signing identity of existing sideloaded installs.

## Documentation hosting

In repository Settings → Pages, set **Source: GitHub Actions**. The **Documentation** workflow builds the static site, checks local links, and deploys it after documentation changes on `master`, or on a manual run.

Expected URL after the first deployment: <https://fuzzycloud.github.io/chabarkhi/>. The colophon is under `/chabarkhi/colophon/`. No JavaScript build tool, CDN font, analytics, or app backend is involved.

## References

- [Flutter Android signing](https://docs.flutter.dev/deployment/android#sign-the-app)
- [GitHub Actions secrets](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets)
- [GitHub custom Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
