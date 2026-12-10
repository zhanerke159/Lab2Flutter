# PROPOSAL: Meal Planner

## The user and the sentence
A KBTU student who cooks in the dorm finds a dish in the TheMealDB catalogue and plans it for a day and a meal of the week, then ticks it off when it is cooked.

## Scope note
The instructor confirmed in writing (course chat, week 15) that the final project may continue the Lab 2 app (Meal Planner) with our own additional features. All Lab 2 requirements (R1–R45) stay in force; the F1–F18 additions are listed below.

## Features
| Feature | Folder | Owner |
|---|---|---|
| Catalogue: search-as-you-type, detail, offline cache | `lib/features/catalogue` | A |
| Plan: list, create/edit/delete, done status, meal summary | `lib/features/plan` | B (summary: A) |
| Auth, profile and settings (token, username, photo, theme) | `lib/features/auth`, `lib/features/profile` | B |
| About (version, mode, environment, host) | `lib/features/about` | A |

## Screens
Login · Meals list (search, categories) · Meal detail (with "In your plan" summary) · My plan · Plan form (create/edit) · Profile · About.
Every list has loading, empty, error and loaded states.

## Data
- Public API: TheMealDB (`www.themealdb.com`), meals and categories; the search goes to the API's own query (`search.php?s=`).
- CRUD backend: MockAPI.io, resource `mealplans`.
- Model `PlanEntry(id, recipeId, recipeName, day, mealType, servings, done, thumbUrl?, notes?)`; `thumbUrl` and `notes` are nullable.
- Join: `MealPlanSummary` connects a catalogue meal with its plan entries by `recipeId == meal.id` (count, done, next date).
- Sign-in: dummyjson.com `/auth/login` returns the token.

## Storage and device
- Token: secure storage.
- Username and profile photo path: shared preferences.
- Meals cache: file in the documents directory, with a "stale" banner offline.
- Device feature: camera / gallery for the profile photo.

## Split
- A: catalogue, About, `core/api`, session handling (401 to login), meal plan summary, release and checks.
- B: plan screens, auth and profile, dark mode and settings, README and TEAM.md.
- Both: pull requests reviewed by the other person, `docs/decisions.md`.

## Risks
1. The mock backend contains junk data or goes down. → The parser raises `BadResponseException` with the field name, the screen shows a generic error with Retry; the app also runs with `--dart-define=USE_FAKES=true`.
2. No network in the exam room. → Fakes cover every screen; the catalogue is readable from the file cache.