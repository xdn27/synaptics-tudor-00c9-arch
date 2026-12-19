#!/bin/bash
# Build and install libfprint-synatlsmoc + patched fprintd, then restart fprintd.
set -euo pipefail
cd "$(dirname "$0")"

# sudo needs a terminal for the password; without one use pkexec (graphical prompt).
asroot() { if [[ -t 0 ]]; then sudo "$@"; else pkexec "$@"; fi; }

asroot pacman -S --needed --noconfirm --asdeps meson glib2-devel
(cd libfprint-synatlsmoc && makepkg -f --nocheck)
# Replaces libfprint-git (conflict) in the same transaction.
asroot pacman -U --noconfirm --ask 4 "$PWD"/libfprint-synatlsmoc/libfprint-synatlsmoc-*.pkg.tar.zst
(cd fprintd-synatlsmoc && makepkg -f --nocheck)
asroot pacman -U --noconfirm "$PWD"/fprintd-synatlsmoc/fprintd-1:*.pkg.tar.zst
asroot systemctl restart fprintd || true
echo "Done. Enroll with: fprintd-enroll -f right-index-finger"
