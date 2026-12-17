#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing WPS Office English (en_US) patch..."

if command -v pacman >/dev/null 2>&1 && command -v makepkg >/dev/null 2>&1; then
    echo "==> Arch-based distro detected: building and installing pacman package (with auto-patch hook)..."
    cd "$SCRIPT_DIR"
    makepkg -si --noconfirm
else
    echo "==> Non-Arch Linux detected: installing overlay directly..."
    sudo mkdir -p /usr/share/wps-office-en-patch
    sudo cp -a "${SCRIPT_DIR}/overlay" "${SCRIPT_DIR}/Office.conf" /usr/share/wps-office-en-patch/
    sudo install -Dm644 "${SCRIPT_DIR}/Office.conf" /etc/xdg/Kingsoft/Office.conf
    sudo install -Dm755 "${SCRIPT_DIR}/wps-office-en-patch.sh" /usr/local/bin/wps-office-en-patch

    if [[ -d /etc/apt/apt.conf.d ]]; then
        echo "==> APT detected: installing auto-patch hook (/etc/apt/apt.conf.d/99-wps-office-en-patch)..."
        printf 'DPkg::Post-Invoke { "if [ -x /usr/local/bin/wps-office-en-patch ]; then /usr/local/bin/wps-office-en-patch; fi"; };\n' \
            | sudo tee /etc/apt/apt.conf.d/99-wps-office-en-patch >/dev/null
    fi

    sudo /usr/local/bin/wps-office-en-patch
fi

# Configure user Office.conf (back up existing config if present)
USER_CONF="${HOME}/.config/Kingsoft/Office.conf"
mkdir -p "${HOME}/.config/Kingsoft"
if [[ -f "$USER_CONF" ]]; then
    cp "$USER_CONF" "${USER_CONF}.bak.$(date +%Y%m%d%H%M%S)"
fi
cp "${SCRIPT_DIR}/Office.conf" "$USER_CONF"

echo "==> Done! Launch WPS Office with: wps, et, wpp, or wpspdf"
