# Recipe catalog format

The catalog is a JSON file bundled with the app:
`assets/data/recipes.json`. It is loaded and validated at startup
(`lib/features/recipes/data/catalog_parser.dart`) and by the test
`test/unit/catalog_parser_test.dart` (« le catalogue intégré est valide »).

An invalid catalog does not cause a crash: the app shows an error screen
(with error details in debug mode) and keeps the favorites and the shopping
list.

## Root

| Field           | Type    | Required | Description                                              |
| --------------- | ------- | -------- | -------------------------------------------------------- |
| `schemaVersion` | integer | yes      | Schema version. Only version `1` is accepted.            |
| `isDemo`        | boolean | no       | `true`: demo catalog (a banner is shown).                |
| `recipes`       | list    | yes      | List of recipes.                                         |

Any incompatible schema change must increment `schemaVersion`.
A catalog with an unknown version is **rejected** with an explicit message
(no automatic migration in version 1).

## Recipe

| Field             | Type              | Required | Rules                                                         |
| ----------------- | ----------------- | -------- | ------------------------------------------------------------- |
| `id`              | string            | yes      | Unique and stable (e.g. `curry-lentilles-001`). Never reuse it for another recipe: favorites and lists refer to it. |
| `title`           | string            | yes      |                                                               |
| `description`     | string            | no       |                                                               |
| `imageAsset`      | string            | no       | Path to an image under `assets/recipes/`. Missing → placeholder + warning. |
| `dietTypes`       | list of strings   | no       | `vegetarian`, `vegan`. If the source doesn't say, infer it from the ingredients during data entry (the app infers nothing itself). |
| `origin`          | string            | no       | French label displayed as is (`Indien`, `Mexicain`…).         |
| `course`          | string            | no       | `aperitif`, `entree`, `plat`, `accompagnement`, `dessert`, `petit_dejeuner`, `boisson`. |
| `seasons`         | list of strings   | no       | `printemps`, `ete`, `automne`, `hiver`.                       |
| `months`          | list of integers  | no       | 1 to 12. Feeds the « Mois » (month) filter and the « De saison » (in season) section. |
| `difficulty`      | string            | no       | `facile`, `moyen`, `difficile`.                               |
| `prepTimeMinutes` | integer ≥ 0       | no (0)   |                                                               |
| `cookTimeMinutes` | integer ≥ 0       | no (0)   | Feeds the « Temps de cuisson » (cooking time) filter.         |
| `restTimeMinutes` | integer ≥ 0       | no (0)   | Total time = prep + cooking + rest.                           |
| `defaultServings` | integer ≥ 1       | yes      | Number of servings for the base quantities (people, or pieces if `servingsUnit`). |
| `servingsUnit`    | object            | no       | Count in pieces rather than people: `{ "singular": "cannelé", "plural": "cannelés" }`. Both strings are required. Missing → people. |
| `ingredients`     | list              | yes      | Ordered, see below.                                           |
| `steps`           | list              | yes      | See below.                                                    |
| `equipment`       | list of strings   | no       | Section hidden if empty.                                      |
| `sourceUrl`       | string            | no       | Link to the original recipe, full `http` or `https` address. Shown at the bottom of the recipe page with the site's favicon (`assets/favicons/<domain>.png`, see `tool/favicons.py`). |
| `status`          | controlled value  | no (`realisee`) | `realisee` (already made), `a_tester` (not tested yet) or `a_revoir` (tested, not convincing: left out of the home page sections). |

Unknown controlled values (typo, new value) are **rejected**: first add the
value and its label in
`lib/features/recipes/domain/controlled_values.dart`.

## Ingredient

| Field           | Type        | Required    | Rules                                                   |
| --------------- | ----------- | ----------- | ------------------------------------------------------- |
| `ingredientId`  | string      | yes         | Canonical identifier, shared across recipes.            |
| `name`          | string      | yes         | French label.                                           |
| `category`      | string      | yes         | Product category (see below).                           |
| `quantity`      | number ≥ 0  | no          | Always numeric, never « 2 c. à s. » as text.            |
| `unit`          | string      | if quantity | Normalized unit (see below).                            |
| `quantityNote`  | string      | no          | Free-form non-numeric note: « au goût » (to taste), « quelques brins » (a few sprigs). |

`quantity` and `unit` go together: one without the other is an error.

### Ingredient identifier conventions

- Lowercase, no accents, words separated by hyphens: `creme-fraiche`,
  `huile-olive`, `tomates-concassees`.
- **The same ingredient keeps the same identifier in every recipe**: it is
  the only merge key for the shopping list. Two ingredients with the same
  name but different identifiers are never merged
  (`oignon` ≠ `oignon-rouge`).
- Use the same `name` and the same `category` for a given identifier;
  otherwise a warning is emitted at load time (the first label encountered
  in the list is displayed).

