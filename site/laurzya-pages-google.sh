#!/bin/bash
# Met a jour les pages du site laurzya.com (page Laurzya Mail + Confidentialite pour la validation Google),
# sans toucher aux telechargements. Sur le SERVEUR : sudo bash laurzya-pages-google.sh
set -eu
WEB=/var/www/laurzya
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
wget -q --show-progress -O "$TMP/site.tar.gz" https://raw.githubusercontent.com/Laurzya/Laurzya-archive-releases/claude/project-thread-xlpctz/site/laurzya-site-20261207-e.tar.gz
tar xzf "$TMP/site.tar.gz" -C "$WEB" --strip-components=1
chown -R root:root "$WEB"
chmod -R u=rwX,go=rX "$WEB"
echo
echo "Termine. Pages en place :"
ls -l "$WEB/mail.html" "$WEB/confidentialite.html"
