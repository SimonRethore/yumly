# HelloFresh recipe conversions

HelloFresh recipes often count in box containers (« 1 paquet » (pack),
« ½ sachet », « 2 pots ») and name HelloFresh's own-brand products
(« épices italiennes », « sauce asiatique sucrée »). This file lists the
equivalences already used in the catalog, so the same ingredient is
converted the same way from one recipe to the next.

Every conversion made during data entry is also recorded as **A** in the
recipe's line in `TODO_REVIEW.md`.

**Update with every HelloFresh recipe added or edited**: add the new
equivalences, add the recipe to the "Recipes" column of each row it reuses, and flag in
"To harmonize" (« À harmoniser ») any conversion that contradicts an
existing row.

## Method

- **Read the data by number of people.** The page contains quantities for
  1 to 6 people (`__NEXT_DATA__` → `yields`). Use those for the chosen
  `defaultServings`, usually the source's (2 or 4).
- **Container size depends on the number of people.** A « paquet » for 4
  is not two « paquets » for 2: the 4-person version of the dan dan noodles
  keeps a single pack of beef and a single sachet of soy sauce. Always state
  how many people an equivalence applies to.
- **Check against the nutrition facts.** They are given per serving (kcal,
  fat, protein, salt). Recomputing from the estimated quantities validates a
  weight (beef, cheese, peanut butter) or a volume of soy sauce (via the
  salt).
- **An explicit quantity (g, ml) always wins** over an estimate.

## Containers: weights and volumes used

