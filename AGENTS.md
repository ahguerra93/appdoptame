# Pet adoption app guidance

- For app bootstrap, theme, routing, or dependency injection, use `.agents/skills/flutter-app-setup/SKILL.md` and only the references relevant to the change.
- For a new feature or a substantial feature refactor, use `.agents/skills/flutter-clean-architecture/SKILL.md`.
- For a new or substantially changed Cubit, use `.agents/skills/flutter-cubit/SKILL.md`.
- Preserve the current product scope and existing behavior. Keep domain code independent of Flutter and transport formats. Run code generation with the active Flutter SDK after changing Freezed types, then format, analyze, and run relevant tests.
