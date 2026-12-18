#!/usr/bin/env bash
# Publica los programas públicos como repositorio de pacman firmado, en la release «x86_64»
# de este repo de GitHub. Los sistemas que lo tengan en /etc/pacman.conf los actualizan con
# pacman -Syu.
#
#   ./publish.sh              compila todos los públicos y los sube
#   ./publish.sh butaca       compila solo ese (o varios) y sube todos los públicos
#   ./publish.sh --no-build   sube lo que ya haya en ./repo, sin compilar
#
# Forja, python-claude-agent-sdk y wpsradar NO se publican nunca: van solo en las ISOs propias.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$here/repo"
stage="$here/repo-public"
db=zebus3d
tag=x86_64
key=1ACDA386135CF21540973E76156927E2BC0FA4FA   # clave «zebus3d pkgbuilds», solo para firmar

# Recetas que se publican (myprinter da también myprinter-ia).
public=(butaca atalaya myprinter dolphin-video-tools flextile mmd-viewer)

for tool in gpg gh repo-add; do
    command -v "$tool" >/dev/null || { echo "Falta «$tool»." >&2; exit 1; }
done
gpg --list-secret-keys "$key" >/dev/null 2>&1 || { echo "No está la clave de firma $key." >&2; exit 1; }

if [ "${1:-}" = "--no-build" ]; then
    :
elif [ $# -gt 0 ]; then
    for p in "$@"; do
        [[ " ${public[*]} " == *" $p "* ]] || { echo "«$p» no es público (lista public de publish.sh)." >&2; exit 1; }
    done
    "$here/build-all.sh" "$@"
else
    "$here/build-all.sh" "${public[@]}"
fi

# Solo los paquetes públicos, en una carpeta aparte con su propia base de datos.
rm -rf "$stage"; mkdir -p "$stage"
for p in "${public[@]}"; do
    names=$(cd "$here/$p" && bash -c 'source PKGBUILD; printf "%s\n" "${pkgname[@]}"')
    for n in $names; do
        found=0
        for f in "$repo/$n"-r[0-9]*.pkg.tar.zst "$repo/$n"-[0-9]*.pkg.tar.zst; do
            [ -f "$f" ] && cp "$f" "$stage/" && found=1
        done
        [ $found = 1 ] || { echo "No está compilado «$n» en repo/: ejecuta ./publish.sh sin nombres (compila todos)." >&2; exit 1; }
    done
done

cd "$stage"
for f in ./*.pkg.tar.zst; do
    gpg --batch --yes --local-user "$key" --detach-sign --no-armor -o "$f.sig" "$f"
done
repo-add -q --sign --key "$key" "$db.db.tar.zst" ./*.pkg.tar.zst
# GitHub no guarda enlaces simbólicos: zebus3d.db y zebus3d.files, como ficheros de verdad.
for l in "$db.db" "$db.db.sig" "$db.files" "$db.files.sig"; do
    cp --remove-destination "$(readlink -f "$l")" "$l"
done
gpg --export --armor "$key" > "$here/$db.gpg"
cp "$here/$db.gpg" .

# La release: se crea la primera vez; después se quitan los ficheros viejos y se suben los nuevos.
cd "$here"
gh release view "$tag" >/dev/null 2>&1 || gh release create "$tag" --title "Repositorio de pacman (x86_64)" \
    --notes "Paquetes firmados para pacman. Instrucciones en el README."
mapfile -t old < <(gh release view "$tag" --json assets -q '.assets[].name')
for a in "${old[@]}"; do
    [ -e "$stage/$a" ] || gh release delete-asset "$tag" "$a" --yes
done
gh release upload "$tag" --clobber "$stage"/*
echo "Publicado: $(ls "$stage"/*.pkg.tar.zst | wc -l) paquetes en la release $tag"
