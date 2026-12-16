# Contributing

Open an issue before starting a substantial change. Keep pull requests focused
and include tests for behavior changes.

For Flutter UI, theme, and animation changes, follow the
[application design system](docs/design-system.md), including its shared
tokens, component boundaries, accessibility rules, and validation scope.

Before a pull request can be accepted, its author must read [CLA.md](CLA.md)
and check the CLA confirmation in the pull request template. Contributions
and official client binaries remain available under `AGPL-3.0-only`.

Run root `make check` for architecture boundaries, Flutter analysis and unit tests.
Direct Flutter commands run from `apps/flutter`. Keep dependencies directed as
described in the [repository architecture](docs/architecture/repository.md).

Desktop builds include secure storage for custom model API keys. On Windows,
install the C++ ATL component for your MSVC toolset in Visual Studio Installer.
On Linux, install the libsecret development package (`libsecret-1-dev` on
Ubuntu, `libsecret` on Arch). Saving a key at runtime uses the desktop's
unlocked Secret Service keyring.

Local macOS staging targets (`macos-staging-debug`, `macos-staging-profile`,
and `macos-staging-release`) opt into the in-process test StoreKit catalog,
matching staging TestFlight. Purchases in this mode are simulated and do not
validate Apple networking, real payments, or server entitlement verification.
Pro is not automatically unlocked. To intentionally query the staging app's
App Store catalog, pass `MACOS_STAGING_STOREKIT_DEFINES=` to Make. Production
continues to use the remote App Store catalog. Build configuration changes
require rebuilding the app; pushing source does not update an existing binary.

macOS release builds strip local native symbols after generating dSYM files.
The Make targets also save Dart symbols under `build/symbols/macos/<flavor>/dart/`;
native dSYM bundles remain beside the built `.app` in
`build/flutter/macos/Build/Products/Release-<flavor>/`. Archive both sets with the
matching release before rebuilding the same flavor. TestFlight archives also
retain their native symbols under `build/TestFlight/*.xcarchive/dSYMs/`.
The DMG script saves Dart and native symbols under its output directory's
`symbols/<flavor>/` folder. CI retains these separately from public downloads in
the `pomodoist-macos-symbols` artifact for 90 days; keep a durable copy for every
supported release. Dart symbols can be used with `flutter symbolize`.

## Build names and explicit environments

Application names use `Pomodoist-Dev` for development, `Pomodoist-Stg` for
staging, and `Pomodoist` for production, independently of the build mode.
Application IDs, callback schemes and user-data locations remain unchanged.

On Linux, macOS and Windows, `make debug`, `make profile` and `make release`
select the desktop platform automatically. `make build` is an alias for
`make debug`. You can specify the environment with `make staging-debug` or
`make production-release`. For example, on Linux `make staging-debug` runs
`linux-staging-debug`. Use `PLATFORM=linux`, `PLATFORM=macos` or
`PLATFORM=windows` to override detection. The selected platform still requires
its native toolchain.

`make linux` and `make windows` use `linux-debug` and `windows-debug`.
`make macos` keeps its staging default, while `make debug` on macOS builds
the development app.

`make run` starts the local app on the current desktop. Use
`make run DEVICE=emulator-5554` to target a device from `make devices`, or
`make run DEVICE=` to let Flutter choose.

Explicit Make commands use `<platform>-<environment>-<mode-or-action>`:

```sh
make macos-development-debug
make windows-staging-profile
make android-production-debug
make web-staging-release
make ios-staging-debug
make watch-development-profile
make linux-staging-appimage
make macos-production-dmg
make ios-staging-testflight
make all-production-testflight
```

The old `<platform>-<mode>-<environment>` spellings have been removed.
Short commands keep their existing defaults; `make help` lists both forms.
iPhone/iPad Simulator profile commands still run debug. Watch commands retain
Debug/Profile configurations. Explicit Chrome commands are
`chrome-staging-debug`, `chrome-staging-run`, and `chrome-production-release`.
Telegram uses `telegram-staging-debug`, `telegram-staging-local`,
`telegram-production-release`, and `telegram-<staging|production>-deploy`.
Debug uses only the staging test bot; local preview uses in-memory fixtures.
