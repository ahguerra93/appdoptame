# Navigation

Keep `AppRoutes` and `AppRouter` in `lib/config/routing/router.dart`. Use `MaterialApp.router` with one stable `GoRouter` instance. Use route constants rather than repeated literal paths.

Start with simple `GoRoute` entries. Add `StatefulShellRoute.indexedStack` only when persistent bottom navigation is part of the product. Add authentication redirects only when authentication exists; avoid placeholder login routes. Route pages own feature providers and navigation coordination.
