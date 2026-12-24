# espanso-mac

The macOS UI for [espanso](https://github.com/espanso/espanso), built with SwiftUI.

Requires **macOS 26 (Tahoe) or later**. It targets Liquid Glass and current SwiftUI
(`glassEffect`, `GlassEffectContainer`, the Observation framework's `@Observable`) directly,
rather than branching for older macOS releases — there is no fallback UI for earlier versions.

It is a single executable, `espanso-ui`, with two modes:

- **App mode** (no arguments): opens the management window.
- **Provider mode** (`espanso-ui <search|form|textview|troubleshoot|welcome|wizard|tray> ...`): a
  short-lived process that espanso starts to show a single window, following its
  [UI protocol](https://github.com/espanso/espanso/blob/dev/docs/src/ch04-05-ui-protocol.md), the
  same one [espanso-win](https://github.com/espanso/espanso-win) follows.

## Screenshots

| Search | Tray flyout |
| --- | --- |
| ![Search window with the triggers, the matches and their files](docs/images/search.png) | ![Flyout of the tray icon, with a switch to disable espanso and a list of actions](docs/images/tray.png) |

| Tray flyout, with Secure Input blocking expansions | Troubleshoot window |
| --- | --- |
| ![Flyout of the tray icon warning that an app is holding Secure Input, with buttons to explain and auto-fix it](docs/images/tray-secure-input.png) | ![Troubleshoot window listing configuration errors and warnings grouped by file](docs/images/troubleshoot.png) |

| Welcome window | Wizard window |
| --- | --- |
| ![Welcome window shown on first run, pointing at the menu bar icon and offering a text field to try espanso](docs/images/welcome.png) | ![First page of the wizard, welcoming the user and offering to get started](docs/images/wizard.png) |

| Form window |
| --- |
| ![Form window built from a layout with a text field, a dropdown, a multiline text field and a checkbox list](docs/images/form.png) |

| Management window |
| --- |
| ![Management window's Matches view, with the sidebar, a list of sample matches and the inspector for the selected one](docs/images/management.png) |

## Development

You need **macOS 26 (Tahoe) or later** and Xcode 26, for the Swift 6.2 toolchain.

```sh
swift build
swift test
swift run EspansoUI                    # opens the management window
```

Provider mode windows read their request from stdin and ignore any already-running espanso, so
you can try one on its own:

```sh
echo '{"protocol_version":1,"title":"espanso","layout":"Hi [[name]]"}' | swift run EspansoUI form
```

`wizard` is the exception: its first message needs `pages`, and it keeps talking over the same
stdin/stdout for every action afterward, so it's easiest to drive through a FIFO:

```sh
mkfifo /tmp/wizard_in
swift run EspansoUI wizard < /tmp/wizard_in &
exec 3>/tmp/wizard_in
echo '{"protocol_version":1,"version":"2.5.0","pages":["welcome"]}' >&3
```

### Running against a real espanso

espanso starts the UI only when it is built **without modulo**, and it looks for an `espanso-ui`
executable next to its own. You need a checkout of
[espanso](https://github.com/espanso/espanso), here assumed to be at `../espanso`:

```sh
cd ../espanso
cargo build -p espanso --release --no-default-features --features native-tls
cd ../espanso-mac
swift build
cp .build/debug/EspansoUI ../espanso/target/release/espanso-ui
```

Use a separate configuration, so that you don't touch your personal one. espanso requires the
folders to exist:

```sh
export ESPANSO_CONFIG_DIR="$PWD/.dev/config"
export ESPANSO_RUNTIME_DIR="$PWD/.dev/runtime"
mkdir -p .dev/config/config .dev/config/match .dev/runtime
[ -f .dev/config/config/default.yml ] || touch .dev/config/config/default.yml
```

Then, in the same terminal, stop your personal espanso if it is running (otherwise both expand
what you type) and start this one:

```sh
espanso=../espanso/target/release/espanso
$espanso daemon &
$espanso cmd search                    # opens the search window
$espanso log                           # includes what the UI writes to stderr
$espanso stop                          # needed before building again
```

`$espanso launcher` starts it like the first time, with the wizard. Its choices are real: they
change what starts at login and the `PATH`, also with the separate configuration above.

### Management window

Unlike the provider-mode windows, the management window (`swift run EspansoUI`, no arguments) is
currently a visual shell: every view shows sample data, hardcoded in `EspansoUICore`'s
`ManagementSampleData`. It doesn't yet read espanso's own match files or settings, so running it
doesn't require a real espanso at all.

### Projects

| Target | Contents |
| --- | --- |
| `EspansoUI` | The AppKit/SwiftUI app: one command per window, plus `main.swift`'s dispatch |
| `EspansoUICore` | Everything that doesn't depend on AppKit: request/reply models, parsing, and view models, so it can be unit-tested without a window |
| `EspansoUICoreTests` | Unit tests for `EspansoUICore` |

## Releases

`.github/workflows/release.yml` builds a signed, notarized `Espanso-Mac-Universal.dmg` and
publishes it as a GitHub release. It runs daily, picks the latest `espanso/espanso` tag it hasn't
released yet, builds `espanso` from that tag **without** the `modulo` feature, builds this repo's
`espanso-ui` as a universal binary, and assembles both into `Espanso.app` with
`scripts/create_bundle.sh`. It can also be run manually (with an optional `espanso_version` input
and a `force` input to rebuild an already-released version).

Signing and notarization need these set on the repo (Settings → Secrets and variables → Actions),
the same way they're set on espanso's own repo:

| Name | Kind | Contents |
| --- | --- | --- |
| `MACOS_CERTIFICATE` | secret | Base64 of your Developer ID Application `.p12` |
| `MACOS_CERTIFICATE_PWD` | secret | Password for that `.p12` |
| `MACOS_CERTIFICATE_NAME` | variable | The certificate's common name, e.g. `Developer ID Application: Your Name (TEAMID)` |
| `MACOS_CI_KEYCHAIN_PWD` | secret | Any password, used only for the temporary CI keychain |
| `APPLE_ID` | secret | Apple ID used for notarization |
| `APPLE_APP_SPECIFIC_PASSWORD` | secret | App-specific password for that Apple ID |
| `APPLE_TEAM_ID` | variable | Your Apple Developer Team ID |

## License

GPL-3.0, same as [espanso](https://github.com/espanso/espanso). See [LICENSE](LICENSE).
