#!/usr/bin/env bash
#
# Apply niri-specific modifications for Bazzite.
#
# Configure the niri compositor with the Dux shell on Universal Blue's
# base image: enables the COPRs, installs the session, greeter and
# supporting packages, wires the shell into niri's session and enables
# greetd.
#
set -xeuo pipefail

echo "::group::Configure niri desktop environment"
trap 'echo "::endgroup::"' EXIT

declare -a NIRI_COPRS=(
    yalter/niri
    duxlabs/dms
    duxlabs/dux-repo
)

# -- Enable Copr repositories --
echo "==> Enabling niri Copr repositories..."
for copr in "${NIRI_COPRS[@]}"; do
    dnf5 -y copr enable "${copr}"
done

# -- Install niri packages --
# ghostty comes from Terra, which 04-initialize.sh already enables.
echo "==> Installing niri packages..."
dnf5 -y install \
    niri \
    xwayland-satellite \
    dms \
    dms-cli \
    quickshell \
    dux-greeter \
    dux-gop \
    dux-search \
    greetd \
    greetd-selinux \
    xdg-desktop-portal-gnome \
    gnome-keyring \
    gnome-keyring-pam \
    default-fonts \
    nautilus \
    brightnessctl \
    playerctl \
    wl-clipboard \
    ghostty \
    tuned \
    tuned-ppd

# -- Start the Dux shell with niri for all users --
# System-wide equivalent of `systemctl --user add-wants niri.service dms.service`.
echo "==> Wiring dms.service into niri.service..."
for unit in dms.service niri.service; do
    if [[ ! -f "/usr/lib/systemd/user/${unit}" ]]; then
        echo "Expected user unit /usr/lib/systemd/user/${unit} is missing" >&2
        exit 1
    fi
done
systemctl --global add-wants niri.service dms.service

# -- Enable the greeter and the graphical target --
echo "==> Enabling greetd..."
systemctl enable greetd.service
systemctl set-default graphical.target

# -- Disable Copr repositories --
echo "==> Disabling niri Copr repositories..."
for copr in "${NIRI_COPRS[@]}"; do
    dnf5 -y copr disable "${copr}"
done
