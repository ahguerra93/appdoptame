# Pet adoption app guidance

- For app bootstrap, theme, routing, or dependency injection, use `.agents/skills/flutter-app-setup/SKILL.md` and only the references relevant to the change.
- For a new feature or a substantial feature refactor, use `.agents/skills/flutter-clean-architecture/SKILL.md`.
- For a new or substantially changed Cubit, use `.agents/skills/flutter-cubit/SKILL.md`.
- Give each screen its own file and keep its private widgets and UI handlers there. Give reusable widgets focused files named for the component, and pass data and callbacks from the parent so it owns navigation and workflow decisions.
- Keep route definitions and access guards in the router. Test the production router with fake dependencies defined under `test/`, and assert behavior the app actually exposes.
- Place each route-scoped `BlocProvider` in its feature screen or a feature-owned page wrapper. Resolve its GetIt factory in the provider's `create` callback. Keep feature Bloc and Cubit types and factories out of the router. Keep app-wide state at the app root.
- Expose the app-owned `SessionCubit` to routed widgets through `BlocProvider.value`. Read it from widget context for UI state and actions. Pass session state to the router through a listenable for access redirects.
- Keep `build()` focused on widget composition. Declare named handlers and helpers as widget or state methods outside `build()`. Use inline callbacks for simple actions.
- Use enums for known data values such as statuses, roles, and permissions. Map API and database strings to typed values at the data boundary and keep wire names in the data layer.
- Preserve the current product scope and existing behavior. Keep domain code independent of Flutter and transport formats. Run code generation with the active Flutter SDK after changing Freezed types, then format, analyze, and run relevant tests.
