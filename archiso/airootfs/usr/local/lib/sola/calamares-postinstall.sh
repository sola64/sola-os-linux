#!/usr/bin/env bash
# Exécuté par Calamares DANS le système installé (chroot), juste après la copie.
# Transforme la copie de la clé USB en système normal :
#   - restaure le noyau (archiso vide /boot dans l'image) ;
#   - remet la configuration mkinitcpio standard ;
#   - retire tout ce qui ne sert qu'à la session d'essai et à l'installateur.
set -uo pipefail
log() { echo "[sola-postinstall] $*"; }

# 1. Noyau : le paquet linux le garde aussi dans /usr/lib/modules/<version>/vmlinuz.
kver=""
for dir in /usr/lib/modules/*/; do
    [[ -f "${dir}vmlinuz" && -f "${dir}pkgbase" ]] && kver="$(basename "$dir")"
done
if [[ -n "$kver" ]]; then
    install -Dm644 "/usr/lib/modules/$kver/vmlinuz" /boot/vmlinuz-linux
    log "noyau $kver copié dans /boot"
else
    log "ERREUR : noyau introuvable dans /usr/lib/modules" >&2
    exit 1
fi

# 2. mkinitcpio : préréglage standard d'Arch (celui de la clé pointe vers archiso).
rm -f /etc/mkinitcpio.conf.d/archiso.conf
cat > /etc/mkinitcpio.d/linux.preset <<'PRESET'
# mkinitcpio preset file for the 'linux' package

#ALL_config="/etc/mkinitcpio.conf"
ALL_kver="/boot/vmlinuz-linux"

PRESETS=('default' 'fallback')

#default_config="/etc/mkinitcpio.conf"
default_image="/boot/initramfs-linux.img"
#default_uki="/efi/EFI/Linux/arch-linux.efi"
#default_options="--splash /usr/share/systemd/bootctl/splash-arch.bmp"

#fallback_config="/etc/mkinitcpio.conf"
fallback_image="/boot/initramfs-linux-fallback.img"
#fallback_uki="/efi/EFI/Linux/arch-linux-fallback.efi"
fallback_options="-S autodetect"
PRESET

# 3. Fichiers propres à la session d'essai.
rm -f \
    /etc/systemd/system/multi-user.target.wants/pacman-init.service \
    /etc/systemd/system/multi-user.target.wants/sola-live-setup.service \
    /etc/systemd/system/pacman-init.service \
    /etc/systemd/system/sola-live-setup.service \
    /etc/systemd/system/etc-pacman.d-gnupg.mount \
    /etc/systemd/system-generators/systemd-gpt-auto-generator \
    /etc/systemd/journald.conf.d/volatile-storage.conf \
    /etc/systemd/logind.conf.d/do-not-suspend.conf \
    /etc/sddm.conf.d/20-sola-live.conf \
    /etc/sudoers.d/10-sola-live \
    /usr/local/bin/sola-live-setup \
    /usr/local/bin/sola-installer \
    /usr/share/applications/sola-install.desktop

# 4. Trousseau de clés pacman (sur la clé il vivait en mémoire).
pacman-key --init && pacman-key --populate archlinux || log "attention : trousseau pacman à initialiser plus tard"

# 5. L'installateur n'a plus rien à faire sur le système installé.
pacman -Rns --noconfirm calamares 2>/dev/null || pacman -Rdd --noconfirm calamares 2>/dev/null || true
pacman -Rdd --noconfirm mkinitcpio-archiso 2>/dev/null || true
rm -rf /etc/calamares /usr/share/calamares

# 6. Ce script ne sert qu'une fois.
rm -f /usr/local/lib/sola/calamares-postinstall.sh
log "terminé"
exit 0
