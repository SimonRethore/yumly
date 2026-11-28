import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yumly/features/recipes/data/catalog_parser.dart';
import 'package:yumly/features/shopping_list/data/shopping_list_repository.dart';

import 'package:yumly/features/recipes/presentation/recipe_card.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_app.dart';

const nbsp = ' ';

Future<void> openCurry(WidgetTester tester) async {
  await scrollTo(tester, find.text('Toutes les recettes'));
  await tester.tap(find.text('Curry de lentilles corail').last);
  await tester.pumpAndSettle();
}

Finder navTab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('la fiche présente critères, durées, ingrédients, étapes et '
      'équipements', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpYumly(tester, prefs: await freshPrefs());
    await openCurry(tester);

    expect(
      find.text('Un plat parfumé et réconfortant, prêt en 45 minutes.'),
      findsOneWidget,
    );
    expect(find.text('Indien'), findsOneWidget);
    expect(find.text('Végan'), findsOneWidget);
    expect(find.text('Plat'), findsOneWidget);
    expect(find.text('Facile'), findsOneWidget);
    // Recette déjà réalisée : pas d'étiquette « À tester ».
    expect(find.text('À tester'), findsNothing);
    expect(find.text('Automne, Hiver'), findsOneWidget);
    expect(find.bySemanticsLabel('Préparation : 15${nbsp}min'), findsOneWidget);
    expect(find.bySemanticsLabel('Cuisson : 30${nbsp}min'), findsOneWidget);
    expect(find.bySemanticsLabel('Repos : 0${nbsp}min'), findsOneWidget);
    expect(find.bySemanticsLabel('Total : 45${nbsp}min'), findsOneWidget);

    await scrollTo(tester, find.text('Lentilles corail'));
    expect(find.text('4 personnes'), findsOneWidget);
    expect(find.text('250${nbsp}g'), findsOneWidget);

    final firstStep = find.text(
      'Émincer l’oignon, hacher l’ail et râper le gingembre.',
    );
    await scrollTo(tester, firstStep);
    expect(firstStep, findsOneWidget);
    await scrollTo(tester, find.text('Râpe'));
    expect(find.text('Équipements'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('section Source en bas de la fiche, avec le nom du site', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpYumly(tester, prefs: await freshPrefs());
    await openCurry(tester);

    await scrollTo(tester, find.text('example.com'));
    expect(find.text('Source'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Voir la recette d’origine sur example.com'),
      findsOneWidget,
    );
    // Pas de favicon pour example.com : icône de lien par défaut.
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('section Source : favicon du site quand il est intégré', (
    tester,
  ) async {
    final catalog = const CatalogParser()
        .parse(File('assets/data/recipes.json').readAsStringSync())
        .catalog;
    await pumpYumly(tester, prefs: await freshPrefs(), catalog: catalog);
    await tester.enterText(find.byType(TextField), 'banana');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banana bread').last);
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('kingarthurbaking.com'));
    final favicon = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName ==
              'assets/favicons/kingarthurbaking.com.png',
    );
    expect(favicon, findsOneWidget);
    expect(find.byIcon(Icons.open_in_new), findsNothing);
  });

  testWidgets('pas de section Source sans lien d’origine', (tester) async {
    await pumpYumly(tester, prefs: await freshPrefs());
    await tester.enterText(find.byType(TextField), 'guacamole');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guacamole').last);
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Préparation'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Source'), findsNothing);
  });

  testWidgets('recette à tester : étiquette au-dessus du titre', (
    tester,
  ) async {
    final catalog = const CatalogParser()
        .parse(File('assets/data/recipes.json').readAsStringSync())
        .catalog;
    await pumpYumly(tester, prefs: await freshPrefs(), catalog: catalog);
    await tester.enterText(find.byType(TextField), 'brioche');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brioche perdue').last);
    await tester.pumpAndSettle();

    expect(find.text('À tester'), findsOneWidget);
  });

  testWidgets('recette à revoir : étiquette au-dessus du titre', (
    tester,
  ) async {
    final catalog = const CatalogParser()
        .parse(File('assets/data/recipes.json').readAsStringSync())
        .catalog;
    await pumpYumly(tester, prefs: await freshPrefs(), catalog: catalog);
    await tester.enterText(find.byType(TextField), 'nouilles au boeuf');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouilles au bœuf sauté à la thaï').last);
    await tester.pumpAndSettle();
    expect(find.text('À revoir'), findsOneWidget);
  });

  testWidgets('changer le nombre de personnes recalcule les quantités', (
    tester,
  ) async {
    await pumpYumly(tester, prefs: await freshPrefs());
    await openCurry(tester);
    await scrollTo(tester, find.byTooltip('Retirer une personne'));

    await tester.tap(find.byTooltip('Retirer une personne'));
    await tester.pump();
    await tester.tap(find.byTooltip('Retirer une personne'));
    await tester.pumpAndSettle();
    expect(find.text('2 personnes'), findsOneWidget);
    expect(find.text('125${nbsp}g'), findsOneWidget);
    expect(find.text('200${nbsp}ml'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer une personne'));
    await tester.pumpAndSettle();
    expect(find.text('1 personne'), findsOneWidget);
    // Minimum atteint : le bouton est désactivé.
    final decrease = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.remove),
    );
    expect(decrease.onPressed, isNull);

    await tester.tap(find.text('Revenir à 4 personnes'));
    await tester.pumpAndSettle();
    expect(find.text('250${nbsp}g'), findsOneWidget);
  });

  testWidgets('ajout depuis la fiche sans doublon, avec mise à jour des '
      'portions', (tester) async {
    await pumpYumly(tester, prefs: await freshPrefs());
    await openCurry(tester);
    await scrollTo(tester, find.byTooltip('Retirer une personne'));

    await tester.tap(find.byTooltip('Ajouter une personne'));
    await tester.pump();
    await tester.tap(find.byTooltip('Ajouter une personne'));
    await tester.pumpAndSettle();
    final addButton = find.text('Ajouter à la liste de courses');
    await scrollTo(tester, addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Ajoutée à la liste de courses (6 personnes)'),
      findsOneWidget,
    );
    await dismissSnackBars(tester);

    await scrollTo(tester, find.byTooltip('Retirer une personne'), delta: -250);
    await tester.tap(find.byTooltip('Retirer une personne'));
    await tester.pumpAndSettle();
    await scrollTo(tester, addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Portions mises à jour : 5 personnes'), findsOneWidget);
    await dismissSnackBars(tester);

    await tester.tap(navTab('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('1 recette sélectionnée'), findsOneWidget);
    expect(find.text('Pour 5 personnes'), findsOneWidget);
  });

  testWidgets('recette comptée en pièces : sélecteur, liste de courses', (
    tester,
  ) async {
    final catalog = parseCatalog([
      recipeJson(
        'canneles',
        overrides: {
          'title': 'Cannelés',
          'defaultServings': 12,
          'servingsUnit': {'singular': 'cannelé', 'plural': 'cannelés'},
        },
        ingredients: [ing('lait', quantity: 60, unit: 'cl', name: 'Lait')],
      ),
    ]);
    await pumpYumly(tester, prefs: await freshPrefs(), catalog: catalog);
    await scrollTo(tester, find.text('Toutes les recettes'));
    await tester.tap(find.text('Cannelés').last);
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byTooltip('Retirer 1 cannelé'));
    expect(find.text('12 cannelés'), findsOneWidget);
    expect(find.text('60${nbsp}cl'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer 1 cannelé'));
    await tester.pump();
    await tester.tap(find.byTooltip('Retirer 1 cannelé'));
    await tester.pumpAndSettle();
    expect(find.text('10 cannelés'), findsOneWidget);
    expect(find.text('50${nbsp}cl'), findsOneWidget);
    expect(find.text('Revenir à 12 cannelés'), findsOneWidget);

    final addButton = find.text('Ajouter à la liste de courses');
    await scrollTo(tester, addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Ajoutée à la liste de courses (10 cannelés)'),
      findsOneWidget,
    );
    await dismissSnackBars(tester);

    await tester.tap(navTab('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Pour 10 cannelés'), findsOneWidget);
    expect(find.byTooltip('Ajouter 1 cannelé'), findsOneWidget);
  });

  testWidgets('une recette déjà dans la liste s’ouvre avec les portions de '
      'la liste', (tester) async {
    await pumpYumly(
      tester,
      prefs: await freshPrefs({
        ShoppingListNotifier.key: '{"version":1,"data":[{"recipeId":"curry-lentilles-001","servings":7}]}',
      }),
    );
    await openCurry(tester);

    await scrollTo(tester, find.text('Lentilles corail'));
    expect(find.text('7 personnes'), findsOneWidget);
    expect(find.text('Revenir à 4 personnes'), findsOneWidget);

    final addButton = find.text('Ajouter à la liste de courses');
    await scrollTo(tester, addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Déjà dans la liste de courses (7 personnes)'),
      findsOneWidget,
    );
  });

  testWidgets('favori basculé depuis la fiche et visible dans Favoris', (
    tester,
  ) async {
    await pumpYumly(tester, prefs: await freshPrefs());

    await tester.tap(navTab('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun favori pour l’instant'), findsOneWidget);

    await tester.tap(navTab('Accueil'));
    await tester.pumpAndSettle();
    final card = find.widgetWithText(RecipeCard, 'Guacamole');
    await scrollTo(tester, card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajouter « Guacamole » aux favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Ajoutée aux favoris'), findsOneWidget);
    expect(find.byTooltip('Retirer « Guacamole » des favoris'), findsOneWidget);

    await tester.tap(navTab('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Guacamole'), findsOneWidget);

    // Ouverture du détail depuis les favoris, puis retrait du favori.
    await tester.tap(find.text('Guacamole'));
    await tester.pumpAndSettle();
    expect(find.text('Frais et acidulé, idéal à l’apéritif.'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer « Guacamole » des favoris'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun favori pour l’instant'), findsOneWidget);
  });
}
