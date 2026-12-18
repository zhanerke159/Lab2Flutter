# TEAM.md — Meal Planner

**Topic:** weekly meal planner (TheMealDB catalogue + own `mealplans` collection).
**Project:** Lab 2 (REST API Client) continued as the Final Project, as agreed with the instructor (see `PROPOSAL.md`).

## Team

| Role | Name | Email | GitHub |
| --- | --- | --- | --- |
| A | Zhanerke | z_manapaly@kbtu.kz | zhanerke159 |
| B | Balzhan | b_kyzyr@kbtu.kz | bkyzyr |

## Backend

- Catalogue: TheMealDB, public API without a key — `https://www.themealdb.com/api/json/v1/1/`
- Collection: MockAPI.io, base URL `https://6b0e82379c7de9cee4065af6.mockapi.io`, resource `mealplans` (e.g. `GET /mealplans`).
- Login: dummyjson.com, `POST https://dummyjson.com/auth/login` returns the token.
- `mealplans` fields: `id`, `recipeId`, `recipeName`, `thumbUrl` (nullable), `day`, `mealType`, `servings`, `done`, `notes` (nullable).
- Hosts are passed with `--dart-define` (`HOST`, `PLAN_HOST`, `AUTH_HOST`) and read only in `lib/core/env.dart`.
- Postman screenshots of both APIs: `docs/postman/`.

## Owners

Split: **by feature** (the same split as in `PROPOSAL.md`). Each person owns at least one feature end to end and one shared area.

| Area | Owner | Reviewer |
| --- | --- | --- |
| `lib/core/api` (ApiClient, ApiException, error texts), session guard (401 → login) | A (Zhanerke) | B |
| `lib/core/env.dart`, `lib/features/about` | A | B |
| `lib/features/catalogue` (model, repository, cache, search, detail) | A | B |
| `lib/features/shopping` | A | B |
| `lib/features/plan` (model, repository, notifier, list, form) | B (Balzhan) | A |
| `lib/features/auth`, `lib/core/storage` (token in secure storage) | B | A |
| `lib/features/profile` (username, photo) | B | A |
| `lib/features/settings` (dark mode) and the plan grid from 600 px | B | A |
| `test/` for each folder above | owner of the folder | reviewer of the folder |
| Release: keystore, APK, GitHub Releases | B | A |
| Checks: `tool/check_layers.sh`, `flutter analyze`, `CHANGELOG.md`, `docs/packages.md` | A | B |
| `README.md`, `TEAM.md`, `docs/decisions.md` | B | A |

Demo at the defence: A shows catalogue, search, offline cache, About; B shows login, plan CRUD, profile and photo, dark mode.

## Workflow

- Before starting: `git pull` on `main`, then a new branch `feature/<name>` (or `docs/<name>`).
- No direct pushes to `main`; everything goes through a pull request.
- Every PR is reviewed by the other person, with at least one comment on a PR that changed something.
- The PR is merged by the person who is not its author, with a merge commit (not squash), so every commit keeps its author.
- Commit messages name the change (`add PlanEntry model with fromJson tests`), never `fix`, `wip` or `final`.
- Commits are made under your own name and email.
- Flutter version: 3.50.1 (Dart 3.14.0). Any update is written here.

## Contributions

Output of `git shortlog -sn`, pasted on the day of the defence (neither name below 35 %):

```
(paste the output here after the last merge)
```

## Decisions

The full list (with the owner and the rejected alternative for each) is in [docs/decisions.md](docs/decisions.md). The main ones:

1. Work is split by features, not by layers. — Zhanerke and Balzhan
2. The catalogue comes from TheMealDB, the collection lives on MockAPI.io. — Zhanerke and Balzhan
3. Hosts are passed with `--dart-define` and read only in `lib/core/env.dart`. — Zhanerke
4. State is managed with `ChangeNotifier` and `provider`. — Balzhan
5. Every repository has a `Fake…` version, switched on with `USE_FAKES=true`. — Balzhan
6. The Flutter version is fixed and shared between both developers. — Balzhan
