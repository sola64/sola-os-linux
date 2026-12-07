#!/bin/sh
# Remplace l'identité Arch Linux par celle de Sola OS (lancé par un hook pacman).
cat > /usr/lib/os-release <<'OSR'
NAME="Sola OS"
PRETTY_NAME="Sola OS"
ID=solaos
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;255;159;67"
HOME_URL="https://github.com/sola64/sola-os-linux"
DOCUMENTATION_URL="https://github.com/sola64/sola-os-linux#readme"
SUPPORT_URL="https://github.com/sola64/sola-os-linux/issues"
BUG_REPORT_URL="https://github.com/sola64/sola-os-linux/issues"
LOGO=sola-logo
OSR

# /etc/lsb-release (installé avec open-vm-tools) : même identité.
if [ -e /etc/lsb-release ]; then
    cat > /etc/lsb-release <<'LSB'
DISTRIB_ID="SolaOS"
DISTRIB_RELEASE="rolling"
DISTRIB_DESCRIPTION="Sola OS"
LSB
fi
