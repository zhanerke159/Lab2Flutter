# Decisions

One line per decision: what we chose, who made it, and the alternative we rejected.

| # | Decision | Owner | Rejected alternative |
| --- | --- | --- | --- |
| 1 | The work is split by features (catalogue / plan / auth+profile), each person owns whole features. | Zhanerke and Balzhan | Split by layers (one does UI, one does data): nobody would ever open the other half. |
| 2 | The catalogue is TheMealDB: a public API with nested ingredients and no key. | Zhanerke | JSONPlaceholder: no nested objects, and we used it in practice. |
| 3 | The meal plans live on MockAPI.io, resource `mealplans`, over https. | Balzhan | A local Mockoon server: a real phone would need the laptop's Wi-Fi address and cleartext http. |
| 4 | `Meal.fromJson` builds the `Ingredient` list from `strIngredient1..20` and `strMeasure1..20`. | Zhanerke | Keeping the raw map and parsing it inside the screen. |
| 5 | Hosts are passed with `--dart-define` and read only in `lib/core/env.dart`. | Zhanerke | Hard-coded URLs, or editing a file per environment. |
| 6 | `package:http` is wrapped once in `ApiClient`; `tool/check_layers.sh` fails on any other import. | Zhanerke | Calling `http.get` from repositories and notifiers. |
| 7 | `ApiException` is sealed and all error texts live in one file, so the switch on it is exhaustive. | Zhanerke | A message string in every screen. |
| 8 | State is `ChangeNotifier` + `provider`; the screen only calls methods and reads state. | Balzhan | Bloc or Riverpod: not in the course, more code for three small notifiers. |
| 9 | Every repository has a deterministic `Fake…` version chosen in `main.dart` with `USE_FAKES=true`. | Balzhan | Fakes only inside tests: the exam demo would depend on the Wi-Fi. |
| 10 | The login token is kept in `flutter_secure_storage`; a 401 clears it and opens the login screen. | Balzhan | The token in `shared_preferences`: it is stored as plain text. |
| 11 | The meals cache is a file in the documents directory, and the stale banner shows only when the cache is used. | Zhanerke | The temporary directory (the system may delete it) or always showing the banner. |
| 12 | Search-as-you-type waits 400 ms and sends the text to `search.php?s=`. | Zhanerke | Filtering a list loaded whole, or one request per keystroke. |
| 13 | The theme (system / light / dark) is stored in `shared_preferences` and switched in Profile. | Balzhan | A hard-coded dark theme, or the choice kept only in memory. |
| 14 | The plan is a list below 600 px and a grid from 600 px, chosen with `LayoutBuilder`. | Balzhan | `MediaQuery` width: it looks at the screen, not at the space the widget really has. |
| 15 | The profile photo is copied to the documents directory and the old file is deleted when it is replaced. | Balzhan | Keeping the picker's temporary path: the file disappears after a restart. |
