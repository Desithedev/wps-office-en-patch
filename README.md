# wps-office-en-patch

Persistent English (`en_US`) language pack overlay, login-wall bypass, and Wayland/Hyprland fixes for **WPS Office 12 CN (`12.1.2+`)** on Linux — with an Arch Linux `pacman` PostTransaction hook so you can freely upgrade `wps-office-cn` via `yay` / `paru` without losing English UI or hitting file conflicts.

## What this patch does

- **Completes the missing `en_US` translations (211 files)** stripped from WPS Office 12 CN:
  - Core modules: `pdf.qm`, `pdftips.qm`, `kdoccenter.qm`, `ufdannotation.qm`, `ufdcontentedit.qm`, `ufdpageedit.qm`, `ufdsecurity.qm`, `wpsdiagnostictool.qm` + English templates & watermark resources.
  - **43 addons** missing `en_US` (`kstartpage`, `kcreatefilepanel`, `kusercenter`, `kskincenter`, `kpdf2wordv3`, `officespace`, `pdfbatchcompression`, `pdfpageoperator`, `kcloudfiledialog`, `khelp`, `docpermission`, etc.).
  - Dark skin `en_US` resources (`2018white_dark`, `2019dark`).
- **Zero file conflicts on upgrades**: Overlay files live in `/usr/share/wps-office-en-patch/overlay/` and are copied with `cp -rn` (no-clobber) by the `pacman` hook — newer upstream `en_US` files are always preserved.
- **Forces English (`en_US` / `1033`)** in `cfgs/setup.cfg` and `Office.conf`.
- **Disables Chinese force-login wall** (`enableForceLogin=false`, `forbidEditInForceLogin=false`) so offline editing works without signing in.
- **Wayland / Hyprland launcher fix**: Injects `export QT_QPA_PLATFORM=xcb` and `unset QT_QPA_PLATFORMTHEME` into `/usr/bin/{wps,et,wpp,wpspdf,misc}` to avoid Qt5/Wayland & `qt6ct` startup issues.

---

## Quick Install

### Arch Linux (CachyOS, EndeavourOS, Manjaro...)

#### Option A — Direct install from GitHub Release (fastest)

```bash
yay -S wps-office-cn
sudo pacman -U https://github.com/Desithedev/wps-office-en-patch/releases/download/v1.0.0/wps-office-en-patch-1.0.0-1-any.pkg.tar.zst
mkdir -p ~/.config/Kingsoft && cp /usr/share/wps-office-en-patch/Office.conf ~/.config/Kingsoft/Office.conf
```

#### Option B — Clone and build locally

```bash
yay -S wps-office-cn
git clone https://github.com/Desithedev/wps-office-en-patch.git
cd wps-office-en-patch
./install.sh
```

> **Note:** Do **not** install `wps-office-mui-zh-cn`. Optional Windows symbol fonts: `yay -S ttf-wps-fonts`.
> After installation, update WPS anytime with `yay -Syu` — the pacman hook `/usr/share/libalpm/hooks/99-wps-office-en-patch.hook` automatically re-applies all patches after every `wps-office-cn` update.

---

### Ubuntu / Debian / Linux Mint / Fedora

1. Install the official WPS Office 12 CN `.deb` or `.rpm` from [linux.wps.cn](https://linux.wps.cn).
2. Run:

```bash
git clone https://github.com/Desithedev/wps-office-en-patch.git
cd wps-office-en-patch
./install.sh
```

#### Updating WPS Office later & re-applying English

- **Ubuntu / Debian / Linux Mint (APT):** `./install.sh` automatically registers an APT hook (`/etc/apt/apt.conf.d/99-wps-office-en-patch`). Whenever you upgrade with `sudo apt install ./wps-office_*.deb`, English is re-applied automatically.
- **Fedora (`dnf`) / `dpkg -i` / other distros:** After installing a newer `.rpm` or `.deb`, re-apply English with one command (no need to re-clone):

```bash
sudo wps-office-en-patch
```

- **If your user interface ever resets back to Chinese:** Restore the English user config with:

```bash
mkdir -p ~/.config/Kingsoft && cp /usr/share/wps-office-en-patch/Office.conf ~/.config/Kingsoft/Office.conf
```

---

## Re-apply manually (any distro)

```bash
sudo wps-office-en-patch
```
