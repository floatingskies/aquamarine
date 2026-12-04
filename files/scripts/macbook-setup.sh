#!/usr/bin/bash
set -euo pipefail

# MacBook Air (2012-2017) support on top of the regular Seashell image.
#
# Already in the kernel and working out of the box: applesmc (fans, keyboard
# backlight, sensors), bcm5974 (trackpad) and snd_hda_intel (speakers and the
# headphone jack). What is missing is the Broadcom BCM4322/BCM4360 Wi-Fi card
# and the FaceTime HD camera, which only live in RPM Fusion.
#
# The approach is Floatblue's macbook-setup.sh: build the akmod for the kernel
# the image boots with, and make the modules load at boot.

FEDORA_VERSION="$(rpm -E %fedora)"

shopt -s nullglob
kernels=(/usr/lib/modules/*)
shopt -u nullglob
if (( ${#kernels[@]} == 0 )); then
    echo "error: no kernel found under /usr/lib/modules" >&2
    exit 1
fi

# Build for the newest kernel only: that is the one bootc boots, and RPM
# Fusion's akmod targets it, while the kernel the base image ships one release
# behind is no longer supported by the current driver source.
kernel_version="$(printf '%s\n' "${kernels[@]##*/}" | sort -V | tail -1)"

# The modules are compiled against the headers of the kernel that ships in the
# image, so the tooling has to be there before the akmods arrive. The versioned
# kernel-devel keeps the headers of that kernel: the plain kernel-devel and
# kernel-devel-matched follow the newest kernel in the repositories, which is not
# the one the image boots. dracut runs the zstd CLI, and the CLI refuses to run
# when it and libzstd are different versions, so line the library up with the
# CLI before anything builds an initramfs.
zstd_version="$(rpm -q --qf '%{VERSION}-%{RELEASE}\n' zstd | tail -1)"
dnf install -y --allow-downgrade "libzstd-${zstd_version}" "libzstd-devel-${zstd_version}"
dnf install -y akmods kmodtool
for kernel in "${kernels[@]}"; do
    dnf install -y "kernel-devel-${kernel##*/}"
done

# bootc images carry OSTREE_VERSION in /etc/os-release, which makes the akmod
# %post build the module through akmodsbuild as root. akmodsbuild refuses to run
# as root and dnf5 treats the failed scriptlet as a failed transaction
# (RHBZ#2459819), so hide it for the install and put it back afterwards. On
# rpm-ostree based images the line is not there and this is a no-op.
OSTREE_VERSION_LINE="$(grep -m1 '^OSTREE_VERSION=' /etc/os-release || true)"
if [[ -n "${OSTREE_VERSION_LINE}" ]]; then
    sed -i '/^OSTREE_VERSION=/d' /etc/os-release
fi

# Seashell enables the full RPM Fusion set itself, so akmod-wl resolves; the
# release packages are only a fallback for a base that has Fusion disabled.
if ! dnf install -y akmod-wl; then
    dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
    dnf install -y akmod-wl
fi

# RPM Fusion does not ship the camera akmod for every release, and its firmware
# cannot be shipped either way, so a missing akmod must not fail the image.
dnf install -y akmod-facetimehd ||
    echo "warning: akmod-facetimehd is not available for Fedora ${FEDORA_VERSION}; the camera driver is skipped"

if [[ -n "${OSTREE_VERSION_LINE}" ]]; then
    printf '%s\n' "${OSTREE_VERSION_LINE}" >>/etc/os-release
fi

# akmods cannot build at boot in an immutable image, so compile the modules for
# the shipped kernel now. akmods (unlike the %post scriptlet) drops to the
# akmods user for the compile and installs the resulting kmod rpm.
mkdir -p /run/akmods /var/log/akmods

# A failed akmod build only says "see ...failed.log" and exits, which hides the
# compiler error in CI. Print the log before giving up so the error is in the
# build output.
show_akmod_failure() {
    local kmod=$1
    local log
    shopt -s nullglob
    for log in /var/cache/akmods/"${kmod}"/*.failed.log; do
        echo "----- ${log} -----"
        cat "${log}"
        echo "----- end of ${log} -----"
    done
    shopt -u nullglob
}

if ! akmods --force --kernels "${kernel_version}" --kmod wl; then
    show_akmod_failure wl
    echo "error: could not build the Broadcom Wi-Fi driver for ${kernel_version}" >&2
    exit 1
fi

if ! akmods --force --kernels "${kernel_version}" --kmod facetimehd; then
    show_akmod_failure facetimehd
    echo "warning: could not build the FaceTime HD camera driver for ${kernel_version}"
fi
rm -rf /run/akmods

# applesmc and bcm5974 drive the fans, the backlight and the trackpad; loading
# them explicitly keeps the machine quiet and usable even when udev misses them.
cat >/etc/modules-load.d/seashell-macbook.conf <<'EOF'
applesmc
bcm5974
EOF

# The codec clicks and pops on these machines when it is power saved.
cat >/etc/modprobe.d/seashell-macbook.conf <<'EOF'
options snd_hda_intel power_save=0
EOF

# Panel self refresh flickers on the Haswell and Broadwell panels, and suspend
# only works reliably in the deep sleep state. kargs.d is read by bootc images;
# on rpm-ostree based images the same arguments have to be added once with
# `rpm-ostree kargs --append=i915.enable_psr=0 --append=mem_sleep_default=deep`.
mkdir -p /usr/lib/bootc/kargs.d
cat >/usr/lib/bootc/kargs.d/70-seashell-macbook.toml <<'EOF'
kargs = ["i915.enable_psr=0", "mem_sleep_default=deep"]
EOF

echo "macbook: Broadcom Wi-Fi and FaceTime HD drivers built for ${kernel_version}"
