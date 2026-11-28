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