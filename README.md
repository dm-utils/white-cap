# White Cap

Beach animals brawl on a shrinking island while the tide comes in. Godot 4.7.2 (pinned), GDScript.

Play the test version: https://play.white-cap.steefbeest.nl/ (Android test app: `/android.apk`). Promo site: https://white-cap.steefbeest.nl/.
An iOS preset (landscape on both sides, privacy data declared) is in place for TestFlight; icons: `godot --headless --path . -s res://tools/ios_icons.gd`.

Android test app: `nl.steefbeest.whitecap.debug`, label "White Cap test". It installs next to the old test app
(`com.st33f.whitecap`, label "White Cap"), which no longer updates; local progress does not move to the new app. Sign in
in the new app to get the cloud profile back; uninstall the old app when done with it.

## Run

```
godot --path .                                   # normal start
godot --path . -- --scene=match --seed=123       # debug entry: straight into a scene with a seed
```

Web: `index.html?scene=match&seed=123`.

## Test

```
godot --headless --path . --import
godot --headless --path . res://tests/run_tests.tscn
python -I tools/web_smoke.py build/web           # after exporting the "Web" preset
```

## Layout

| Folder | Contents |
|---|---|
| `sim/` | Pure, deterministic game rules (no nodes, no wall clock, seeded RNG) |
| `bots/` | Bot AI, runs inside the sim tick |
| `view/` | Scenes, animation, effects, camera |
| `ui/` | Screens, HUD, theme |
| `platform/` | `Platform` autoload: the only door to the backend |
| `boot/` | Debug entry point |
| `data/` | Content as JSON |
| `i18n/` | `strings.csv`: every player-facing text, via `tr("KEY")` |
| `assets/` | Art, audio, fonts; every file has a row in `assets/credits.csv` |
| `tests/` | Headless test runner |
| `tools/` | Build and check scripts |

## Rules

- No player-facing string inline: `tr("KEY")`, and the key goes into `i18n/strings.csv` in the same change.
- No asset without a row in `assets/credits.csv` (source, author, licence, date).
- `develop` gets the work; `main` changes only through a pull request the owner merges. Never force-push.

© ST33F. All rights reserved: the source is visible, it is not open source.
