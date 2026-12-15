# Meal Planner

**A Flutter app that lets a person browse recipes from TheMealDB, plan which meal to cook on which day, and get one merged shopping list for everything planned.**

Final Project (continues Lab 2 — REST API Client, approved by the instructor, see [PROPOSAL.md](PROPOSAL.md)). Team: Zhanerke and Balzhan.

## Screenshots

| Catalogue | My plan (phone) |
| --- | --- |
| <img src="docs/screen_catalogue.png" width="260" alt="Catalogue with search"> | <img src="docs/screen_plan.png" width="260" alt="My plan list"> |

| Profile, dark mode | My plan (tablet, grid from 600 px) |
| --- | --- |
| <img src="docs/screen_profile_dark.png" width="260" alt="Profile in dark mode"> | <img src="docs/screen_plan_wide.png" width="420" alt="My plan as a grid"> |

About screen of the release build: [docs/screenshot_about_release.png](docs/screenshot_about_release.png).
Two-minute screen recording of the main flow (login → search → add to plan → plan → dark mode): [docs/demo.mp4](docs/demo.mp4).

## Features

- **Catalogue** — search-as-you-type (400 ms debounce) against TheMealDB, meal detail with ingredients, link to the recipe, "Add to plan" button. Works offline from a file cache with a "stale" banner.
- **My plan** — full create / read / update / delete of meal plans on MockAPI.io; delete button that asks first; the form has validators and a date picker.
- **Shopping list** — ingredients of all not-done planned meals, duplicates merged, "All" and "By meal" modes.
- **Profile** — name, photo (image_picker behind permission_handler), dark mode switch, shopping list, sign out; settings survive a restart.
- **Adaptive** — the plan is a list below 600 px and a grid from 600 px; light and dark themes; usable with the largest system font.
- **Auth** — login (dummyjson.com) → token in secure storage → app opens signed in; a 401 clears the session and opens the login screen.
- **About** — version, build mode, environment and host.

Seven screens: Login · Catalogue · Meal detail · My plan · Plan form · Profile · About (plus Shopping list).

## Run

Requirements: Flutter SDK, an Android device or emulator.

```bash
flutter pub get

# Real APIs (TheMealDB + MockAPI.io + dummyjson.com)
flutter run --dart-define-from-file=env/prod.json

# Fully offline, deterministic fakes (no network needed)
flutter run --dart-define=USE_FAKES=true
```

Hosts are passed through `--dart-define` (`ENV`, `HOST`, `PLAN_HOST`, `AUTH_HOST`) and are read in one file only: `lib/core/env.dart`.

## Build the release

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols-<version> \
  --dart-define-from-file=env/prod.json
```

The APK is signed with our own keystore (`android/key.properties` and `*.jks` are in `.gitignore`). The certificate output is in `docs/apksigner_certs.txt`. The arm64 APK is attached to every [GitHub Release](../../releases).

## Tests and checks

```bash
flutter test            # 125 tests, all offline
flutter analyze         # 0 issues (flutter_lints)
dart format .           # no diff
bash tool/check_layers.sh   # prints nothing when the layers are respected
```

## Architecture

1. `lib/core/` — `ApiClient` (the only place that talks HTTP), sealed `ApiException`, `Env`, token storage, session guard, shared widgets.
2. `lib/features/<name>/` — `catalogue`, `plan`, `auth`, `profile`, `shopping`, `about`, `home`; each has its model, repository, `ChangeNotifier` and screens.
3. Every repository is an interface with an `Http…` and a `Fake…` implementation; they are chosen in one place — `main.dart`.
4. State is managed with `ChangeNotifier` + `provider`; every list has four states: loading · error with Retry · empty · data.
5. `tool/check_layers.sh` fails if `package:http` is imported outside `lib/core/api/` and `*_repository.dart`; `test/` mirrors `lib/`.

## Data

| Resource | Service | Notes |
| --- | --- | --- |
| Catalogue | TheMealDB `https://www.themealdb.com/api/json/v1/1/` | public, no key; nested ingredients are parsed from `strIngredient1..20` / `strMeasure1..20` |
| Meal plans | MockAPI.io, resource `plans` | recipe id, recipe name, thumbnail, day, meal type, servings, done flag, notes |
| Login | dummyjson.com | returns a token that goes to secure storage |

Postman screenshots of the requests are in [docs/postman/](docs/postman/).

## Team

| Area | Owner | Reviewer |
| --- | --- | --- |
| `lib/core/api`, `lib/core/env.dart`, session guard | Zhanerke | Balzhan |
| `lib/features/catalogue`, `shopping`, `about` | Zhanerke | Balzhan |
| `lib/features/plan` | Balzhan | Zhanerke |
| `lib/features/auth`, `lib/core/storage`, `lib/features/profile` | Balzhan | Zhanerke |
| `lib/features/settings` (dark mode), plan grid | Balzhan | Zhanerke |
| Release (keystore, APK, GitHub Releases) | Balzhan | Zhanerke |
| Checks, CHANGELOG, `docs/packages.md` | Zhanerke | Balzhan |
| README, TEAM.md, `docs/decisions.md` | Balzhan | Zhanerke |

Full details, workflow and contributions: [TEAM.md](TEAM.md).

## Decisions

Fifteen one-line decisions, each with its owner and the alternative we rejected: [docs/decisions.md](docs/decisions.md).

## Release checklist

Final release: see [Releases](../../releases).

- [x] 1. `applicationId` is ours (`kz.zhanerke.mealplanner`); app name is "Meal Planner"
- [x] 2. `version:` in `pubspec.yaml` is bumped between releases; `CHANGELOG.md` has an entry for each GitHub Release
- [x] 3. Keystore generated by us; `key.properties` and `*.jks` are in `.gitignore` and not in the history
- [x] 4. Release signed with that keystore — proof: `docs/apksigner_certs.txt`
- [x] 5. Built with `--release --split-per-abi --obfuscate --split-debug-info`; symbols archived per version
- [x] 6. `lib/core/env.dart` is the only file with `fromEnvironment`; `env/prod.json` is used for the release
- [x] 7. About screen shows version, build mode, environment and host — proof: `docs/screenshot_about_release.png`
- [x] 8. `INTERNET` is declared in the main manifest; `CAMERA` is declared because the profile photo uses it
- [x] 9. The app runs end to end with `USE_FAKES=true`
- [x] 10. The real APIs work: catalogue, plan create / edit / delete, login
- [x] 11. `bash tool/check_layers.sh` prints nothing; no `print()` in `lib/`
- [ ] 12. `flutter analyze` 0 issues and `dart format .` no diff — run both and tick
- [x] 13. Two GitHub Releases with the arm64 APK — proof: `docs/screenshot_release_page.png`
- [ ] 14. APK installed from the file on a real phone over mobile data — tick after the check

## Links

- [CHANGELOG.md](CHANGELOG.md)
- [TEAM.md](TEAM.md)
- [docs/packages.md](docs/packages.md)
- [Releases](../../releases)