| HelloFresh ingredient | Source quantity | Serves | Catalog | Recipes |
| --- | --- | --- | --- | --- |
| Beurre | 2 cc | 2 people | 10 g (1 cc ≈ 5 g) | Porc mexicain, Orzotto toscane |
| Beurre | 2 cs / 2,5 cs | 4 people | 30 g / 35 g (1 cs ≈ 15 g) | Mijoté abricots, Orzo ail-citron |
| Beurre de cacahuètes | 2 tubes / 2 pots | 2 people | 30 g (≈ 15 g each) | Wok nouilles, Dan dan |
| Beurre de cacahuètes | 4 tubes | 4 people | 80 g (20 g each) | Mafé |
| Broccolini | 1 sachet | 2 people | 150 g | Riz sauté broccolini |
| Cacahuètes non salées | 1 sachet | 2 people | 20 g | Dan dan, Riz sauté broccolini |
| Chair à saucisse | 1 paquet | 2 people | 250 g | Porc mexicain |
| Chair de tomates | 1 paquet | 2 people | 400 g | Porc mexicain |
| Chutney d'abricots | 1 sachet | 4 people | 120 g | Mijoté abricots |
| Amandes effilées | 1 sachet | 4 people | 30 g | Mijoté abricots |
| Concentré de tomates | 1 (no unit) | 4 people | 70 g (small can) | Mafé |
| Concentré de tomates | ½ sachet | 2 people | 35 g | Mijoté porc petits pois |
| Copeaux de grana padano | 1 sachet | 2 people | 20 g (checked against fat) | Orzotto toscane |
| Crème épaisse | 1 pot | 2 people | 10 cl | Porc mexicain |
| Crème épaisse | 1 pot | 4 people | 30 cl | Orzo ail-citron |
| Crème liquide | 2 paquets | 4 people | 40 cl (20 cl per pack) | Mijoté abricots |
| Crème liquide | 1 paquet | 2 people | 20 cl of light cream (checked against fat) | Mijoté porc petits pois |
| Crevettes | 1 paquet | 2 people | 160 g | Orzotto toscane |
| Émincés de porc marinés à la mexicaine | 1 paquet | 2 people | 250 g of émincés de porc (checked against protein) + ½ c. à c. of épices mexicaines per person | Mijoté porc petits pois |
| Épinards | 1 sachet | 2 people | 100 g | Orzotto toscane |
| Huile de sésame | 1 sachet | 2 people | 1 cl (checked against fat) | Riz sauté broccolini |
| Petits pois en conserve | 1 pièce | 2 people | one 400 g can (280 g drained) | Mijoté porc petits pois |
| Sauce soja | 1 sachet | 2 people | 3 cl (checked against salt) | Dan dan |
| Sauce soja | 1 sachet, of which the step uses « 10 ml par personne » | 2 people | 2 cl (the step's quantity) | Riz sauté broccolini |
| Sauce sriracha | 1 sachet | 2 people | 2 c. à c. | Riz sauté broccolini |
| Sauce soja | 1 sachet | 4 people | 4 cl | Nasi goreng |
| Tomates semi-séchées | 1 paquet | 2 people | 50 g | Orzotto toscane |
| Viande hachée au bœuf | 1 paquet | 2 people | 240 g (checked against protein) | Dan dan |

## Stock

HelloFresh gives stock in ml, or sometimes in cubes (« ½ cube », kept as is). The catalog converts it to cubes:
**1 cube up to 500 ml**, 2 cubes above that (325 to 400 ml → 1 cube;
800 ml → 2 cubes). The water is given in the step, in proportion to the
grain (« 27 cl pour 100 g d'orzo ») or per person, as described in
`docs/RECIPE_FORMAT.md`.

## Fresh herbs

| HelloFresh | Serves | Catalog |
| --- | --- | --- |
| Coriandre, 1 sachet | 4 people | 1 bouquet |
| Coriandre, ½ sachet | 2 people | quelques brins |
| Persil, 1 sachet | 4 people | ½ bouquet |
| Persil, ½ sachet | 2 people | quelques brins |
| Persil, 5 g | 4 people | quelques brins |
| Ciboulette, 1 sachet | 4 people | quelques brins |
| Coriandre et menthe, 10 g | 4 people | quelques brins of each |

## House blends and sauces

| HelloFresh | Serves | Catalog | Recipe |
| --- | --- | --- | --- |
| Curcuma en poudre, ½ sachet | 2 people | 1 c. à c. | Porc mexicain |
| Paprika fumé, ½ sachet | 2 people | 1 c. à c. | Mijoté porc petits pois |
| Herbes de Provence, ½ sachet | 2 people | 1 c. à c. | Mijoté porc petits pois |
| Coriandre moulue, ⅔ sachet | 2 people | 1 c. à c. | Dan dan |
| Épices mexicaines, ½ sachet | 2 people | 3 c. à c. | Porc mexicain |
| Épices du Moyen-Orient, 2 sachets | 4 people | 4 c. à c. of mélange d'épices marocain | Mijoté abricots |
| Épices africaines, 1⅓ sachet | 4 people | 1 c. à c. of paprika + 1 pincée of piment de Cayenne | Mafé |
| Épices italiennes, 1⅓ sachet | 4 people | 2 c. à s. of herbes italiennes | Orzo ail-citron |
| Épices italiennes, ½ sachet (« ça pique ») | 2 people | 1 c. à s. of herbes italiennes + 1 pincée of piment concassé per person | Orzotto toscane |
| Sauce asiatique sucrée, 4 sachets | 4 people | 4 c. à s. of gochujang + 2 c. à s. of miel | Bibimbap |
| Sauce asiatique sucrée, 4 sachets | 4 people | 3 c. à s. of sauce d'huître + 1 c. à s. of sucre | Nouilles bœuf thaï |
| Sauce asiatique sucrée, 1 sachet (vegetarian dish) | 2 people | 2 c. à s. of kecap manis | Riz sauté broccolini |
| Pâte épicée javanaise, 2 sachets | 4 people | 4 c. à s. of kecap manis + 2 c. à c. of sambal oelek | Nasi goreng |
| Oignons frits, ⅔ sachet | 4 people | « pour servir » | Nasi goreng |

The « sauce asiatique sucrée » varies from recipe to recipe: replace it
based on the dish's flavor, not with a fixed equivalent.

## Labels

| HelloFresh | Catalog (`ingredientId`) |
| --- | --- |
| Riz | Riz basmati (`riz`) |
| Riz au jasmin | Riz jasmin (`riz-jasmin`), when the source specifies it |
| Semoule | Semoule moyenne |
| Poivron | Poivron rouge (`poivron-rouge`) |
| (Mini) Concombre | Concombre |
| Viande hachée au bœuf | Bœuf haché (`boeuf-hache`) |
| Crevettes | Crevettes décortiquées (`crevettes`) |
| Fromage râpé à l'italienne | Parmesan râpé (`parmesan-rape`) |
| Salade en sachet | Salade roquette-mâche |
| Crème épaisse | Crème fraîche épaisse |
| Oignon nouveau, 1 botte | Oignon nouveau (cébette), « 1 botte » |
| Oignon nouveau, 25 g | Oignon nouveau (cébette), 1 pièce |
| Piment | Piment rouge frais (`piment-rouge`), same fraction |
| Gingembre frais, in cm | Gingembre frais, same wording (« 1 cm ») |
| Vinaigre balsamique noir | Vinaigre balsamique (`vinaigre-balsamique`) |
| cs / cc | `c_a_s` / `c_a_c` |

## To harmonize (« À harmoniser »)

These conversions differ from one recipe to another and await a decision
(see also `TODO_REVIEW.md`):

- **« Tête d'ail »** (head of garlic): HelloFresh actually means a clove (gousse). The catalog
  counts 1 tête = 1 gousse in 7 recipes (Mafé, Mijoté abricots, Orzo
  ail-citron, Bibimbap, Nasi goreng, Nouilles bœuf thaï, Aiguillettes
  teriyaki), but 1 tête = 2 gousses in the Wok de nouilles and the Dan dan.
- **Beurre de cacahuètes**: 20 g per tube in the Mafé (4 people), about
  15 g in the Wok and the Dan dan (2 people), based on the nutrition
  facts. The tubes may come in different sizes depending on the box.
- **Épices italiennes**: 1.5 c. à s. of herbes italiennes per sachet in
  the Orzo ail-citron, 2 c. à s. plus piment concassé in the Orzotto toscane.
- **« Vinaigre balsamique blanc / riz »**: entered as vinaigre de riz in the
  Mijoté abricots, the Gyudon and the Riz sauté broccolini, and as vinaigre balsamique blanc in the Bibimbap
  and the Orzotto toscane.
