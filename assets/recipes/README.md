# Recipe photos

A recipe without a photo (no `imageAsset` field, or a missing file) shows a
placeholder in the brand colors.

Each file must match the `imageAsset` field of a recipe in
`assets/data/recipes.json`. Name: `<number>-<slug>.jpg`, after the recipe id
(`lasagnes-bolognaise-001` → `1-lasagnes-bolognaise.jpg`).

Recommendations: JPEG, 16:10 ratio, about 1600 × 1000 px, under 300 KB, usage
rights checked. A file added here is picked up at the next build, with no other
change.
