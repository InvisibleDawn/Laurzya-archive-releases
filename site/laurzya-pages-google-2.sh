#!/bin/bash
# Validation Google (2e envoi) : page Confidentialite detaillee, bouton de telechargement sur la page Laurzya Mail,
# et Laurzya Mail 0.10.1 (.deb) dans les telechargements. Sur le SERVEUR : sudo bash laurzya-pages-google-2.sh
set -eu
WEB=/var/www/laurzya
T=$WEB/telechargements
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
wget -q --show-progress -O "$TMP/site.tar.gz" https://raw.githubusercontent.com/Laurzya/Laurzya-archive-releases/claude/project-thread-xlpctz/site/laurzya-site-20261208b.tar.gz
wget -q --show-progress -O "$TMP/mail.deb" https://github.com/Laurzya/Laurzya-mail-releases/releases/download/v0.10.1/Laurzya.Mail_0.10.1_amd64.deb
tar xzf "$TMP/site.tar.gz" -C "$WEB" --strip-components=1
mkdir -p "$T"
mv -f "$TMP/mail.deb" "$T/laurzya-mail_latest_amd64.deb"
chown -R root:root "$WEB"
chmod -R u=rwX,go=rX "$WEB"
echo
echo "Termine :"
ls -l "$WEB/confidentialite.html" "$WEB/mail.html" "$T/laurzya-mail_latest_amd64.deb"
