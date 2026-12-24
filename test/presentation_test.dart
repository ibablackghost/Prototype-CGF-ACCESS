import 'package:cgf_access/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  for (final size in [const Size(360, 740), const Size(820, 1024)]) {
    testWidgets('Recherche, clavier, ordre et liquidités à ${size.width}', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      final d = Demo();
      await t.pumpWidget(Access(demo: d));
      await t.pumpAndSettle();
      Future<void> hit(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      await hit(find.byTooltip('Rechercher une valeur'));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'snts');
      await t.pumpAndSettle();
      await hit(find.text('Sonatel').last);
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      await hit(find.text('Acheter'));
      await hit(find.text('Max. 28'));
      expect(find.text('9 000 FCFA'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, '1');
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      await hit(find.byTooltip('Augmenter • Quantité'));
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      expect(find.text('49 000 FCFA'), findsOneWidget);
      expect(find.text('646 000 FCFA'), findsOneWidget);
      await hit(find.text('Vérifier l’ordre'));
      expect(d.free, 695000);
      await hit(find.text('Confirmer la simulation'));
      expect(d.free, 646000);
      expect(find.text('646 000 FCFA'), findsOneWidget);
      await hit(find.text('Voir mes ordres'));
      await hit(find.byTooltip('Accueil'));
      expect(find.text('1 ordre en attente'), findsOneWidget);
      await hit(find.text('1 ordre en attente'));
      await hit(find.text('Annuler l’ordre'));
      await hit(find.text('Confirmer l’annulation'));
      expect(d.free, 695000);
    });
  }
}
