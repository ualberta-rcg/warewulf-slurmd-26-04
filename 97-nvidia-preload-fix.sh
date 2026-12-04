#!/usr/bin/env bash
# /etc/enroot/hooks.d/97-nvidia-preload-fix.sh
#
# Mask host /etc/ld.so.preload (e.g. libsoftmig.so) strictly inside the
# container's private mount namespace before 98-nvidia.sh invokes
# nvidia-container-cli (whose dlmopen RPC worker crashes if a host preload
# library calls dlsym(RTLD_NEXT, ...)). Host /etc/ld.so.preload is untouched.
set -eu

if [ "${NVIDIA_VISIBLE_DEVICES:-void}" != "void" ] && [ "${NVIDIA_VISIBLE_DEVICES:-}" != "none" ] && [ -s /etc/ld.so.preload ]; then
    enroot-mount - <<< "/dev/null /etc/ld.so.preload none bind,ro,nosuid,nodev,noexec,private"
fi
