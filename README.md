# espanso-mac

The macOS UI for [espanso](https://github.com/espanso/espanso), built with SwiftUI.

Requires **macOS 26 (Tahoe) or later**. It targets Liquid Glass and current SwiftUI
(`glassEffect`, `GlassEffectContainer`, the Observation framework's `@Observable`) directly,
rather than branching for older macOS releases — there is no fallback UI for earlier versions.

It follows the same UI protocol as [espanso-win](https://github.com/espanso/espanso-win):
[`docs/ch04-05-ui-protocol.md`](https://github.com/espanso/espanso/blob/dev/docs/src/ch04-05-ui-protocol.md).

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

## License

GPL-3.0, same as [espanso](https://github.com/espanso/espanso). See [LICENSE](LICENSE).
