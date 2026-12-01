# TEAM.md — Weekly Meal Planner

**Topic:** weekly meal planner (TheMealDB catalogue + own `plans` collection)
**Team:** A = <NAME A> (<email>), B = <NAME B> (<email>)

## Backend
- Catalogue: TheMealDB, `https://www.themealdb.com/api/json/v1/1/`
- Collection: MockAPI.io, base URL: `<https://xxxx.mockapi.io/api/v1>` (resource `plans`)
- Postman screenshots: `docs/`

## Owners
Split: **by feature**.

| Area | Owner | Reviewer |
|---|---|---|
| lib/core/api (ApiClient, ApiException) | A | B |
| lib/features/catalogue (model, repo, notifier, list, detail) | A | B |
| lib/features/collection (model, repo, notifier, list, form) | B | A |
| lib/features/auth + core/storage (secure storage) | B | A |
| lib/features/settings (theme, photo, About) | shared (A: About/Env, B: settings/photo) | each other |
| test/ for each feature | same as its feature | other |
| release (keystore, APK, GitHub Releases, README) | shared | each other |

## Workflow
- Branches: `feature/<name>`; merge only through a PR reviewed by the other person (at least one comment per PR).
- Merge: the PR author merges after approval.
- Commit messages name the change (`add offline cache for meals`), never `fix`/`wip`/`final`.
- Commits under own name and email.

## Contributions
Paste `git shortlog -sn` on the day of the defence (neither below 35 %).

## Decisions
1. <decision> — <who>
2. ...

# TEAM

Project: Meal planning application (Lab 2, REST API Client).
Catalog: TheMealDB (https://www.themealdb.com/api.php).
Collection: Meal plans on MockAPI.io.
Members: Zhanerke, Balzhan.

## Backend

- Catalog: TheMealDB, a public API requiring no authorization.
- Collection: MockAPI.io, `meal plans` resource.
- Host: `6b0e82379c7de9cee4065af6.mockapi.io`
- `meal plans` fields: ID, recipe ID, recipe name, thumbnail URL, day, meal type, servings, is-completed status, notes.
- Postman screenshots for the APIs are located in `docs/`.

## Ownership

Feature-based breakdown: A is responsible for the catalog and network layer; B is responsible for the collection, authentication (login), and storage.

| Folder / Area | Owner | Reviewer |
| --- | --- | --- |
| lib/core/api (ApiClient, ApiException) | A | B |
| lib/core/storage (SecureStore) | B | A |
| lib/core/env.dart, About screen | A | B |
| lib/features/catalog | A | B |
| lib/features/plan (collection, form) | B | A |
| lib/features/auth (login, token) | B | A |
| lib/features/settings (theme, filters) | A | B |
| Profile and photos (image selection, permissions) | B | A |
| test/ for each of the folders above | Folder Owner | Folder Reviewer |
| Release: Keystore, APK, GitHub Releases | B | A |
| README.md, CHANGELOG.md, docs/packages.md | A | B |

Shared components (e.g., `tool/check_layers.sh`, common widgets used across the four modes) are developed by A, while B utilizes them.

## Workflow

- Branches are named `feature/<name>`, for example, `feature/plan-model`.
- Direct pushes to `main` are prohibited; branch protection is enabled on GitHub.
- All changes must be submitted via a pull request (PR). Each PR must be reviewed by someone other than the author, with at least one comment provided if any changes are made to the PR.
- Merging is performed by someone other than the PR author.
- Commit messages should describe the specific changes (e.g., "add PlanEntry model with fromJson tests"); avoid labels like "fix," "wip," or "final."
- Commits must be made using the contributor's own name and email address.
- Before starting work: perform a `git pull` on `main`, then create a new branch.
- Flutter version: 3.50.1 (Dart 3.14.0). Please document any updates here.

## Contributions

On the day of the final defense, include the output of `git shortlog -sn` here:

```
(currently empty)
```

## Decisions

1. Work is divided by features rather than by architectural layers. (<Name A> and <Name B>)
2. The catalog is sourced from TheMealDB, and the collection is stored on MockAPI.io. (<Name A> and <Name B>)
3. Nested object structure: the `Ingredient` list is constructed within `Meal.fromJson` by parsing the `strIngredient1..20` and `strMeasure1..20` fields. (<Name A>)
4. The MockAPI host is passed via `--dart-define`; it is not hardcoded. (<Name A>)
5. State is managed using `ChangeNotifier` and a provider. (<Name B>)
6. Mock repositories are created on the very first day; they are enabled by setting `USE_FAKES=true`. (<Name B>)
7. The Flutter version is fixed and shared between the two developers. (<Name B>)