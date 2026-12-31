# Android builds and release verification

Android uses the shared Flutter task, focus, account, voice and integration flows.
Three flavors install side by side, each with its own application ID, launcher
label and deep-link scheme:

| Flavor | Application ID | Launcher label | URL scheme |
| --- | --- | --- | --- |
| `development` | `com.finchforge.pomodoist.dev` | Pomodoist-Dev | `pomodoist-dev` |
| `staging` | `com.finchforge.pomodoist.stg` | Pomodoist-Stg | `pomodoist-stg` |
| `production` | `com.finchforge.pomodoist` | Pomodoist | `pomodoist` |

`apps/flutter/lib/domain/models/app_flavor.dart` declares that table. The Gradle
flavors in `apps/flutter/android/app/build.gradle.kts` and the per-flavor
manifests under `apps/flutter/android/app/src/<flavor>/` must match it, and
`tool/android/test_android_release.py` fails when they drift. The Kotlin
namespace stays `com.finchforge.pomodoist` for all three, so `.MainActivity`
resolves identically everywhere.

The launcher label reaches `android:label` through the `appLabel` manifest
placeholder that each flavor sets in `app/build.gradle.kts`, not through a
`@string/app_name` resource: AGP 9 disables the `resValues` build feature by
default, so `resValue("string", "app_name", …)` fails the build with
`Product Flavor development contains custom resource values, but the feature is
disabled.` Do not reintroduce it.

The launcher **icon** is also per flavor. Each
`apps/flutter/android/app/src/<flavor>/res/mipmap-*/ic_launcher.png` overrides
`src/main/res` for that flavor, so the three installs are distinguishable on the
home screen; the production source set is byte-identical to `src/main`, which is
the artwork an unflavored build would use.

Because the Android Gradle Plugin now declares product flavors, **every** Flutter
Android build must pass `--flavor development|staging|production`. Omitting it
does not fail cleanly: Gradle still satisfies the aggregate `assembleDebug` task,
so the flavored APKs are produced, and Flutter then aborts with "Gradle build
failed to produce an .apk file" because it looked for an unflavored `app-debug.apk`.
Flutter passes the flavor on to Dart as `FLUTTER_APP_FLAVOR`, which `AppFlavor`
reads to keep the entry point and the platform identity in step.

