#!/usr/bin/env bash
# Prépare les fichiers de la release GitHub à partir de out/*.iso :
#   - somme SHA-256 de l'ISO complète ;
#   - si l'ISO dépasse la limite GitHub (2 Gio par fichier), découpage en morceaux de 1,9 Gio.
# Résultat dans release/.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/out"
REL="$ROOT/release"
LIMIT=$((2 * 1024 * 1024 * 1024 - 1))   # 2 Gio
PART=1900M

iso="$(find "$OUT" -maxdepth 1 -name '*.iso' -print -quit)"
[[ -n "$iso" ]] || { echo "Aucune ISO dans $OUT" >&2; exit 1; }
name="$(basename "$iso")"
size="$(stat -c %s "$iso")"

rm -rf "$REL" && mkdir -p "$REL"
(cd "$OUT" && sha256sum "$name") > "$REL/$name.sha256"

if (( size > LIMIT )); then
    echo "ISO de $((size / 1024 / 1024)) Mio : découpage en morceaux de $PART (limite GitHub 2 Gio)."
    split -b "$PART" -d -a 2 "$iso" "$REL/$name.part"
    parts=("$REL/$name".part*)
    list=""
    for p in "${parts[@]}"; do list+="${list:+ + }$(basename "$p")"; done
    cat > "$REL/RECOLLER-ISO.txt" <<EOF
L'ISO ($name) dépasse 2 Gio : elle est publiée en ${#parts[@]} morceaux.
Téléchargez tous les fichiers .part dans le même dossier, puis recollez-les.

Windows (PowerShell, dans le dossier des téléchargements) :
    cmd /c copy /b $list $name
    Get-FileHash $name -Algorithm SHA256

Linux / macOS :
    cat $name.part* > $name
    sha256sum -c $name.sha256

La somme SHA-256 doit être identique à celle de $name.sha256.
EOF
else
    cp "$iso" "$REL/"
fi
ls -lh "$REL"
