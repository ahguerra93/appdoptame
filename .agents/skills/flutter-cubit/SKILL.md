---
name: flutter-cubit
description: Create or substantially change a feature Cubit and its route-owned UI state in this Flutter app.
---

# Flutter Cubit

Default to Cubit. Use Bloc when meaningful independent events, event transforms, or several event sources justify it.

- Keep the Cubit and sealed states in `presentation/cubit`. Inject use cases through the constructor and expose intent verbs such as `load`, `refresh`, and `retry`.
- Represent loading, loaded, and failure states where applicable. Preserve visible data through refresh or next-page failures when it improves the experience.
- Let the route page create a GetIt Cubit in `BlocProvider`; a private child builds and listens to state. Register Cubits as GetIt factories.
- Convert data to domain entities before emission. Show safe user-facing errors and retry for fallible operations.

Test meaningful state sequences and visible outcomes, then format and analyze.
