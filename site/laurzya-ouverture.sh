#!/bin/bash
# Sur le SERVEUR : prepare laurzya.com pour l'ouverture au public.
#  - site : forum "en construction", mention Laurzya Mail (100 premiers utilisateurs), capture Laurzya Scan,
#           boutons de telechargement caches automatiquement si le fichier manque
#  - forum : inscriptions fermees, personne ne peut ecrire (sauf l'administrateur), message "en construction"
#  - verification de toutes les pages et de tous les liens de telechargement
# Lancer avec : sudo bash laurzya-ouverture.sh
# Rouvrir le forum plus tard : sudo bash laurzya-ouverture.sh forum-ouvrir
set -eu
B=https://raw.githubusercontent.com/Laurzya/Laurzya-archive-releases/claude/project-thread-khvi8b/site
WEB=/var/www/laurzya
FORUM=/var/www/flarum
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p /var/backups/laurzya-site

vider_cache_forum() {
  U=$(stat -c %U "$FORUM/storage")
  sudo -u "$U" php "$FORUM/flarum" cache:clear >/dev/null && echo "Cache du forum vide."
}

if [ "${1:-}" = "forum-ouvrir" ]; then
  wget -q -O "$TMP/f.php" "$B/laurzya-forum-construction.php"
  php "$TMP/f.php" ouvrir "$FORUM"
  vider_cache_forum
  exit 0
fi

echo "== 1/4 Sauvegarde du site actuel"
SAV=/var/backups/laurzya-site/site-avant-ouverture-$(date +%Y%m%d-%H%M).tar.gz
tar czf "$SAV" -C /var/www --exclude=laurzya/telechargements --exclude=laurzya/windows laurzya
echo "Sauvegarde : $SAV"

echo "== 2/4 Nouvelle version du site"
wget -q --show-progress -O "$TMP/site.tar.gz" "$B/laurzya-site-20261211-ouverture.tar.gz"
tar tzf "$TMP/site.tar.gz" >/dev/null
tar xzf "$TMP/site.tar.gz" -C "$WEB" --strip-components=1
chown -R root:root "$WEB"
chmod -R u=rwX,go=rX "$WEB"
if [ -x /usr/local/bin/laurzya-versions ]; then /usr/local/bin/laurzya-versions >/dev/null && echo "Versions mises a jour."; fi

echo "== 3/4 Forum en construction (lecture seule)"
wget -q -O "$TMP/f.php" "$B/laurzya-forum-construction.php"
php "$TMP/f.php" fermer "$FORUM"
vider_cache_forum

echo "== 4/4 Verification"
OK=1
for p in index mail remote capture archive boot scan pdf linux telechargements confidentialite; do
  c=$(curl -s -o /dev/null -w '%{http_code}' --resolve laurzya.com:443:127.0.0.1 "https://laurzya.com/$p.html" || true)
  [ "$c" = "200" ] && echo "OK      page $p.html" || { echo "PROBLEME page $p.html (code $c)"; OK=0; }
done
echo "-- Fichiers a telecharger (un fichier absent = bouton cache automatiquement sur le site) :"
for f in $(grep -oh 'telechargements/laurzya-[A-Za-z0-9._-]*' "$WEB"/*.html | sort -u); do
  if [ -s "$WEB/$f" ]; then echo "OK      $f"; else echo "ABSENT  $f  (bouton cache)"; fi
done
if grep -qil 'github.com' "$WEB"/*.html; then echo "PROBLEME : lien GitHub trouve dans le site"; OK=0; else echo "OK      aucun lien GitHub"; fi
if grep -qiE 'laurent|invisible_dawn|laurzeya' "$WEB"/*.html "$WEB"/js/site.js; then echo "PROBLEME : nom personnel trouve dans le site"; OK=0; else echo "OK      aucun nom personnel dans le texte du site"; fi
API=$(curl -s --resolve forum.laurzya.com:443:127.0.0.1 https://forum.laurzya.com/api || true)
echo "$API" | grep -q '"allowSignUp":false' && echo "OK      forum : inscriptions fermees" || { echo "PROBLEME forum : inscriptions pas fermees ?"; OK=0; }
echo
[ $OK = 1 ] && echo "TOUT EST PRET." || echo "Il y a au moins un PROBLEME ci-dessus : copie-colle ce resultat a Claude."
echo "Pour revenir en arriere (site) : sudo tar xzf $SAV -C /var/www"
