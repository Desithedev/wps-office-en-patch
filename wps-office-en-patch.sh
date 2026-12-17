#!/bin/bash
set -euo pipefail

OVERLAY_ROOT="/usr/share/wps-office-en-patch/overlay/office6"
DEFAULT_CONF="/usr/share/wps-office-en-patch/Office.conf"

# Locate WPS office6 directory (/usr/lib/office6 for AUR wps-office-cn, fallback /opt)
OFFICE_DIR=""
for cand in "/usr/lib/office6" "/opt/kingsoft/wps-office/office6"; do
    if [[ -d "$cand" ]]; then
        OFFICE_DIR="$cand"
        break
    fi
done

if [[ -z "$OFFICE_DIR" ]]; then
    echo "[wps-office-en-patch] WPS Office not installed yet; skipping."
    exit 0
fi

# 1. Remove bundled zh_CN mui on /opt installs (deb/rpm) so WPS never falls back to Chinese
if [[ "$OFFICE_DIR" == "/opt/kingsoft/wps-office/office6" && -d "${OFFICE_DIR}/mui/zh_CN" ]]; then
    rm -rf "${OFFICE_DIR}/mui/zh_CN"
fi

# 2. Copy core mui/en_US missing files (no-clobber: keeps newer upstream en_US files)
if [[ -d "${OVERLAY_ROOT}/mui/en_US" ]]; then
    mkdir -p "${OFFICE_DIR}/mui/en_US"
    cp -rn "${OVERLAY_ROOT}/mui/en_US/." "${OFFICE_DIR}/mui/en_US/"
fi

# 2. Copy missing addon en_US packs (only for addons present in installed WPS)
if [[ -d "${OVERLAY_ROOT}/addons" ]]; then
    for addon_path in "${OVERLAY_ROOT}/addons"/*; do
        [[ -d "$addon_path" ]] || continue
        addon="$(basename "$addon_path")"
        if [[ -d "${OFFICE_DIR}/addons/${addon}" ]]; then
            cp -rn "${addon_path}/." "${OFFICE_DIR}/addons/${addon}/"
        fi
    done
fi

# 3. Copy missing skin en_US packs (only for skins present in installed WPS)
if [[ -d "${OVERLAY_ROOT}/skins" ]]; then
    for skin_path in "${OVERLAY_ROOT}/skins"/*; do
        [[ -d "$skin_path" ]] || continue
        skin="$(basename "$skin_path")"
        if [[ -d "${OFFICE_DIR}/skins/${skin}" ]]; then
            cp -rn "${skin_path}/." "${OFFICE_DIR}/skins/${skin}/"
        fi
    done
fi

# 4. Patch setup.cfg to English (1033 = en_US)
if [[ -f "${OFFICE_DIR}/cfgs/setup.cfg" ]]; then
    if grep -q '^UILanguage=' "${OFFICE_DIR}/cfgs/setup.cfg"; then
        sed -i 's/^UILanguage=.*/UILanguage=1033/' "${OFFICE_DIR}/cfgs/setup.cfg"
    else
        echo "UILanguage=1033" >> "${OFFICE_DIR}/cfgs/setup.cfg"
    fi
fi

# 5. Install default Office.conf (English + no-force-login)
if [[ -f "$DEFAULT_CONF" ]]; then
    install -Dm644 "$DEFAULT_CONF" "${OFFICE_DIR}/cfgs/default/Office.conf"
fi

# 6. Patch launchers for Wayland/Hyprland (XCB + unset qt6ct clash)
for bin in /usr/bin/wps /usr/bin/et /usr/bin/wpp /usr/bin/wpspdf /usr/bin/misc; do
    if [[ -f "$bin" ]] && head -n 1 "$bin" | grep -q '^#!/bin/bash'; then
        if ! grep -q 'QT_QPA_PLATFORM=xcb' "$bin"; then
            sed -i '1a export QT_QPA_PLATFORM=xcb\nunset QT_QPA_PLATFORMTHEME' "$bin"
        fi
    fi
done

# 7. Fix diagnostictool desktop Exec path if pointing to /opt
DIAG_DESKTOP="/usr/share/applications/wps-office-diagnostictool.desktop"
if [[ -f "$DIAG_DESKTOP" && "$OFFICE_DIR" == "/usr/lib/office6" ]]; then
    sed -i 's|/opt/kingsoft/wps-office|/usr/lib|g' "$DIAG_DESKTOP"
fi

echo "[wps-office-en-patch] Applied en_US overlay, setup.cfg (1033), and Wayland/Hyprland launcher fixes to ${OFFICE_DIR}."
