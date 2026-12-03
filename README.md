# Appdóptame

A Flutter pet adoption prototype with a Spanish login screen and three tabs: Inicio, Adopta, and Favoritos. The app currently has presentation code only: no backend or authentication service is connected.

## Run

```sh
flutter pub get
flutter run
```

Enter any nonempty email and password to enable **Iniciar sesión** and open **Inicio**. Swipe through the shelter and recent-arrival previews, or tap **¡Adopta aquí!** to open the dashboard. Use the heart in the bottom bar to open **Favoritos**. Removing a demo favorite or switching to **En proceso** updates the current app session. The dashboard and Favorites cards open Bimba's preview profile. **Filtros** remembers selections for the current session and the dashboard continues to show Bimba. Registration, password recovery, social sign-in, and notifications are visual placeholders for future screens.

The dog photos and the Nunito and Outfit font files are bundled under `assets/`, so the interface does not need to fetch them at runtime. Shared theme tokens live in `lib/`, and each feature currently contains only a `presentation/` folder.
