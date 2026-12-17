#!/usr/bin/env bash
# Compila todos los paquetes de esta carpeta y los deja en ./repo como repositorio de pacman.
#
#   ./build-all.sh              compila todo lo que haya cambiado
#   ./build-all.sh forja        solo ese (o varios)
#
# Después, para instalar con pacman, añade una vez a /etc/pacman.conf (al final):
#
#   [zebus3d]
#   SigLevel = Optional TrustAll
#   Server = file:///home/zebus3d/github/pkgbuilds/repo
#
# y ya puedes hacer:  sudo pacman -Sy forja butaca …   (y se actualizan con -Syu)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$here/repo"
mkdir -p "$repo"

# Orden: lo que otros necesitan para instalarse va primero.
all=(python-claude-agent-sdk forja butaca atalaya myprinter wpsradar dolphin-video-tools
     flextile mmd-viewer)
pkgs=("${@:-${all[@]}}")

# Para compilar solo hace falta esto; lo que cada programa necesita para funcionar lo instala
# pacman al instalarlo (por eso makepkg va con --nodeps).
for tool in git makepkg repo-add cargo pkg-config; do
    command -v "$tool" >/dev/null || { echo "Falta «$tool»: sudo pacman -S --needed base-devel git rust" >&2; exit 1; }
done

for p in "${pkgs[@]}"; do
    [ -f "$here/$p/PKGBUILD" ] || { echo "No existe el paquete «$p»." >&2; exit 1; }
    echo "==> $p"
    rm -f "$repo/$p"-r[0-9]*.pkg.tar.zst "$repo/$p"-[0-9]*.pkg.tar.zst   # la versión vieja
    # Las fuentes y la compilación van fuera de esta carpeta, para no ensuciar el repo.
    (cd "$here/$p" && PKGDEST="$repo" BUILDDIR="${TMPDIR:-/tmp}/pkgbuilds-build" \
        SRCDEST="${TMPDIR:-/tmp}/pkgbuilds-src" makepkg -f --cleanbuild --noconfirm --nodeps)
done

# Rehace la base de datos del repo con lo que hay.
cd "$repo"
rm -f zebus3d.db* zebus3d.files*
repo-add -q zebus3d.db.tar.zst ./*.pkg.tar.zst
echo "Listo: $(ls ./*.pkg.tar.zst | wc -l) paquetes en $repo"
