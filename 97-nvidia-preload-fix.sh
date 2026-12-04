#!/usr/bin/env bash
# /etc/enroot/hooks.d/97-nvidia-preload-fix.sh
#
# 1. If Slurm allocated GPUs (CUDA_VISIBLE_DEVICES / SLURM_JOB_GPUS set) and the
#    container image lacks ENV NVIDIA_VISIBLE_DEVICES, default
#    NVIDIA_VISIBLE_DEVICES=all so 98-nvidia.sh mounts host NVIDIA utilities/libs
#    (Slurm's device cgroup restricts access strictly to allocated GPUs).
# 2. Mask host /etc/ld.so.preload (e.g. libsoftmig.so) strictly inside the
#    container's private mount namespace before 98-nvidia.sh invokes
#    nvidia-container-cli (whose dlmopen RPC worker crashes if a host preload
#    library calls dlsym(RTLD_NEXT, ...)). Host /etc/ld.so.preload is untouched.
set -eu

if [ "${NVIDIA_VISIBLE_DEVICES:-void}" = "void" ] && { [ -n "${CUDA_VISIBLE_DEVICES:-}" ] || [ -n "${SLURM_JOB_GPUS:-}" ]; }; then
    export NVIDIA_VISIBLE_DEVICES="all"
    if [ -n "${ENROOT_ENVIRON:-}" ]; then
        printf "NVIDIA_VISIBLE_DEVICES=all\nNVIDIA_DRIVER_CAPABILITIES=%s\n" "${NVIDIA_DRIVER_CAPABILITIES:-compute,utility}" >> "${ENROOT_ENVIRON}"
    fi
fi

if [ "${NVIDIA_VISIBLE_DEVICES:-void}" != "void" ] && [ "${NVIDIA_VISIBLE_DEVICES:-}" != "none" ] && [ -s /etc/ld.so.preload ]; then
    enroot-mount - <<< "/dev/null /etc/ld.so.preload none bind,ro,nosuid,nodev,noexec,private"
fi
