#!/bin/bash
# power-setup.sh - one-time system changes for heat and battery (MSI Crosshair 16, Intel + NVIDIA)
# Run with:  sudo bash ~/.config/system/power-setup.sh      then reboot.
# Undo:      sudo bash ~/.config/system/power-setup.sh undo then reboot.

set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "Run with: sudo bash $0"; exit 1; }

SLEEP_CONF=/etc/systemd/sleep.conf.d/10-deep.conf
NV_OPTS=/etc/modprobe.d/nvidia-power.conf
NV_UDEV=/etc/udev/rules.d/80-nvidia-pm.rules
GPU_NAMES=/etc/udev/rules.d/61-gpu-names.rules

if [ "${1:-}" = "undo" ]; then
  rm -fv "$SLEEP_CONF" "$NV_OPTS" "$NV_UDEV" "$GPU_NAMES"
  systemctl disable nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service || true
  mkinitcpio -P
  echo "Undone. power-profiles-daemon and nvidia-prime stay installed (remove with pacman -Rns if wanted). Reboot now."
  exit 0
fi

echo "== 1/6 power-profiles-daemon (power modes) and nvidia-prime (prime-run)"
pacman -S --needed power-profiles-daemon nvidia-prime
systemctl enable --now power-profiles-daemon.service

echo "== 2/6 deep sleep (suspend to RAM) instead of s2idle"
mkdir -p /etc/systemd/sleep.conf.d
cat >"$SLEEP_CONF" <<'EOF'
# Use real suspend-to-RAM; s2idle keeps the laptop half awake (warm in a bag)
[Sleep]
MemorySleepMode=deep
EOF

echo "== 3/6 NVIDIA suspend/resume services (save and restore GPU memory around sleep)"
systemctl enable nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service

echo "== 4/6 NVIDIA: power the GPU off when nothing uses it"
cat >"$NV_OPTS" <<'EOF'
# 0x02 = fine-grained runtime power management (GPU turns off when idle)
# PreserveVideoMemoryAllocations=1 is what the nvidia-suspend/resume services expect
options nvidia NVreg_DynamicPowerManagement=0x02 NVreg_PreserveVideoMemoryAllocations=1
EOF
cat >"$NV_UDEV" <<'EOF'
# Let the kernel power-manage the NVIDIA GPU (power/control=auto) while the driver is bound
ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", TEST=="power/control", ATTR{power/control}="auto"
ACTION=="bind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030200", TEST=="power/control", ATTR{power/control}="auto"
ACTION=="unbind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", TEST=="power/control", ATTR{power/control}="on"
ACTION=="unbind", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030200", TEST=="power/control", ATTR{power/control}="on"
EOF

echo "== 5/6 stable names for the two GPUs (card0/card1 can swap between boots)"
cat >"$GPU_NAMES" <<'EOF'
# Intel iGPU (00:02.0) and NVIDIA dGPU (01:00.0) -> /dev/dri/intel-igpu, /dev/dri/nvidia-dgpu
KERNEL=="card*", SUBSYSTEM=="drm", KERNELS=="0000:00:02.0", SYMLINK+="dri/intel-igpu"
KERNEL=="card*", SUBSYSTEM=="drm", KERNELS=="0000:01:00.0", SYMLINK+="dri/nvidia-dgpu"
EOF

echo "== 6/6 rebuild the initramfs (it carries the NVIDIA options at boot)"
mkinitcpio -P

echo
echo "Done. Reboot now. After the reboot, tell Claude so it can check everything"
echo "and then switch Hyprland to the Intel GPU first."
