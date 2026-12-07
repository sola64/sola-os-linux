#!/usr/bin/env bash
# shellcheck disable=SC2034
# Profil archiso de Sola OS, dérivé de « releng » (archiso v92).

iso_name="sola-os"
iso_label="SOLA_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Sola OS <https://github.com/sola64/sola-os-linux>"
iso_application="Sola OS — session d'essai et installation"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="sola"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/usr/local/bin/sola-live-setup"]="0:0:755"
  ["/usr/local/bin/sola-installer"]="0:0:755"
  ["/usr/local/lib/sola/apply-os-release.sh"]="0:0:755"
  ["/usr/local/lib/sola/calamares-postinstall.sh"]="0:0:755"
)
