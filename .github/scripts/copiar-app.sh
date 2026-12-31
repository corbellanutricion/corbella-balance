#!/usr/bin/env bash
# Copia la app publicada (repo APP-CORBELLA-BALANCE-, rama main) a app/ de este sitio,
# para que abra en corbellabalance.com/app/. NO se edita nada a mano dentro de app/.
# Uso, desde la raíz de este repo: bash .github/scripts/copiar-app.sh <carpeta_del_repo_de_la_app>
set -euo pipefail
SRC="${1:?falta la carpeta del repo de la app}"
REF="${2:-origin/main}"
[ -f CNAME ] || { echo "ERROR: córrelo desde la raíz del repo de la landing"; exit 1; }
git -C "$SRC" rev-parse --verify --quiet "$REF" >/dev/null || { echo "ERROR: no existe $REF"; exit 1; }
rm -rf app; mkdir app
git -C "$SRC" archive "$REF" index.html sw.js supabase.js manifest.json corbella-icon-192.png corbella-icon-512.png \
  privacy.html delete-account.html bundle | tar -x -C app
rm -f app/bundle/minify.sh

# La app vive en /app/, no en /APP-CORBELLA-BALANCE-/
sed -i 's#/APP-CORBELLA-BALANCE-/#/app/#g' app/manifest.json
# Mientras sea prueba: otro nombre en el celular y fuera de Google
sed -i 's/"short_name": "[^"]*"/"short_name": "CB Prueba"/; s/"name": "[^"]*"/"name": "Corbella Balance (prueba)"/' app/manifest.json
sed -i 's/content="CB Balance"/content="CB Prueba"/; 0,/<head>/s//<head>\n  <meta name="robots" content="noindex,nofollow">/' app/index.html

grep -q '"start_url": "/app/"' app/manifest.json && grep -q '"scope": "/app/"' app/manifest.json || { echo "ERROR: manifest"; exit 1; }
grep -q 'noindex' app/index.html && grep -q 'content="CB Prueba"' app/index.html || { echo "ERROR: index.html"; exit 1; }
echo "Copiado $(git -C "$SRC" rev-parse --short "$REF") a app/"
