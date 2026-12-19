# Synaptics Tudor `06cb:00c9` fingerprint on Arch Linux

Fingerprint login and `sudo` on Arch Linux (tested on Omarchy) for the
Synaptics Tudor match-on-chip sensor **`06cb:00c9`** (HP ENVY x360 13-ar0xxx
and others). Upstream libfprint lists this sensor as unsupported, so stock
`libfprint` / `libfprint-git` gives `NoSuchDevice: No devices available`.

This is the Arch port of
[xdn27/synaptics-tudor-00c9-fedora](https://github.com/xdn27/synaptics-tudor-00c9-fedora).
It holds **no driver code of its own**, only two PKGBUILDs:

| Package | Source | What it does |
|---|---|---|
| `libfprint-synatlsmoc` | [vojtapl/libfprint](https://github.com/vojtapl/libfprint), pinned to `6e8724c` | `synatlsmoc` driver: talks to the sensor over TLS, enrolls and matches on the chip. Provides `libfprint`, conflicts with `libfprint` and `libfprint-git` |
| `fprintd` (epoch 1) | fprintd 1.94.5 + [`fprintd-persistent-data.patch`](fprintd-synatlsmoc/fprintd-persistent-data.patch) | Keeps the TLS pairing key across restarts in `/var/lib/fprint/0-persistent/` |

The patch is the fixed one from the Fedora repo (see its README for what was
fixed relative to the original).

## Install

```
git clone https://github.com/xdn27/synaptics-tudor-00c9-arch
cd synaptics-tudor-00c9-arch
./install.sh
```

`install.sh` installs the build dependencies (`meson`, `glib2-devel`), builds
both packages with `makepkg`, installs them and restarts fprintd. It uses
`sudo` in a terminal and `pkexec` (graphical prompt) without one.

Check that the sensor is found:

```
fprintd-list "$USER"     # should name "Synaptics Tudor Match-In-Sensor"
```

Then enroll:

- **Omarchy:** run `omarchy-setup-security-fingerprint` (or the menu entry).
  It keeps a libfprint it doesn't own, enrolls, verifies and sets up PAM for
  sudo, polkit and the lock screen.
- **Other Arch:** `fprintd-enroll -f right-index-finger`, `fprintd-verify`,
  then add `pam_fprintd.so` to the PAM stacks you want.

## Things to know

- **Updates.** `fprintd` carries `epoch=1`, so `pacman -Syu` does not replace
  it with `extra/fprintd`; pacman will only say the local one is newer. Both
  packages then get updates only from here. To move the driver forward,
  bump `_commit`, `pkgver` and `b2sums` in `libfprint-synatlsmoc/PKGBUILD`
  and run `install.sh` again.
- **Undo.** `sudo pacman -S libfprint-git fprintd` (or `libfprint`) puts the
  stock packages back.
- **Windows prints.** The first open pairs the sensor with Linux, so prints
  enrolled under Windows stop working.
- **Provisioning.** The sensor must have been provisioned at the factory or by
  the Windows driver; the driver cannot provision a blank sensor.
- **Enrollment timeout.** With no touch for 60 seconds enrollment stops with
  "transfer timed out". Run it again and keep tapping.
- **Driver quality.** `synatlsmoc` is a community reverse-engineered driver,
  not upstream libfprint.

## Tested

| Laptop | Sensor | Distro | Result |
|---|---|---|---|
| HP ENVY x360 13-ar0xxx | `06cb:00c9` | Omarchy (Arch), kernel 7.3 | enroll ✔, verify ✔, sudo/polkit/lock via Omarchy setup ✔ |

## Credits

- [vojtapl/libfprint](https://github.com/vojtapl/libfprint): the `synatlsmoc` driver.
- [Dorten8/hp-envy-x360-13-ar0xxx-linux](https://github.com/Dorten8/hp-envy-x360-13-ar0xxx-linux):
  the original fprintd persistent-data patch.
- [libfprint](https://gitlab.freedesktop.org/libfprint/libfprint) and
  [fprintd](https://gitlab.freedesktop.org/libfprint/fprintd).

## License

The PKGBUILDs, script and patch here are GPL-2.0-or-later (see `LICENSE`).
libfprint is LGPL-2.1-or-later, fprintd is GPL-2.0-or-later.

---

### Ringkasan (Bahasa Indonesia)

Repo ini membuat sensor sidik jari Synaptics Tudor `06cb:00c9` (mis. HP ENVY
x360 13-ar) berfungsi di Arch Linux / Omarchy. Isinya PKGBUILD untuk driver
komunitas `synatlsmoc` (vojtapl/libfprint) dan `fprintd` yang menyimpan kunci
pairing sensor. Pasang dengan `./install.sh`, lalu daftarkan jari lewat
`omarchy-setup-security-fingerprint` (Omarchy) atau `fprintd-enroll`.
