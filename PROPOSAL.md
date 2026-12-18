# PROPOSAL: Meal Planner

## The user and the sentence
A KBTU student who cooks in the dorm finds a dish in the TheMealDB catalogue and plans it for a day and a meal of the week, then ticks it off when it is cooked.

## Scope note
The instructor confirmed in writing (course chat, week 15) that the final project may continue the Lab 2 app (Meal Planner) with our own additional features. All Lab 2 requirements (R1–R45) stay in force; the F1–F18 additions are listed below. Team: Zhanerke (A) and Balzhan (B).

## Features
| Feature | Folder | Owner |
|---|---|---|
| Catalogue: search-as-you-type, detail, offline cache | `lib/features/catalogue` | A |
| Plan: list, create/edit/delete, done status, meal summary | `lib/features/plan` | B (summary: A) |
| Auth, profile and settings (token, username, photo, dark mode) | `lib/features/auth`, `lib/features/profile`, `lib/features/settings` | B |
| About (version, mode, environment, host) and shopping list | `lib/features/about`, `lib/features/shopping` | A |

## Screens
| Screen | What it shows | States |
|---|---|---|
| Login | sign-in form, token to secure storage | validation, button disabled in flight, server error |
| Meals list | search-as-you-type, categories, stale banner offline | loading · error with Retry · empty · data |
| Meal detail | ingredients, link, "In your plan" summary, Add to plan | loading · error · data |
| My plan | list below 600 px, grid from 600 px | loading · error with Retry · empty with action · data |
| Plan form | create and edit, validators, date picker | validation, saving, server error |
| Profile | name, photo, dark mode, shopping list, sign out | data, busy while picking a photo |
| About | version, build mode, environment, host | data |

Also: Shopping list (merged "All" and "By meal" modes).

## Data
- Public API: TheMealDB (`www.themealdb.com`), meals and categories; the search goes to the API's own query (`search.php?s=`).
- CRUD backend: MockAPI.io, resource `mealplans` (base URL in `TEAM.md`).
- Models: `Meal(id, name, category, area, instructions, thumb, ingredients[])` — `ingredients` is a nested list built from `strIngredient1..20`; `PlanEntry(id, recipeId, recipeName, day, mealType, servings, done, thumbUrl?, notes?)` — `thumbUrl` and `notes` are nullable.
- Join: `MealPlanSummary` connects a catalogue meal with its plan entries by `recipeId == meal.id` (count, done, next date).
- Sign-in: dummyjson.com `/auth/login` returns the token.

## Storage and device
- Token: secure storage.
- Username, profile photo path and theme: shared preferences.
- Meals cache: file in the documents directory, with a "stale" banner offline.
- Device feature: camera / gallery for the profile photo.

## Split
- A: catalogue, About, shopping list, `core/api`, session handling (401 to login), meal plan summary, checks (`flutter analyze`, `tool/check_layers.sh`), CHANGELOG.
- B: plan screens, auth and profile, dark mode and the plan grid from 600 px, release (keystore, APK, GitHub Releases), README, TEAM.md.
- Both: pull requests reviewed by the other person, `docs/decisions.md`.
- Demo: A shows catalogue, search, offline cache, About; B shows login, plan CRUD, profile and photo, dark mode.

## Risks
1. The mock backend contains junk data or goes down. → The parser raises `BadResponseException` with the field name, the screen shows a generic error with Retry; the app also runs with `--dart-define=USE_FAKES=true`.
2. No network in the exam room. → Fakes cover every screen; the catalogue is readable from the file cache.
