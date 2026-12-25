import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:attirra/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Attirra opens on wedding inspiration home', (tester) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();

    expect(find.text('ATTIRRA'), findsOneWidget);
    expect(find.text('Find your look'), findsOneWidget);
    expect(find.text('Every celebration, considered.'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Home fits a mobile viewport with bottom navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();

    expect(find.text('ATTIRRA'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Wear the feeling\nof the moment.')).dy,
      lessThan(400),
    );
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Search and wishlist remain available after reopening', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('outfit-search')),
      'garden',
    );
    await tester.pumpAndSettle();
    expect(find.text('Garden Afterglow'), findsOneWidget);
    expect(find.text('Ivory in Bloom'), findsNothing);

    await tester.tap(find.byTooltip('Add to wishlist'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Garden Afterglow'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Signup validates email and password before creating a profile', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New to Attirra? Create a profile'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name'),
      'Asha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'not-an-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'short',
    );
    await tester.tap(find.text('Create profile'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Style DNA stores regional preferences locally', (tester) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'ATTIRRA Style DNA');

    final traditionField = find.byKey(const ValueKey('style-dna-tradition'));
    await tester.tap(traditionField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save my Style DNA'));
    await tester.pumpAndSettle();
    expect(find.text('Traditional · Tamil inspiration'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and more'));
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'ATTIRRA Style DNA');
    expect(find.text('Traditional · Tamil inspiration'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Cultural studio labels regional attire as inspiration', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'Cultural intelligence studio');

    expect(find.textContaining('not a rulebook'), findsOneWidget);
    for (final region in [
      'Tamil Nadu',
      'Kerala',
      'Telugu traditions',
      'Karnataka',
    ]) {
      final regionTitle = find.text(region);
      await tester.scrollUntilVisible(
        regionTitle,
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(regionTitle, findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Look composer generates a score and saves a look', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'Wedding look composer');

    await tester.tap(find.byKey(const ValueKey('generate-look')));
    await tester.pumpAndSettle();
    expect(find.text('ATTIRRA MatchScore'), findsOneWidget);
    expect(
      find.text(
        'A coordination aid—not a measure of beauty or cultural authenticity.',
      ),
      findsOneWidget,
    );

    final saveLook = find.text('Save complete look');
    await tester.ensureVisible(saveLook);
    await tester.pumpAndSettle();
    await tester.tap(saveLook);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved designs'), findsOneWidget);
    expect(find.text('The Rose Heirloom'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Saved palettes can be compared side by side', (tester) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colour studio'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Save palette'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Generate another palette'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save palette'));
    await tester.pumpAndSettle();

    final firstPalette = find.text('01 · The rose garden').first;
    await tester.ensureVisible(firstPalette);
    await tester.tap(firstPalette);
    await tester.pumpAndSettle();
    final secondPalette = find.text('02 · The marigold hour').first;
    await tester.ensureVisible(secondPalette);
    await tester.tap(secondPalette);
    await tester.pumpAndSettle();

    expect(find.text('Romantic, rooted and radiant'), findsOneWidget);
    expect(find.text('Sunlit, joyful and full of life'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colour studio'));
    await tester.pumpAndSettle();
    expect(find.text('01 · The rose garden'), findsWidgets);
    expect(find.text('02 · The marigold hour'), findsWidgets);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Studio collection opens modules and saves wardrobe ideas', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'All wedding studios');

    expect(find.text('Wedding invitation designer'), findsOneWidget);
    expect(find.text('Fabric & weave explorer'), findsOneWidget);
    expect(find.text('👑'), findsOneWidget);
    expect(find.text('🧵'), findsOneWidget);

    final wardrobe = find.text('My digital wardrobe');
    await tester.ensureVisible(wardrobe);
    await tester.tap(wardrobe);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to my style vault'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saree'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Bridal shopping checklist persists checked items', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'All wedding studios');
    final checklist = find.text('Bridal shopping checklist');
    await tester.ensureVisible(checklist);
    await tester.tap(checklist);
    await tester.pumpAndSettle();

    final ceremonyOutfit = find.text(
      'Choose and tailor ceremony and reception outfits',
    );
    await tester.ensureVisible(ceremonyOutfit);
    await tester.tap(ceremonyOutfit);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'All wedding studios');
    final checklistAgain = find.text('Bridal shopping checklist');
    await tester.ensureVisible(checklistAgain);
    await tester.tap(checklistAgain);
    await tester.pumpAndSettle();

    final checkedTile = tester.widget<CheckboxListTile>(
      find.ancestor(
        of: find.text('Choose and tailor ceremony and reception outfits'),
        matching: find.byType(CheckboxListTile),
      ),
    );
    expect(checkedTile.value, isTrue);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Occasion planner saves an outfit, accessory, and palette', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Occasion planner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mehendi').last);
    await tester.pumpAndSettle();

    final savePlan = find.byKey(const ValueKey('save-event-Mehendi'));
    await tester.ensureVisible(savePlan);
    await tester.pumpAndSettle();
    await tester.tap(savePlan);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Occasion planner'));
    await tester.pumpAndSettle();
    expect(find.text('Outfit: The Rose Heirloom'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Invitation studio previews and saves a local draft', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'All wedding studios');
    final invitation = find.text('Wedding invitation designer');
    await tester.ensureVisible(invitation);
    await tester.tap(invitation);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Couple names'),
      'Asha & Dev',
    );
    await tester.tap(find.text('Preview invitation'));
    await tester.pumpAndSettle();
    expect(find.text('Asha & Dev'), findsWidgets);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
    await tester.tap(find.text('Copy invitation'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Invitation text copied. Use browser print to print or save as PDF.',
      ),
      findsOneWidget,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await tester.tap(find.text('Save invitation draft'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Invitation · Asha & Dev'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Look results copy, edit, and clear actions work', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'Wedding look composer');
    await tester.tap(find.byKey(const ValueKey('generate-look')));
    await tester.pumpAndSettle();

    final copySummary = find.text('Copy / share summary');
    await tester.ensureVisible(copySummary);
    await tester.pumpAndSettle();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
    await tester.tap(copySummary);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Look summary copied. PDF and device share export are not configured.',
      ),
      findsOneWidget,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);

    final editLook = find.text('Edit look');
    await tester.ensureVisible(editLook);
    await tester.pumpAndSettle();
    await tester.tap(editLook);
    await tester.pumpAndSettle();
    expect(find.text('ATTIRRA MatchScore'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('generate-look')));
    await tester.pumpAndSettle();
    final clearLook = find.text('Clear preview');
    await tester.ensureVisible(clearLook);
    await tester.pumpAndSettle();
    await tester.tap(clearLook);
    await tester.pumpAndSettle();
    expect(find.text('ATTIRRA MatchScore'), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Forgot password discloses unavailable Firebase recovery', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Password reset is unavailable until a Firebase authentication service is configured.',
      ),
      findsOneWidget,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Style makeover lab compares both complete looks', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'All wedding studios');
    final makeover = find.text('Style makeover lab');
    await tester.drag(find.byType(ListView).last, const Offset(0, -1100));
    await tester.pumpAndSettle();
    await tester.ensureVisible(makeover);
    await tester.pumpAndSettle();
    await tester.tap(makeover);
    await tester.pumpAndSettle();

    expect(find.text('The Rose Heirloom'), findsWidgets);
    expect(find.text('Ivory in Bloom'), findsWidgets);
    final saveButton = find.byKey(const ValueKey('studio-save'));
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('studio-save')), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Local profile logout requires confirmation', (tester) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New to Attirra? Create a profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name'),
      'Asha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'asha@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wedding123',
    );
    await tester.tap(find.text('Create profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out of this device?'), findsOneWidget);
    await tester.tap(find.text('Stay signed in'));
    await tester.pumpAndSettle();
    expect(find.text('asha@example.com'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Saved look can be removed after reviewing its result', (
    tester,
  ) async {
    _setDesktopSize(tester);
    await tester.pumpWidget(const AttirraApp());
    await tester.pumpAndSettle();
    await _openMoreItem(tester, 'Wedding look composer');
    await tester.tap(find.byKey(const ValueKey('generate-look')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Coordinates with Ivory in Bloom using'),
      findsOneWidget,
    );

    final saveLook = find.text('Save complete look');
    await tester.ensureVisible(saveLook);
    await tester.pumpAndSettle();
    await tester.tap(saveLook);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('The Rose Heirloom'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete saved design'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Your designs will live here'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _openMoreItem(WidgetTester tester, String title) async {
  await tester.tap(find.byTooltip('Profile and more'));
  await tester.pumpAndSettle();
  final item = find.text(title);
  await tester.scrollUntilVisible(
    item,
    400,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void _setDesktopSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
}
