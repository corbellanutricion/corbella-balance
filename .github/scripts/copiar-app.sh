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
# Nombre con el que se instala (lo eligió Azael)
sed -i 's/"short_name": "[^"]*"/"short_name": "Corbella Balance"/' app/manifest.json
sed -i 's/content="CB Balance"/content="Corbella Balance"/' app/index.html
# Sin esto, la pestaña y los avisos usan los iconos "CB" de la landing, que viven en la raíz del dominio
sed -i 's#  <link rel="apple-touch-icon"#  <link rel="icon" type="image/png" href="corbella-icon-192.png">\n&#' app/index.html
sed -i "s#'/icon-192.png'#'corbella-icon-192.png'#g" app/sw.js
# Mientras se prueba, fuera de Google
sed -i '0,/<head>/s//<head>\n  <meta name="robots" content="noindex,nofollow">/' app/index.html

grep -q '"start_url": "/app/"' app/manifest.json && grep -q '"scope": "/app/"' app/manifest.json || { echo "ERROR: manifest"; exit 1; }
grep -q 'noindex' app/index.html && grep -q 'app-title" content="Corbella Balance"' app/index.html && grep -q '"short_name": "Corbella Balance"' app/manifest.json || { echo "ERROR: index.html"; exit 1; }
grep -q 'rel="icon"' app/index.html && ! grep -q "'/icon-192.png'" app/sw.js || { echo "ERROR: iconos"; exit 1; }
echo "Copiado $(git -C "$SRC" rev-parse --short "$REF") a app/"
