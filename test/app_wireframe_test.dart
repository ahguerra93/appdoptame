import 'dart:ui' show CheckedState;

import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/common/widgets/signed_pet_photo.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/presentation/login_screen.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/presentation/adoption_overview_screen.dart';
import 'package:appdoptame/features/pets/presentation/catalog_pet_detail_screen.dart';
import 'package:appdoptame/features/pets/presentation/complete_profile_screen.dart';
import 'package:appdoptame/features/pets/presentation/favorite_pets_screen.dart';
import 'package:appdoptame/features/pets/presentation/id_verification_screen.dart';
import 'package:appdoptame/features/pets/presentation/pet_detail_screen.dart';
import 'package:appdoptame/features/pets/presentation/pets_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

void main() {
  testWidgets('login opens Inicio, then the dashboard and Bimba detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    var bimbaIsFavorite = false;
    final catalog = FakePetCatalogRepository(
      onFind: (_) async => CatalogPetProfile(
        pet: catalogBimba.copyWith(isFavorite: bimbaIsFavorite),
        shelterName: 'Santuario Maison Amatlan (Bull and Bear)',
        gallery: const [],
      ),
      onSetFavorite: (_, _, isFavorite) async => bimbaIsFavorite = isFavorite,
    );
    await tester.pumpWidget(auth.buildApp(catalogRepository: catalog));
    await tester.pumpAndSettle();

    final loginButton = find.byKey(const Key('loginButton'));
    final greeting = tester.widget<Text>(find.text('¡Hola!'));
    final subtitle = tester.widget<Text>(
      find.text('Tu próximo gran amigo te espera.'),
    );
    final buttonLabel = find.descendant(
      of: loginButton,
      matching: find.byType(Text),
    );
    expect(greeting.style?.fontFamily, 'Outfit');
    expect(greeting.style?.fontWeight, FontWeight.w900);
    expect(subtitle.style?.fontFamily, 'Nunito');
    expect(subtitle.style?.fontWeight, FontWeight.w500);
    expect(
      DefaultTextStyle.of(tester.element(buttonLabel)).style.fontFamily,
      'Nunito',
    );
    expect(tester.widget<FilledButton>(loginButton).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('emailField')),
      'demo@example.com',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), 'password');
    await tester.pump();
    expect(tester.widget<FilledButton>(loginButton).onPressed, isNotNull);

    final passwordField = find.byKey(const Key('passwordField'));
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
    await tester.tap(find.byKey(const Key('passwordVisibilityButton')));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

    FocusManager.instance.primaryFocus?.unfocus();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('¡Hola, user!'), findsOneWidget);
    expect(find.text('¡Qué alegría verte!'), findsOneWidget);
    expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
    expect(find.bySemanticsLabel('Notificaciones'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Bimba'), findsNothing);

    await tester.tap(find.text('¡Adopta aquí!'));
    await tester.pumpAndSettle();
    expect(find.text('Adopta'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('¡Qué alegría verte!'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Adopta'));
    await tester.pumpAndSettle();
    expect(find.text('Bimba'), findsOneWidget);
    final featuredImage = find.descendant(
      of: find.byKey(ValueKey(catalogBimba.id)),
      matching: find.byType(SignedPetPhoto),
    );
    expect(featuredImage, findsOneWidget);

    final dashboardScroll = tester.state<ScrollableState>(
      find.byType(Scrollable),
    );
    await tester.drag(find.byType(Scrollable), const Offset(0, -80));
    await tester.pumpAndSettle();
    final dashboardOffset = dashboardScroll.position.pixels;
    expect(dashboardOffset, greaterThan(0));

    expect(
      find.bySemanticsLabel(RegExp('Ver detalles de Bimba')),
      findsOneWidget,
    );
    await tester.tapAt(tester.getCenter(featuredImage));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
    expect(find.text('Bimba'), findsOneWidget);
    expect(find.text('Adopta'), findsNothing);

    final favorite = find.byKey(const Key('petFavoriteButton'));
    expect(tester.widget<IconButton>(favorite).isSelected, isFalse);
    await tester.tap(favorite);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(favorite).isSelected, isTrue);
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);

    final adopt = find.widgetWithText(FilledButton, 'Adoptar');
    await tester.scrollUntilVisible(adopt, 200);
    final detailScroll = tester.state<ScrollableState>(find.byType(Scrollable));
    final detailOffset = detailScroll.position.pixels;
    expect(find.text('Personalidad'), findsOneWidget);
    expect(find.text('Estado de salud'), findsOneWidget);
    expect(find.text('Nivel de energía'), findsOneWidget);
    expect(
      find.text('Vive en: Santuario Maison Amatlan (Bull and Bear)'),
      findsOneWidget,
    );
    await tester.tap(adopt);
    await tester.pumpAndSettle();
    expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
    expect(
      tester
          .widget<AdoptionOverviewScreen>(find.byType(AdoptionOverviewScreen))
          .petId,
      catalogBimba.id,
    );
    expect(find.text('¡Felicidades!'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Completa tus datos 👀'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(
      find.text('Sube tus documentos y verifica tu identidad ✍️'),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Espera a que tu solicitud se apruebe ✅'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Periodo de prueba 🐶❤️'), findsOneWidget);
    expect(find.text('5'), findsNothing);
    expect(find.textContaining('Purina'), findsNothing);
    final start = find.widgetWithText(FilledButton, 'Comenzar');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    expect(
      tester
          .widget<CompleteProfileScreen>(find.byType(CompleteProfileScreen))
          .petId,
      catalogBimba.id,
    );
    expect(find.text('Completa tus datos'), findsOneWidget);
    final name = find.text('Tu nombre');
    await tester.tap(name);
    await tester.pumpAndSettle();
    expect(name, findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);

    final postalCode = find.text('Código postal');
    final city = find.text('Ciudad');
    final consent = find.byIcon(Icons.radio_button_unchecked);
    final legalCopy = find.textContaining('Política de privacidad');
    final save = find.widgetWithText(FilledButton, 'Guardar');
    for (final label in [
      'Primer apellido',
      'Segundo apellido',
      'Número celular',
      'Ej: 55 0000 0000',
      'Fecha de nacimiento',
      'Dirección',
    ]) {
      final field = find.text(label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      expect(field.hitTestable(), findsOneWidget);
    }
    await tester.ensureVisible(city);
    await tester.pumpAndSettle();
    expect(postalCode.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(postalCode).dy, tester.getTopLeft(city).dy);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(consent, findsNWidgets(2));
    await tester.tap(consent.first);
    await tester.tap(consent.last);
    await tester.tap(legalCopy);
    await tester.pumpAndSettle();
    expect(consent, findsNWidgets(2));
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    for (final copy in [
      'Estoy de acuerdo',
      'Acepto la Política de privacidad',
    ]) {
      final consentLabel = find.bySemanticsLabel(RegExp(copy));
      expect(consentLabel, findsOneWidget);
      expect(
        tester
            .getSemantics(consentLabel)
            .getSemanticsData()
            .flagsCollection
            .isChecked,
        CheckedState.isFalse,
      );
    }

    await tester.tap(save);
    await tester.pumpAndSettle();
    final verification = find.byType(IdVerificationScreen);
    expect(verification, findsOneWidget);
    expect(
      tester.widget<IdVerificationScreen>(verification).petId,
      catalogBimba.id,
    );
    expect(find.text('Sube tus documentos'), findsOneWidget);
    expect(find.textContaining('no mayor a 3 meses'), findsOneWidget);
    expect(find.text('Adopta'), findsNothing);
    final upload = find.text('Subir archivo');
    expect(upload, findsNWidgets(3));
    final documentLabels = [
      'Foto con ID',
      'Identificación oficial',
      'Comprobante de domicilio',
    ];
    for (var index = 0; index < documentLabels.length; index++) {
      final label = find.text(documentLabels[index]);
      final panel = upload.at(index);
      await tester.ensureVisible(panel);
      expect(label, findsOneWidget);
      expect(
        tester.getTopLeft(label).dy,
        lessThan(tester.getTopLeft(panel).dy),
      );
      await tester.tap(panel);
      await tester.pumpAndSettle();
      expect(verification, findsOneWidget);
      expect(upload, findsNWidgets(3));
    }
    final continueButton = find.widgetWithText(FilledButton, 'Continuar');
    await tester.ensureVisible(continueButton);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(verification, findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(verification, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfileScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AdoptionOverviewScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
    expect(detailScroll.position.pixels, detailOffset);

    await tester.tap(adopt);
    await tester.pumpAndSettle();
    expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
    expect(detailScroll.position.pixels, detailOffset);
    await tester.scrollUntilVisible(favorite, -200);
    expect(tester.widget<IconButton>(favorite).isSelected, isTrue);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(PetsDashboardScreen), findsOneWidget);
    expect(dashboardScroll.position.pixels, dashboardOffset);

    await tester.tap(find.text('Bimba'));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(favorite).isSelected, isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PetsDashboardScreen), findsOneWidget);
    expect(dashboardScroll.position.pixels, dashboardOffset);
  });

  testWidgets('login stays usable on a narrow phone with keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    auth.registerFeatureCubits();
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('passwordField')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('passwordField')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard lays out on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSignedInApp(tester, initialLocation: AppRoutes.pets);

    expect(find.text('Bimba'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('favorites and dashboard keep their state across tab switches', (
    tester,
  ) async {
    _usePhoneSize(tester, const Size(390, 760));
    final auth = FakeAuthRepository.signedIn();
    final removed = <String, Set<String>>{};
    final catalog = FakePetCatalogRepository(
      onLoadFavorites: (accountId, _) async => FavoritePetsPage(
        entries: [
          for (final pet in fakeCatalogPets.skip(1))
            if (removed[accountId]?.contains(pet.id) != true)
              savedCatalogPet(pet),
        ],
        hasMore: false,
      ),
      onSetFavorite: (accountId, petId, _) async =>
          (removed[accountId] ??= {}).add(petId),
    );
    final router = await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      auth: auth,
      catalogRepository: catalog,
    );

    final dashboardScroll = tester.state<ScrollableState>(
      find.byType(Scrollable),
    );
    await tester.drag(find.byType(Scrollable), const Offset(0, -80));
    await tester.pumpAndSettle();
    final dashboardOffset = dashboardScroll.position.pixels;
    expect(dashboardOffset, greaterThan(0));

    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.favorites);
    expect(find.byType(FavoritePetsScreen), findsOneWidget);
    expect(find.byType(PetsDashboardScreen), findsNothing);

    final favorites = find.byType(FavoritePetsScreen);
    final gridTab = find.descendant(
      of: favorites,
      matching: find.text('Favoritos'),
    );
    final inProgress = find.text('En proceso');
    final favoritesScroll = tester.state<ScrollableState>(
      find.byType(Scrollable),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('yali'))).dy,
      tester.getTopLeft(find.byKey(const ValueKey('croqueta'))).dy,
    );

    for (final (index, name) in ['Yali', 'Croqueta', 'Luna', 'Coco'].indexed) {
      final cardName = find.text(name);
      await tester.ensureVisible(cardName);
      await tester.pumpAndSettle();
      final offset = favoritesScroll.position.pixels;
      await tester.tap(cardName);
      await tester.pumpAndSettle();
      expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
      expect(find.text(name), findsOneWidget);
      expect(catalog.details.last, fakeCatalogPets[index + 1].id);
      expect(find.byType(FavoritePetsScreen), findsNothing);

      if (index.isEven) {
        await tester.tap(find.byTooltip('Volver'));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(find.byType(FavoritePetsScreen), findsOneWidget);
      expect(favoritesScroll.position.pixels, offset);
    }

    await tester.tap(find.bySemanticsLabel('Adopta'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.pets);
    expect(dashboardScroll.position.pixels, dashboardOffset);
    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    expect(favoritesScroll.position.pixels, greaterThan(0));

    final removeYali = find.byTooltip('Quitar a Yali de favoritos');
    await tester.ensureVisible(removeYali);
    await tester.pumpAndSettle();
    await tester.tap(removeYali);
    await tester.pumpAndSettle();
    expect(find.text('Yali'), findsNothing);

    await tester.ensureVisible(inProgress);
    await tester.tap(inProgress);
    await tester.pumpAndSettle();
    expect(find.text('No tienes adopciones en proceso.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Adopta'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('No tienes adopciones en proceso.'), findsOneWidget);
    await tester.tap(gridTab);
    await tester.pumpAndSettle();
    expect(find.text('Croqueta'), findsOneWidget);
    expect(find.text('Yali'), findsNothing);

    final adopt = find.descendant(
      of: find.byKey(const ValueKey('croqueta')),
      matching: find.widgetWithText(FilledButton, 'Adoptar'),
    );
    await tester.ensureVisible(adopt);
    await tester.tap(adopt);
    await tester.pumpAndSettle();
    expect(
      find.text('El proceso de adopción estará disponible pronto.'),
      findsOneWidget,
    );
    expect(find.byType(CatalogPetDetailScreen), findsNothing);

    for (final name in ['Croqueta', 'Luna', 'Coco']) {
      final remove = find.byTooltip('Quitar a $name de favoritos');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
    }
    expect(find.text('Aún no tienes mascotas favoritas.'), findsOneWidget);
    auth.setAccount(null);
    await tester.pumpAndSettle();
    auth.setAccount(
      const AuthAccount(id: 'another-user', email: 'another@example.test'),
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.favorites);
    await tester.pumpAndSettle();
    expect(find.text('Yali'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Bimba deep link opens above the dashboard tab', (
    tester,
  ) async {
    _usePhoneSize(tester, const Size(390, 740));
    await pumpSignedInApp(
      tester,
      initialLocation: '${AppRoutes.pets}/${AppRoutes.bimba}',
    );
    expect(find.byType(PetDetailScreen), findsOneWidget);
    expect(find.text('Adopta'), findsNothing);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(PetsDashboardScreen), findsOneWidget);
    expect(find.text('Adopta'), findsOneWidget);
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets(
      'complete profile deep link fits enlarged text in ${theme.brightness.name} mode',
      (tester) async {
        _usePhoneSize(tester, const Size(320, 640));
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
        addTearDown(tester.view.resetPadding);
        await pumpSignedInApp(
          tester,
          initialLocation: '/pets/bimba/adopcion/completar-perfil',
          theme: theme,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
        );

        expect(find.byType(CompleteProfileScreen), findsOneWidget);
        final postalCode = find.text('Código postal');
        final city = find.text('Ciudad');
        await tester.ensureVisible(city);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(postalCode).dy,
          lessThan(tester.getTopLeft(city).dy),
        );
        final save = find.widgetWithText(FilledButton, 'Guardar');
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(save.hitTestable(), findsOneWidget);
        expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Volver'));
        await tester.pumpAndSettle();
        expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
      },
    );

    testWidgets(
      'ID verification deep link fits enlarged text in ${theme.brightness.name} mode',
      (tester) async {
        _usePhoneSize(tester, const Size(320, 640));
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
        addTearDown(tester.view.resetPadding);
        await pumpSignedInApp(
          tester,
          initialLocation:
              '/pets/bimba/adopcion/completar-perfil/verificar-identidad',
          theme: theme,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
        );
        expect(find.byType(IdVerificationScreen), findsOneWidget);
        expect(find.text('Sube tus documentos').hitTestable(), findsOneWidget);

        final lastLabel = find.text('Comprobante de domicilio');
        await tester.ensureVisible(lastLabel);
        await tester.pumpAndSettle();
        expect(lastLabel.hitTestable(), findsOneWidget);

        final continueButton = find.widgetWithText(FilledButton, 'Continuar');
        await tester.ensureVisible(continueButton);
        await tester.pumpAndSettle();
        expect(continueButton.hitTestable(), findsOneWidget);
        expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Volver'));
        await tester.pumpAndSettle();
        expect(find.byType(CompleteProfileScreen), findsOneWidget);
      },
    );

    testWidgets(
      'adoption overview fits enlarged text in ${theme.brightness.name} mode',
      (tester) async {
        _usePhoneSize(tester, const Size(320, 640));
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
        addTearDown(tester.view.resetPadding);
        await pumpSignedInApp(
          tester,
          initialLocation: '/pets/bimba/adopcion',
          theme: theme,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
        );

        expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
        final start = find.widgetWithText(FilledButton, 'Comenzar');
        await tester.ensureVisible(start);
        await tester.pumpAndSettle();
        expect(start.hitTestable(), findsOneWidget);
        expect(find.byTooltip('Volver').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'favorites fits enlarged text in ${theme.brightness.name} mode',
      (tester) async {
        _usePhoneSize(tester, const Size(320, 640));
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
        addTearDown(tester.view.resetPadding);
        await pumpSignedInApp(
          tester,
          initialLocation: AppRoutes.favorites,
          theme: theme,
          catalogRepository: FakePetCatalogRepository(
            onLoadFavorites: (_, _) async => FavoritePetsPage(
              entries: fakeCatalogPets.skip(1).map(savedCatalogPet).toList(),
              hasMore: false,
            ),
          ),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
        );
        final yali = find.byKey(const ValueKey('yali'));
        final croqueta = find.byKey(const ValueKey('croqueta'));
        expect(tester.getTopLeft(yali).dx, tester.getTopLeft(croqueta).dx);
        expect(
          tester.getTopLeft(yali).dy,
          lessThan(tester.getTopLeft(croqueta).dy),
        );

        final adopt = find.descendant(
          of: find.byKey(const ValueKey('coco')),
          matching: find.widgetWithText(FilledButton, 'Adoptar'),
        );
        await tester.ensureVisible(adopt);
        await tester.pumpAndSettle();
        expect(adopt.hitTestable(), findsOneWidget);
        expect(
          tester.getSize(find.byTooltip('Quitar a Coco de favoritos')).height,
          greaterThanOrEqualTo(48),
        );
        expect(find.byType(OutlinedButton), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'pet detail fits enlarged text in ${theme.brightness.name} mode',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              maxScaleFactor: 2,
              child: child!,
            ),
            home: const PetDetailScreen(),
          ),
        );
        await tester.pumpAndSettle();

        final back = find.byTooltip('Volver');
        expect(tester.getTopLeft(back).dy, greaterThanOrEqualTo(24));
        final adopt = find.widgetWithText(FilledButton, 'Adoptar');
        await tester.scrollUntilVisible(adopt, 160);
        await tester.pumpAndSettle();
        expect(adopt.hitTestable(), findsOneWidget);
        expect(back.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void _usePhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
