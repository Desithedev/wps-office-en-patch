pkgname=wps-office-en-patch
pkgver=1.0.0
pkgrel=1
pkgdesc="Persistent English (en_US) language pack overlay, login-wall bypass, and Wayland/Hyprland pacman hook for wps-office-cn"
arch=('any')
url="https://github.com/Desithedev/wps-office-en-patch"
license=('LicenseRef-WPS-EULA')
depends=('bash')
optdepends=('wps-office-cn: WPS Office CN package from AUR')
options=('!strip' '!debug')

package() {
    install -d "${pkgdir}/usr/share/wps-office-en-patch/overlay"
    cp -a "${startdir}/overlay/office6" "${pkgdir}/usr/share/wps-office-en-patch/overlay/"

    install -Dm644 "${startdir}/Office.conf" "${pkgdir}/usr/share/wps-office-en-patch/Office.conf"
    install -Dm644 "${startdir}/Office.conf" "${pkgdir}/etc/xdg/Kingsoft/Office.conf"
    install -Dm755 "${startdir}/wps-office-en-patch.sh" "${pkgdir}/usr/bin/wps-office-en-patch"
    install -Dm644 "${startdir}/99-wps-office-en-patch.hook" "${pkgdir}/usr/share/libalpm/hooks/99-wps-office-en-patch.hook"
}