## Units

| Identifier  | Label      | Dimension  | Conversion          |
| ----------- | ---------- | ---------- | ------------------- |
| `g`         | g          | mass       | base                |
| `kg`        | kg         | mass       | 1 kg = 1,000 g      |
| `ml`        | ml         | volume     | base                |
| `cl`        | cl         | volume     | 1 cl = 10 ml        |
| `l`         | l          | volume     | 1 l = 1,000 ml      |
| `piece`     | pièce(s)   | count      | —                   |
| `c_a_c`     | c. à c.    | teaspoon   | none                |
| `c_a_s`     | c. à s.    | tablespoon | none                |
| `pincee`    | pincée(s)  | pinch      | none                |

- Only units of the same dimension are added together (g + kg, ml + cl + l).
- No volume ↔ mass conversion, nor spoon ↔ ml/g: the lines stay
  separate.
- Display: from 1,000 g → kg, from 1,000 ml → l; centiliters are kept if the
  recipe uses them. Calculations keep full precision; rounding only happens
  at display time.

## Product categories (display order)

| Identifier                       | Label                                        |
| -------------------------------- | -------------------------------------------- |
| `fruits_legumes`                 | Fruits et légumes (fruits and vegetables)    |
| `epicerie_seche`                 | Épicerie sèche (dry goods)                   |
| `produits_frais`                 | Produits frais (fresh/chilled foods)         |
| `produits_laitiers_alternatives` | Produits laitiers et alternatives végétales (dairy and plant-based alternatives) |
| `viandes_poissons`               | Viandes et poissons (meat and fish)          |
| `boulangerie`                    | Boulangerie (bakery)                         |
| `epices_condiments`              | Épices et condiments (spices and condiments) |
| `surgeles`                       | Surgelés (frozen foods)                      |
| `boissons`                       | Boissons (drinks)                            |
| `autres`                         | Autres (other)                               |

## Step

| Field   | Type        | Required | Rules                                               |
| ------- | ----------- | -------- | --------------------------------------------------- |
| `order` | integer ≥ 1 | yes      | Unique within the recipe. Steps are sorted by `order`. |
| `text`  | string      | yes      | `\n` for a line break.                              |

Step text is not scaled when the number of people changes. If a step gives
the quantity of an ingredient that is not in the `ingredients` list (water,
for example), it must never be a total:

- **Liquid absorbed by a grain or a legume** (rice, semolina, bulgur, orzo,
  lentils…), including cooking stock: a ratio relative to that ingredient,
  which stays correct whatever the number of people. « Délayer le cube de
  bouillon dans de l'eau chaude, à raison de 23 cl pour 100 g de riz. »
  (Dissolve the stock cube in hot water, 23 cl per 100 g of rice.)
- **Other cases** (sauce, simmering stock, water for a sauce…): quantity
  **per person**. « Délayer le cube de bouillon dans 7,5 cl d'eau chaude
  par personne » (dissolve the stock cube in 7.5 cl of hot water per
  person), « verser 1 à 2 c. à s. d'eau par personne » (pour 1 to 2 tbsp of
  water per person).

Sauces reduce more or less quickly depending on the quantity: add a note
such as « ajouter un peu d'eau si la sauce épaissit trop » (add a little
water if the sauce gets too thick).

For an ingredient **in the list**, the step doesn't repeat its quantity: it
names it (« ajouter la farine », add the flour) or gives a relative share
(« la moitié des tranches de pain de mie », half of the bread slices;
« le beurre, en gardant une noix pour la plaque », the butter, keeping a
knob for the tray). A per-person quantity is still possible when the
ingredient is split across several steps (« 1 c. à c. d'épices par
personne », 1 tsp of spices per person).

## Minimal example

```json
{
  "schemaVersion": 1,
  "recipes": [
    {
      "id": "soupe-poireaux-009",
      "title": "Soupe de poireaux",
      "imageAsset": "assets/recipes/9-soupe-poireaux.jpg",
      "dietTypes": ["vegetarian"],
      "course": "entree",
      "months": [11, 12, 1, 2],
      "difficulty": "facile",
      "prepTimeMinutes": 10,
      "cookTimeMinutes": 25,
      "defaultServings": 4,
      "ingredients": [
        { "ingredientId": "poireau", "name": "Poireau", "quantity": 3, "unit": "piece", "category": "fruits_legumes" },
        { "ingredientId": "sel", "name": "Sel", "category": "epices_condiments", "quantityNote": "au goût" }
      ],
      "steps": [
        { "order": 1, "text": "Émincer les poireaux." },
        { "order": 2, "text": "Cuire 25 minutes puis mixer." }
      ],
      "equipment": ["Faitout", "Mixeur"]
    }
  ]
}
```
