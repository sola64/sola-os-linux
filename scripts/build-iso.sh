#!/usr/bin/env bash
# Construit l'ISO de Sola OS.
# À lancer en root dans un conteneur Arch Linux privilégié (c'est ce que fait la CI) :
#
#   docker run --rm --privileged -v "$PWD:/src" -w /src archlinux:latest bash scripts/build-iso.sh
#
# Résultat : out/sola-os-AAAA.MM.JJ-x86_64.iso
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/out}"
WORK="${WORK:-/tmp/sola-work}"
PKGCACHE="${PKGCACHE:-$ROOT/.cache/pkgs}"
LOCALREPO=/tmp/sola-repo
PROFILE=/tmp/sola-profile

log() { printf '\n\033[1;38;2;255;159;67m==> %s\033[0m\n' "$*"; }

if [[ $EUID -ne 0 ]]; then
    echo "Ce script doit tourner en root (dans un conteneur Arch Linux)." >&2
    exit 1
fi
if [[ ! -f /etc/arch-release ]]; then
    echo "Ce script doit tourner sous Arch Linux (conteneur archlinux:latest)." >&2
    exit 1
fi

log "Outils de construction"
# L'image Docker exclut les pages de manuel etc. : sans effet sur l'ISO (pacman.conf du profil).
pacman-key --init >/dev/null 2>&1 || true
pacman-key --populate archlinux >/dev/null 2>&1 || true
pacman -Syu --noconfirm --needed archiso base-devel git sudo

log "Paquets maison (pkgbuilds/)"
id builder &>/dev/null || useradd -m builder
mkdir -p "$PKGCACHE" "$LOCALREPO"
for pkgdir in "$ROOT"/pkgbuilds/*/; do
    name="$(basename "$pkgdir")"
    # Version attendue, lue dans le PKGBUILD.
    read -r pkgver pkgrel < <(bash -c 'source "$1/PKGBUILD"; echo "$pkgver $pkgrel"' _ "$pkgdir")
    if compgen -G "$PKGCACHE/$name-$pkgver-$pkgrel-*.pkg.tar.zst" >/dev/null; then
        echo "$name $pkgver-$pkgrel : déjà construit (cache)."
    else
        echo "$name $pkgver-$pkgrel : construction..."
        mapfile -t deps < <(bash -c 'source "$1/PKGBUILD"; printf "%s\n" "${depends[@]}" "${makedepends[@]}"' _ "$pkgdir")
        pacman -S --noconfirm --needed "${deps[@]}"
        build="/tmp/build-$name"
        rm -rf "$build" && cp -r "$pkgdir" "$build" && chown -R builder: "$build"
        (cd "$build" && sudo -u builder env PKGDEST="$build/out" makepkg --noconfirm --cleanbuild)
        rm -f "$PKGCACHE/$name"-*.pkg.tar.zst
        cp "$build"/out/*.pkg.tar.zst "$PKGCACHE/"
    fi
done
cp "$PKGCACHE"/*.pkg.tar.zst "$LOCALREPO/"
repo-add -q "$LOCALREPO/sola-local.db.tar.gz" "$LOCALREPO"/*.pkg.tar.zst

log "Profil archiso"
rm -rf "$PROFILE"
cp -a "$ROOT/archiso" "$PROFILE"
cat >> "$PROFILE/pacman.conf" <<EOF

# Ajouté par scripts/build-iso.sh : paquets construits depuis pkgbuilds/.
[sola-local]
SigLevel = Optional TrustAll
Server = file://$LOCALREPO
EOF

log "Construction de l'ISO (20 à 40 minutes)"
rm -rf "$WORK"
mkdir -p "$OUT"
mkarchiso -v -r -w "$WORK" -o "$OUT" "$PROFILE"

if [[ -n "${HOST_UID:-}" ]]; then
    chown -R "$HOST_UID:${HOST_GID:-$HOST_UID}" "$OUT" "$PKGCACHE"
fi
log "Terminé :"
ls -lh "$OUT"
