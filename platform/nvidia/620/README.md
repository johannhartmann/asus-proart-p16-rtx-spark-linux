# NVIDIA 620 kernel fixes

This package installs the version-scoped DKMS configuration for `nvidia-open-dkms 620.70.06`. It includes the [shared DRM and PM fixes](../README.md), content-protection lock retry and P16 s2idle admission. The [Omarchy port](../../../ports/omarchy-7.3.6/README.md) builds matching modules with seven additional Omarchy display patches.

```sh
makepkg --verifysource
makepkg
```

Install the matching NVIDIA userspace and kernel packages together. The s2idle test requires `nvidia.p16_s2idle=1` and the [VT handoff](../sleep/README.md). Check that `/sys/module/nvidia/parameters/p16_s2idle` reads `Y`.

Use the [Tegra RMAPI package](rmapi-tegra/PKGBUILD) for EGL and the [NVENC session correction](nvenc/PKGBUILD) with the [FFmpeg package](../../video/README.md).
