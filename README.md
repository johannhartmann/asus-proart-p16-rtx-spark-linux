# Linux support for the ASUS ProArt P16 RTX Spark

Kernel patches, drivers and packages for the ARM64 ASUS ProArt P16 H7607BA with NVIDIA N1X/RTX Spark.

## Build

Use the [Omarchy port](ports/omarchy-7.3.6/README.md) for kernel `7.3.6-10.1-omarchy-p16` and NVIDIA `620.70.06`. Start from a working ARM64 Omarchy installation with Limine. The separate [Linux 7.3 patch series](improvements/README.md) applies to a pristine kernel tree.

```sh
python3 -m unittest discover -s tests -v
bash scripts/check-kernel-drivers.sh
```

## Hardware enablement in this project

| Device | Linux interface and support |
| --- | --- |
| NVIDIA GPU | DRM/KMS, EGL, Vulkan and CUDA through the matching NVIDIA packages. [NVIDIA package](platform/nvidia/620/README.md) |
| External display | QGeeM DisplayLink hotplug and BenQ 4K at 60 Hz work with patched Aquamarine. Native USB4 tunnelling still needs a physical dock test. |
| Video codecs | H.264, HEVC and AV1 pass bounded NVENC and NVDEC workloads. [FFmpeg](platform/video/README.md) |
| Cameras | Internal USB RGB/IR via V4L2 and external USB cameras via UVC. [Media tools](platform/video/tools/README.md) |
| Internal audio | ALSA/ASoC, PipeWire and WirePlumber. An intermittent DL0 STOP timeout still affects suspend readiness. [Audio](docs/audio.md) |
| NPU and SROOT | ACPI-bound driver and DRM accelerator at `/dev/accel/accel0`. [NPU driver and runtime](https://github.com/johannhartmann/n1x-npu-linux) |
| Pluton and SCP | Pluton PCBI metadata queries and SCP firmware diagnostics. [Pluton](platform/pluton/protocol.md) · [SCP](platform/scp/README.md) |
| Sensors and power | HID/IIO light sensor, SPBM telemetry and ASUS WMI profiles, fan RPM and charge threshold. [Driver status](docs/platform-driver-status.md) |

## Driver and userspace interfaces

See the [driver architecture](docs/kernel-driver-architecture.md) for module boundaries and [missing_parts.md](missing_parts.md) for work still open.

## Recovery

Keep a working kernel, its matching modules and its Limine entry. On the test machine, **P16 NVIDIA 620 DRM + Suspend Test** is the working default, **Omarchy → linux-p16-platform-omarchy** selects 7.3.6-10.1, and **Omarchy-P16-Recovery** is the separate recovery entry. [Package updates and recovery](docs/update-safe.md)

## Sources and licenses

[sources.json](sources.json) pins kernel and driver inputs. The board integration builds on [Josephine Pfeiffer’s Arch Linux ARM ProArt P16 work](https://github.com/pfeifferj/archlinuxarm-proart-p16). See [LICENSES.md](LICENSES.md) for software and firmware terms.

Thanks to Josephine Pfeiffer, Jordi Ibáñez and Sean Kenneth Doherty for testing and contributions.
