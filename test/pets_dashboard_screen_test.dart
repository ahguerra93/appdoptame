import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/features/pets/presentation/pets_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the heart and swipe gestures work independently', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const PetsDashboardScreen()),
    );
    await tester.pumpAndSettle();

    final bimbaHeart = _heartWithTooltip('Me gusta Bimba');
    final selectedBimbaHeart = _heartWithTooltip('Quitar Me gusta a Bimba');
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    expect(_heartWithTooltip('Me gusta Yali'), findsNothing);
    await tester.tap(bimbaHeart);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(selectedBimbaHeart).isSelected, isTrue);
    await tester.tap(selectedBimbaHeart);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    await tester.tap(bimbaHeart);
    await tester.pumpAndSettle();

    const dogs = ['Bimba', 'Yali', 'Croqueta', 'Luna', 'Coco'];
    for (final (index, dog) in dogs.indexed) {
      final heart = index == 0
          ? selectedBimbaHeart
          : _heartWithTooltip('Me gusta $dog');
      expect(tester.widget<IconButton>(heart).isSelected, index == 0);
      expect(find.text(dog), findsOneWidget);
      final photoPoint = Offset(195, tester.getCenter(heart).dy - 80);
      await tester.timedDragFrom(
        photoPoint,
        Offset(index.isEven ? -180 : 180, 0),
        const Duration(milliseconds: 250),
      );
      await tester.pumpAndSettle();
      expect(find.text(dog), findsNothing);
      expect(heart, findsNothing);
    }

    expect(find.text('Ya viste a todos los perros'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Volver a ver'));
    await tester.pumpAndSettle();
    expect(find.text('Bimba'), findsOneWidget);
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    expect(tester.takeException(), isNull);
  });
}

Finder _heartWithTooltip(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is IconButton && widget.tooltip == tooltip,
);