The minimum Android API is 24 (or Flutter's minimum, when higher); compile/target
SDK and NDK come from the Flutter SDK pinned in `.fvmrc`. Keep that pin and
`apps/flutter/pubspec.lock` in source control. Android Gradle Plugin 9.0.1,
Kotlin 2.3.20, Java 17 and core library desugaring 2.1.4 are configured in
`apps/flutter/android/`.

This guide is also the release checklist for issue #50. A successful build does
**not** certify real-device functionality or Google Play approval. Complete the
physical-device matrix below before distributing an official release.

## Local development

Install the pinned Flutter SDK, Java 17, Android SDK command-line/build tools,
GNU Make, Python 3, Bash, and GNU `sort`/`sha256sum` (GNU coreutils on macOS).
On Windows, install Git for Windows so the repository Makefile can use its Bash.
Point `ANDROID_HOME` at the SDK, accept its licenses, and run `flutter doctor -v`.

```sh
make setup-flutter
make android
```

`make setup-flutter` generates the ignored `.env.android` profile from the
`ANDROID__` values in `.env.setup`. `make android` uses that profile, isolates
Gradle state under `build/android/gradle-home`, derives `--flavor` from the
profile's entry point, and writes the debug APK to
`build/flutter/app/outputs/flutter-apk/app-<flavor>-debug.apk` on Windows, macOS,
and Linux — `app-development-debug.apk` for the default profile. Override
`ANDROID_CONFIG` to build against another dotenv or JSON dart-define file, or set
`ANDROID_FLAVOR` to force a flavor.

The entry point follows the profile: `make android` reads `POMODOIST_ENVIRONMENT`
back from the dart-define file and picks `lib/main_development.dart` for `local`,
`lib/main_staging.dart` for `staging`, and `lib/main.dart` for everything else —
production, selfhosted, and any file whose environment cannot be read, such as the
release-only `.env.android.json`. That keeps the configuration and its entry point
in step, because a mismatched pair stops the app at startup with
`Entrypoint/config mismatch`. Set `ANDROID_TARGET` only to force a specific entry
point, for example `make android ANDROID_TARGET=lib/main_staging.dart`.

Debug builds do not require a production key and can use HTTP development
servers. Only the debug manifest permits cleartext traffic; release/profile use
HTTPS. Emulator host loopback is different from device loopback: configure a
reachable development backend explicitly. Existing installations under
`com.example.pomodoist` are a separate app; export/import data or synchronize an
account before removing them.

## Signing: configure once, retain the key

Generate a dedicated upload key **outside the repository**, not a debug key:

```sh
keytool -genkeypair -v -storetype JKS -keyalg RSA -keysize 3072 \
  -validity 10000 -alias pomodoist-upload \
  -keystore "$HOME/pomodoist-upload.jks"
```

Let `keytool` prompt for passwords. Back up the key and credentials in a secure
secret manager. Never commit a keystore or place credentials in dart-defines.
Copy `apps/flutter/android/key.properties.example` to ignored `apps/flutter/android/key.properties`, then
set the absolute keystore path, store password, alias and key password. In Java
properties, backslashes need escaping; forward slashes work for Windows paths.
Alternatively supply the four environment variables below (environment wins):

| Environment variable | `apps/flutter/android/key.properties` property |
| --- | --- |
| `ANDROID_KEYSTORE_PATH` | `storeFile` |
| `ANDROID_STORE_PASSWORD` | `storePassword` |
| `ANDROID_KEY_ALIAS` | `keyAlias` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` |

Gradle fails release task graphs before building when signing is missing, the key
cannot be unlocked, the certificate has expired, or a standard Android debug
key/certificate is supplied. There is no debug-signing fallback. An explicit
production fingerprint is checked by CI in addition to these guards.

With Play App Signing, the AAB is signed by the **upload key**, and Google signs
installed Play APKs with the **app-signing key**. Register the correct package
and certificate fingerprints with any native OAuth provider you enable. A
sideloaded APK signed with the upload key cannot update a Play installation
signed with a different app-signing key. Keep these distribution channels distinct.

## Produce production APK and AAB

```sh
cp tool/android/production.example.json .env.android.json
# Fill the public Turnstile site key; optionally the public Sentry DSN.
python3 tool/android/validate_config.py .env.android.json
bash tool/android/build_release.sh .env.android.json
```

The default official backend is the existing native-production fallback in
`RuntimePublicConfig`: `https://pomodoist.supabase.co`. An explicit
pair must use the same Cloud project and its public `SUPABASE_ANON_KEY`; the
staging backend and service-role/secret keys are rejected. The configuration
validator also rejects unknown fields, duplicate JSON keys, HTTP endpoints,
development unlocks, local StoreKit testing and embedded server/signing secrets.
All dart-defines can be extracted from the client: they are **not secret storage**.

The script resolves the lockfile, builds both release formats with identical
version/configuration, verifies APK/AAB signatures, rejects a debuggable APK,
compares their signing fingerprints and writes:

```text
build/android/release/Pomodoist-Android.apk
build/android/release/Pomodoist-Android.apk.sha256
build/android/release/Pomodoist-Android.aab
build/android/release/Pomodoist-Android.aab.sha256
build/android/release/SHA256SUMS
build/android/release/release.json
build/android/symbols/apk/
build/android/symbols/appbundle/
```

Set `ANDROID_SIGNING_CERT_SHA256` to the expected certificate fingerprint for
an additional local certificate check. Obtain it with `keytool -list -v` against
the upload alias; it is not a password. Keep the matching Dart symbols for crash
symbolication. The AAB is an upload artifact, not an APK that `adb install` accepts.
It stays out of the GitHub release and ships only as the
`pomodoist-android-<sha>` workflow artifact.

`versionName` and `versionCode` default to the version in `apps/flutter/pubspec.yaml`.
`ANDROID_BUILD_NAME`, `ANDROID_BUILD_NUMBER` and `POMODOIST_RELEASE` can override
them. The release value must be a full Git SHA; versionCode must be a positive
integer no greater than 2100000000 and must increase for each new Play upload.
Rebuilding the same source does not automatically allocate a new Play versionCode.

Equivalent Flutter commands, after validating config and setting signing:

```sh
flutter build apk --release --flavor production --dart-define-from-file=.env.android.json \
  --dart-define=POMODOIST_RELEASE="$(git rev-parse HEAD)"
flutter build appbundle --release --flavor production --dart-define-from-file=.env.android.json \
  --dart-define=POMODOIST_RELEASE="$(git rev-parse HEAD)"
bash tool/android/verify_artifacts.sh production
```

`verify_artifacts.sh` and `smoke_test.sh` take the flavor as their only argument
and default to `production`; both reject an unknown flavor rather than guessing.
The verifier checks the artifact against that flavor's application ID, so a
mislabelled or cross-flavored artifact fails. Output paths are flavor-scoped:

```text
build/app/outputs/flutter-apk/app-<flavor>-release.apk
build/app/outputs/bundle/<flavor>Release/app-<flavor>-release.aab
```

## GitHub Actions

`Android validation` runs only on application release tags matching `v*.*.*`,
without production secrets. Ordinary branch pushes, pull requests, server tags
and Windows preview publication do not start it.
It checks packaging/configuration, Android Dart contracts, fails an unsigned
release deliberately, then builds APK/AAB for **all three flavors** using a
disposable non-debug CI key and verifies each against its own application ID.
It installs the release APK on an API 35 x86_64 emulator and checks process launch,
background/resume, and cold/warm native deep-link delivery for the `development`
flavor — the only flavor whose runtime configuration CI can satisfy without
backend credentials; the `staging` and `production` artifacts are compile- and
identity-checked only. CI-only artifacts are explicitly labelled **NOT FOR
DISTRIBUTION** and retained for three days. This smoke test does not validate
authenticated flows, microphone hardware or layouts.

`Android production release` runs manually or on the same `vX.Y.Z` / `vX.Y.Z-rc.N`
tags as desktop releases. It accepts only commits already in `main`, builds from
the lockfile and verifies the expected certificate. It uploads artifacts to the
workflow run; it does **not** automatically submit to Play or publish a store listing.
A manual `build_number` input overrides versionCode; tag names set versionName.

Create a protected GitHub environment named `android-production` with required
reviewers/trusted branch and tag rules. Configure these environment secrets:

| Secret | Purpose |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 encoding of the existing upload keystore |
| `ANDROID_STORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Upload alias |
| `ANDROID_KEY_PASSWORD` | Private-key password |
| `ANDROID_SIGNING_CERT_SHA256` | Expected upload certificate SHA-256, with or without colons |

Configure environment variables `TURNSTILE_SITE_KEY` (required) and `SENTRY_DSN`
(optional). Use GitHub's secret entry flow; do not paste production keys/passwords
into an issue, PR or chat. Keys are decoded only into the ephemeral runner's temp
directory, never uploaded or cached, and removed in an `always()` cleanup step.
Pinned action revisions and SDK/lockfile versions make inputs reviewable; this
workflow does not claim byte-for-byte determinism of signed archives.

## Android behavior and permission boundaries

Internet access is needed in release for authentication, synchronization, voice
services and Calendar integrations. `RECORD_AUDIO` is declared for the existing
recorder's runtime permission request; microphone hardware is optional so task
management remains installable on tablets without a microphone. Denial must not
prevent manual task entry. No background microphone service, storage-wide access,
contacts permission or Android calendar-provider permission is added.

Notifications use a monochrome drawable retained by the resource shrinker, the
existing runtime notification-permission request, and scheduled/boot receivers.
The notification icon is intentionally shared: `ic_notification` lives in
`src/main/res`, and `notification_scheduler.dart` names it by constant string, so
all three flavors would pick up a per-flavor override automatically if the
artwork ever needed to differ. The launcher label and launcher icon are
flavor-specific, as described above; the notification channel IDs are not.
`focus`, `task_start` and `return_reminders` are the same strings in all three
flavors, and no manifest declares a channel — Android scopes runtime channels to
the installing package, so the distinct application IDs already keep the three
installs from sharing a channel or a notification id.
Task and focus reminders use exact timing only when **Alarms & reminders** access
is already allowed by the user in Android settings; otherwise they use inexact
idle-compatible scheduling. A permission revoked between check and scheduling
falls back to inexact. Daily re-engagement reminders remain inexact. No settings
screen is forced open at startup. Doze/OEM restrictions can still delay reminders;
a force-stopped app must be reopened before expecting background delivery.

Android backups and device transfers exclude local databases, files and
preferences, preventing auth sessions and installation-specific state from being
silently copied. Account sync/export is the supported migration path; local-only
data is lost on uninstall unless exported beforehand.

The `app_links` integration owns native callbacks; Flutter's built-in deep-link
handler is disabled to avoid double consumption. Registered hosts are
`login-callback`, `captcha-callback`, `google-calendar-connected`, `focus` and
`purchase-success`; each flavor manifest registers them under that flavor's own
scheme, so a link opens exactly one installed build. Existing Dart validation
still rejects malformed callbacks. Keep `pomodoist://login-callback` and
`pomodoist://captcha-callback` in the production backend's redirect allowlist and
deploy the web CAPTCHA/Calendar callback pages; add the matching `pomodoist-dev://`
and `pomodoist-stg://` entries to the development and staging allowlists.
Google Calendar uses the existing account/server integration, not the device calendar.

### Account entitlements, not Android StoreKit payments

The existing billing configuration only has `storekit` and `stripe` channels.
Android intentionally uses the **guarded `storekit` channel**: the existing
`applePurchasesSupported` check is false on Android and returns before creating a
StoreKit store or purchase stream. Linked-account entitlements remain independent
and continue to grant access. The Android regression test fails if the native
store is initialized and checks that account access remains active.

The flag name does not mean StoreKit runs on Android. This build does not add
Google Play Billing, expose Stripe checkout, or enable fake local purchases.
Account-based access is retained; payment/store-policy review remains a release
gate rather than a claim of automatic Google Play approval.

## Required physical-device acceptance record

Copy this section into the release issue and record build SHA/version, artifact
checksum, signing fingerprint, device model/Android version and pass/fail evidence.
These boxes are deliberately unchecked until someone performs the checks.

- [ ] Install signed APK on at least one physical phone; cold start, relaunch,
  update from the previous same-signer version; no startup errors.
- [ ] Sign in/out with email and enabled OAuth providers; CAPTCHA success,
  cancel/denial and expired links; cold and warm `pomodoist://login-callback`.
- [ ] Create/edit/complete/schedule/reschedule tasks; Today, Upcoming, Timeline,
  recurrence, projects, labels, search and reports; offline edits and reconnect;
  confirm changes appear on iOS/web with the same account.
- [ ] Start/pause/resume/finish Pomodoro; background/lock/unlock, process recreation,
  time-zone change and return after the interval expired; no timer drift/double finish.
- [ ] Grant/deny/revoke microphone; record/transcribe/create a voice task; cancel,
  interruption/backgrounding, network failure and retry; verify temporary cleanup.
- [ ] Grant/deny notification permission; task/focus reminders while locked and
  after reboot/update; exact permission both granted and denied/revoked; cancel
  or edit a reminder and confirm no stale/duplicate delivery.
- [ ] Connect/disconnect Google Calendar, return to the app, and synchronize edits;
  test every other integration enabled for the account.
- [ ] Existing paid entitlement from another platform appears after sign-in and
  refresh; sign-out removes account access; Android never initiates StoreKit.
- [ ] Phone widths around 360/412 dp and tablet width 800 dp, landscape/split view,
  keyboard, large text, dark theme, system back, gestures, scrolling, drag/drop,
  dialogs and screen insets; no overflow or blocked controls.
- [ ] Test a 16 KB page-size Android environment and inspect Play pre-launch report
  for native-library compatibility; run the AAB through Play internal testing.
- [ ] Review store listing, privacy/Data Safety, microphone use and account/payment
  policies; publish only after the outstanding checks have evidence.

Sources: [Flutter Android releases](https://docs.flutter.dev/deployment/android),
[plugin v21 setup](https://pub.dev/packages/flutter_local_notifications/versions/21.0.0),
[Flutter deep links](https://docs.flutter.dev/ui/navigation/deep-linking),
[Android backup rules](https://developer.android.com/identity/data/autobackup).

## F-Droid

The F-Droid edition is **Pomodoist F-Droid** on the device. Its package is
`com.finchforge.pomodoist.fdroid` and its browser callback scheme is
`pomodoist-fdroid`. F-Droid signs its APK. The Google Play AAB and the GitHub
APK continue to use the production package and the existing release workflow.

On Linux or macOS, install Python 3.10+, OpenJDK 17, the Flutter version in
`.fvmrc`, Android command-line tools, SDK platform 36, build-tools 36.0.0,
and NDK 28.2.13676358. Set `ANDROID_HOME` to the SDK root and run these
commands from the repository root.

```sh
bash tool/android/build_fdroid.sh
python3 tool/android/verify_fdroid.py build/flutter/android/fdroid/Pomodoist-FDroid-unsigned.apk
python3 tool/android/render_fdroid_metadata.py --test HEAD \
  > build/flutter/android/fdroid/com.finchforge.pomodoist.fdroid.yml
```

Set `FLUTTER_BIN` if the pinned Flutter executable is outside `PATH`. The
script exports the committed source to a temporary directory and writes
`build/flutter/android/fdroid/Pomodoist-FDroid-unsigned.apk` in the checkout.
To try uncommitted source, use `--prepare` and then `--build-prepared` in a
disposable copy of the checkout. Preparation rewrites the copy's Flutter
manifest and lockfile. The main checkout remains suitable for normal
development and Play builds.

The F-Droid build uses the same public backend as the production Android
release. The Turnstile site key in `fdroid-production.json` is public. The
build disables reporting and excludes the native Android Sentry SDK. Preparation
fetches the pinned Flutter package sources and removes the Android registrations
for purchases, Sentry and desktop 3D rendering. The build omits the desktop 3D
model and compiles SQLite from a checksum-verified source archive. Apple and
regular Android builds continue to use the original Flutter lockfile.

The verifier reads the compiled manifest, checks the package, version, launcher
label and six callback hosts, and rejects debug builds and Play Billing. It also
checks native libraries, excluded assets and unsigned status. The test recipe
accepts stable and `-rc.N` versions and pins the same commit used by the build.
Submission still requires a matching stable release tag.

### Side-by-side smoke test

On a disposable Android emulator, use the regular production APK and a copy of
the F-Droid APK signed with a disposable test key. Keep the unsigned APK intact.

```sh
ANDROID_SERIAL=emulator-5554 bash tool/android/smoke_fdroid.sh \
  /path/to/Pomodoist-Android.apk /path/to/locally-signed-fdroid.apk
```

The test installs both editions, checks that Android resolves each callback to
exactly one matching activity and cold-starts each app through its Focus link.
It uses no account credentials. Complete the interactive checks below separately.

### Release acceptance

1. Deploy the CAPTCHA page and both calendar Edge Functions from the matching
   source. Add `pomodoist-fdroid://login-callback` and
   `pomodoist-fdroid://captcha-callback` to the live Auth redirect allowlist.
   On self-hosted installations these are included in the example configuration.
2. Sign a copy of the F-Droid APK with a temporary test key. Install it and the
   ordinary production APK on the same Android device. Verify local tasks and
   Focus in airplane mode, followed by registration, sign-in, password
   recovery, sync, and the Google and Outlook Calendar browser returns. Verify
   that each custom scheme resolves to its own edition.
3. Run the existing Android release workflow to validate the production APK
   and AAB, including the upload certificate, version code, and application ID.
   Use its build artifacts to check the AAB before a Play upload.
4. For a stable `vX.Y.Z` tag on `main`, render the recipe into an fdroiddata
   checkout. The renderer reads the app version, version code, Flutter version,
   and commit from the tag. For pre-release local verification use
   `--test <git-ref>` and point the recipe at a local clone containing the
   commit.

   ```sh
   python3 tool/android/render_fdroid_metadata.py vX.Y.Z \
     > /path/to/fdroiddata/metadata/com.finchforge.pomodoist.fdroid.yml
   cd /path/to/fdroiddata
   fdroid lint --format com.finchforge.pomodoist.fdroid
   fdroid build --test com.finchforge.pomodoist.fdroid
   ```

5. Submit the recipe to
   [fdroiddata](https://gitlab.com/fdroid/fdroiddata). Describe the optional
   hosted account, Turnstile, and calendar services for the maintainers'
   Anti-Features review. After publication, install from the F-Droid catalog
   and record the version, signer fingerprint, and device acceptance results.
