# Dependency injection

Keep the shared GetIt instance and `initDependencies()` in `lib/di/di.dart`. Call `WidgetsFlutterBinding.ensureInitialized()` and initialize dependencies before `runApp`.

Each feature registers its data implementation, repository interface, use cases, and presentation factories in `lib/features/<feature>/di/<feature>_di.dart`; root initialization composes those functions. Register stateless repositories and use cases as lazy singletons where appropriate. Register Cubits as factories so each route visit owns a fresh instance and `BlocProvider` closes it.

Keep registrations replaceable in tests and avoid circular dependencies. Do not access GetIt from domain or data code.
