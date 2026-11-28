#!/usr/bin/env python3
"""Favicons des sites sources, intégrés à l'application.

Usage : python3 tool/favicons.py [--force] [--size 64]

Lit les `sourceUrl` de assets/data/recipes.json et, pour chaque site qui
n'a pas encore d'icône, télécharge son favicon : d'abord les icônes
déclarées dans la page d'accueil (`<link rel="icon">`,
`apple-touch-icon`), la plus grande en premier, puis `/favicon.ico`.
L'icône est convertie en PNG carré et enregistrée dans
assets/favicons/<domaine>.png (domaine sans « www. »), le nom que la
fiche recette cherche. Un site sans icône exploitable est signalé :
la fiche affiche alors l'icône de lien par défaut.

`--force` retélécharge aussi les icônes déjà présentes. Les fichiers ne
sont jamais supprimés : retirer à la main l'icône d'un site qui n'est
plus utilisé.
"""

import argparse
import json
import os
import re
import sys
import urllib.request
from html.parser import HTMLParser
from io import BytesIO
from urllib.parse import urljoin, urlparse

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CATALOG = os.path.join(ROOT, "assets", "data", "recipes.json")
OUT_DIR = os.path.join(ROOT, "assets", "favicons")
USER_AGENT = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/130.0 Safari/537.36"
)
TIMEOUT = 15
MAX_BYTES = 2_000_000


def site_key(host):
    """Nom du fichier d'icône : le domaine sans « www. »."""
    host = host.lower()
    return host[4:] if host.startswith("www.") else host


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
        return response.geturl(), response.read(MAX_BYTES)


class IconLinks(HTMLParser):
    """Relève les `<link rel="…icon…" href sizes>` de la page."""

    def __init__(self):
        super().__init__()
        self.icons = []

    def handle_starttag(self, tag, attrs):
        if tag != "link":
            return
        a = {k.lower(): (v or "") for k, v in attrs}
        rel = a.get("rel", "").lower().split()
        if not a.get("href") or not ("icon" in rel or "apple-touch-icon" in rel):
            return
        sizes = [int(n) for n in re.findall(r"(\d+)x\d+", a.get("sizes", ""))]
        size = max(sizes) if sizes else (180 if "apple-touch-icon" in rel else 0)
        self.icons.append((size, a["href"]))


def candidates(source_url):
    """URLs d'icônes à essayer, de la plus prometteuse à la moins."""
    parsed = urlparse(source_url)
    home = f"{parsed.scheme}://{parsed.netloc}/"
    urls = []
    try:
        final_url, html = fetch(home)
        parser = IconLinks()
        parser.feed(html.decode("utf-8", errors="replace"))
        for _, href in sorted(parser.icons, key=lambda i: -i[0]):
            if not href.lower().split("?")[0].endswith(".svg"):
                urls.append(urljoin(final_url, href))
    except Exception as error:  # noqa: BLE001 - on tente /favicon.ico
        print(f"  page d'accueil illisible ({error})")
        final_url = home
    urls.append(urljoin(final_url, "/favicon.ico"))
    if home != final_url:
        urls.append(urljoin(home, "/favicon.ico"))
    return list(dict.fromkeys(urls))


def to_png(data, size):
    image = Image.open(BytesIO(data))
    if image.format == "ICO":
        # Plus grande image du fichier .ico.
        image = image.ico.getimage(max(image.ico.sizes()))
    image.load()
    image = image.convert("RGBA")
    if image.width < 16 or image.height < 16:
        raise ValueError(f"icône trop petite ({image.width}×{image.height})")
    if image.getchannel("A").getextrema()[1] < 32:
        raise ValueError("icône entièrement transparente")
    # Recadrage carré sur fond transparent, sans déformer.
    side = max(image.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.paste(image, ((side - image.width) // 2, (side - image.height) // 2))
    return square.resize((size, size), Image.LANCZOS)


def main():
    args = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    args.add_argument("--force", action="store_true")
    args.add_argument("--size", type=int, default=64)
    options = args.parse_args()

    with open(CATALOG, encoding="utf-8") as f:
        catalog = json.load(f)
    recipes = catalog["recipes"] if isinstance(catalog, dict) else catalog
    sites = {}
    for recipe in recipes:
        url = recipe.get("sourceUrl")
        if url:
            sites.setdefault(site_key(urlparse(url).hostname or ""), url)

    os.makedirs(OUT_DIR, exist_ok=True)
    missing = []
    for key, url in sorted(sites.items()):
        path = os.path.join(OUT_DIR, f"{key}.png")
        if os.path.exists(path) and not options.force:
            continue
        print(f"{key}")
        for icon_url in candidates(url):
            try:
                _, data = fetch(icon_url)
                to_png(data, options.size).save(path, optimize=True)
                print(f"  ok : {icon_url}")
                break
            except Exception as error:  # noqa: BLE001 - candidat suivant
                print(f"  échec : {icon_url} ({error})")
        else:
            missing.append(key)

    print(f"\n{len(sites)} sites, {len(missing)} sans icône.")
    for key in missing:
        print(f"  - {key}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
