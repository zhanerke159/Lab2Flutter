# Changelog

All notable changes to Meal Planner are listed here.
Format: [Keep a Changelog](https://keepachangelog.com/), versions follow semver.
## [1.1.3] - 2026-12-12

### Added
- "Add to plan" button on the meal screen: the plan entry gets the real recipe, so the shopping list works for it.
- Shopping list: new By meal mode (a section per meal) next to the merged All mode.

### Fixed
- The shopping list skips entries added by hand and recipes the server cannot return, instead of showing an error.

### Tests
- Added tests for the "Add to plan" button and for grouping the shopping list by meal.
## 1.1.1

### Added
- Shopping list: ingredients of all not-done planned meals, duplicates merged, checkboxes with a counter (Profile → Shopping list).

### Fixed
- The default host for the meal plan now points to the working MockAPI project.

### Tests
- Added tests for the file cache and for offline search through the cache.
- Added tests for the shopping list.

## [1.1.0] - 2026-12-11
### Added
- Search-as-you-type in the catalogue (400 ms debounce, Enter searches immediately)
- Meal detail shows how often the meal is in the plan and the next date
- A 401 answer with a token clears the session and opens the login screen
- Specific messages for every API error; the broken JSON field is written to the log

### Changed
- One source of error texts for screens and snackbars
- Project formatted with `dart format`

## [1.0.0] - 2026-12-09
### Added
- Catalogue from TheMealDB with search and meal detail (ingredients, links)
- Weekly plan stored in the MockAPI `mealplans` collection (create, edit, delete, mark done)
- Sign-in with token kept in secure storage
- Profile screen with username and photo
- About screen (version, build, environment, licenses)
- Offline cache for meals with a "stale data" banner
- Release build: signed arm64-v8a APK, `--obfuscate`, `env/prod.json`
- Typed API errors (`ApiException`) with loading, error and empty states
- Redesigned profile: avatar, planned/done statistics, settings card with About and Sign out (with confirmation)
- Edit display name in the profile (validated, max 20 characters)