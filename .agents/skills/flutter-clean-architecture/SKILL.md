---
name: flutter-clean-architecture
description: Create or substantially refactor a Flutter feature in this app with domain, data, presentation, and feature dependency registration.
---

# Flutter clean architecture

Organize feature code under `lib/features/<feature>/` using only the needed parts of `data`, `domain`, `presentation`, and `di`.

- Domain contains immutable Freezed entities, repository interfaces, and focused use cases. It stays independent of Flutter, storage, and wire formats.
- Data contains implementations and, when an external format exists, Freezed models that own serialization and expose `toEntity()`. Put an entity `toModel()` extension beside the model only when inverse conversion is needed.
- Presentation depends on use cases, never data source or repository implementations.
- Register each feature in its own DI file and compose it from root `initDependencies()`.

Add data sources, cache, and network fallbacks only for real integrations. Test behavior at repository, use case, state, and visible UI boundaries as relevant; regenerate Freezed code, format, and analyze.
