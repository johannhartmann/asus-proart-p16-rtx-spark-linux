# Linux support for the ASUS ProArt P16 RTX Spark

Linux hardware enablement for the ARM64 ASUS ProArt P16 H7607BA with NVIDIA
N1X/RTX Spark: kernel patches, ACPI preparation, platform drivers, firmware
packaging and instructions for using the devices through normal Linux APIs.

The current Omarchy port is **`7.3.6-10.1-omarchy-p16`**, with NVIDIA
**620.70.06**. The P16 booted this release into Hyprland with Wi-Fi and
Ethernet. Aquamarine 0.16.0-1.23 and DisplayLink 6.4.0-4 passed QGeeM dock
hotplug with a 4K/60 Hz BenQ display. NVENC and NVDEC passed H.264, HEVC and
AV1 workloads. One s2idle cycle completed, and an intermittent internal
audio STOP timeout remains open. The previous qualified boot is still
the machine's default. See the [native test record](docs/evidence/omarchy-update-20261128.md#native-736-101-startup-and-displaylink-dma-buf-warning).

The [Linux 7.3 patch series](improvements/README.md) includes separate physical
results on BIOS 303 and 305. Drivers check ACPI resources and firmware
interfaces. BIOS versions identify the systems used for those tests.

## Firmware compatibility

Compatible firmware can work across BIOS versions without a driver change.
The platform drivers select ACPI devices and check resource sizes, hardware
revisions, firmware protocols and reply bounds. Unsupported interfaces are
rejected by the affected driver instead of guessed from a BIOS version.
See [driver matching and checks](platform/README.md).

Build/source preparation and the CUDA test have no BIOS-version gate.
Board-specific diagnostic tools retain their hardware scope and operation-specific
module, DMA and firmware checks. These checks establish eligibility for the
operation; physical functionality still needs hardware qualification.

The historical ACPI override builder is deliberately narrower: its AML
byte-splices require exact verified input tables. Those inputs were recorded
on BIOS 300, but the builder checks their contents, not the BIOS label.
Changed AML needs a separately verified transformation; it is not a reason to
disable an otherwise compatible platform driver. The Linux 7.3 patch path has
its own ACPI integration and does not use that override package.

The [SSDT-removal preparation](docs/native-acpi-migration.md) provides an
offline staging tool and explicit native/legacy image checks. It creates a
separate test UKI with the same kernel/modules/command line and no ACPI override;
the legacy default and package dependency remain until the EC/battery/profile
comparison has passed. Preparing an image does not install it or qualify a boot.

## Choose an installation path

These are hardware-enablement sources for the **ARM64 H7607BA**, used on top
of a working Linux installation. They are not an installer for the AMD/x86 P16.

| Your starting point | Use | Validation and prerequisites |
| --- | --- | --- |
| Working ARM64 Omarchy with Limine and mkinitcpio | [Omarchy 7.3.6-10.1 port](ports/omarchy-7.3.6/README.md) | Use the pinned kernel, headers and NVIDIA 620.70.06 bundle together. Keep a tested recovery entry during qualification. |
| Reproducing the reference-ACPI installation | [Legacy 7.2.8 build and installation](docs/legacy-7.2.8.md) | The SSDT builder requires the verified AML input layout recorded on BIOS 300. |
| Integrating Linux 7.3 into a distribution | [Ordered kernel series](improvements/kernel/README.md), then [speaker routing](improvements/audio/README.md) and [telemetry](improvements/telemetry/README.md) | Physical evidence covers integrated 20-CPU BIOS 303/305 kernels; these versions are not an eligibility whitelist. Use the distro's packaging/boot process and the separate guide's ACPI policy. |
| Experimental DSP/AFE/provider changes | [Driver qualification](docs/driver-qualification.md) and the [DSP guide](platform/dsp/README.md) | Keep the matching kernel, AFE, DSP and SROOT ABI together. Published devices cannot be replaced live. |
| Another BIOS, kernel version or distribution | Check interface compatibility and qualify the relevant path | A BIOS label alone neither permits nor rejects a driver. Compatible interfaces need no BIOS-specific port; changed protocols or AML layouts need corresponding support. Do not apply the 7.3 series over an already patched tree. |

## Hardware enablement in this project

This table covers changes maintained or integrated here. Reference kernel
patches retain their upstream authorship; carrying a driver is not a claim
that this project wrote it. See [driver status](docs/platform-driver-status.md)
and [physical validation](improvements/VALIDATION.md) for implementation and
hardware-test limits.

| Area | Work in this repository | Driver/interface and qualification |
| --- | --- | --- |
| N1X coordinated s2idle | CPU/domain coordination, LPS0 timing, P16 admission and BIOS 305 timing fixes in patches 1120–1127 | Use the [Linux 7.3 sleep procedure](improvements/kernel/README.md#suspend-and-recovery). Physical results cover 20-CPU BIOS 303/305; 18-CPU admission remains tentative. |
| NVIDIA GPU boot integration | N1X GPU/IOMMU prerequisites, firmware-framebuffer policy, NVIDIA modules in the encrypted-disk initramfs and kernel/userspace version checks | Matching NVIDIA packages are required; see [GPU integration](#driver-and-userspace-interfaces). The NVIDIA GPU driver itself comes from NVIDIA. |
| ASUS keyboard and hotkeys | Integrated reference patches for backlight, Fn-lock and media keys; early `hid_asus` loading for the encrypted-disk prompt | Early input uses I2C HID and `hid_asus`; WMI provides hotkey events. Fn+Esc and the application key were tested; Fn+F7 external-display selection remains unvalidated. |
| PixArt touchpad `093a:4f01` | P16 libinput pressure/palm policy in `config/p16-touchpad.quirks`, plus the reference pressure-pad patch | Installed by `p16-platform-policy`, consumed by libinput. Touchpad operation was tested. |
| MT7925 Wi-Fi MLO | Backport of Andrei Rusu de Castro's upstream MLO membership correction, patch 9105 | Remains in the existing `mt7925e`/`mt76` stack. Simultaneous 5/6 GHz links and bounded connectivity tests passed; inter-AP roaming remains unvalidated. |
| GL9767 SD-reader resume | Bounded PCIe identity retry for the soldered P16 reader, patch 1121 | Included in the Linux 7.3 series; SD recovery after sleep was tested. This is a resume fix, not a new storage driver. |
| N1X USB4 and USB power management | Integrated reference ACPI/Type-C/USB4 and xHCI PM patches, plus packaged host-router power policy | Native USB4 tunnelling still needs a [physical dock test](docs/evidence/omarchy-update-20261128.md#native-boot-failure-and-limine-correction). |
| USB DisplayLink graphics | Packaged ARM64 DisplayLinkManager and EVDI, with a P16 Aquamarine patch set | QGeeM hotplug and BenQ 4K/60 Hz passed under Hyprland on 7.3.6-10.1. |
| VEML3328 light/color sensor over SPI HID | Virtual-GPIO, deferred-IRQ and ACPI-reset fixes; serialized HID transactions and per-channel ALS scale backport | Exposed through HID/IIO and `iio-sensor-proxy`; see [sensor interfaces](#driver-and-userspace-interfaces). Light response and a resume cycle were tested; optical calibration remains unverified. |
| MT8901 / Cirrus speaker audio | CS35L56 firmware extraction/packaging, P16 DAPM routing, public PipeWire crossover graph and AFE SRAM/playback integration | Follow [speaker setup](improvements/audio/README.md). Local routing/tuning was tested; the public graph still needs its own listening validation. |
| Two HiFi5 DSPs and one HiFi1 DSP | `n1x_adsp`: signed-image preparation, SROOT loading, bounded IPC, HiFi1 ALSA playback and primary HiFi5 capture | Follow the [DSP guide](platform/dsp/README.md). Startup is opt-in; HiFi5 capture requires the matching AFE correction and hardware qualification. Complete audio and sleep qualification remains required. |
| NPU / SROOT integration | Provider snapshot and DKMS packaging, signed firmware, native ACPI loading with translated DMA and DSP secure-loader interface | Follow [provider setup](docs/update-safe.md#npu-and-dsp). Inference driver/compiler/runtime development lives in the [companion project](https://github.com/johannhartmann/n1x-npu-linux). |
| SCP diagnostics | `n1x_scp`: firmware-log snapshots and checked version/descriptor queries | Debugfs interfaces are documented in the [SCP guide](platform/scp/README.md); sensor measurements use HID/IIO. |
| Pluton diagnostics | `n1x_pluton`: ACPI PFI transport and typed PCBI metadata queries | Use the [Pluton CLI](platform/pluton/pluton-info.py). Key operations and firmware updates are not implemented. |
| ASUS WMI, battery and fan reporting | ARM64 WMI integration, optional-capability guards, charge-threshold handling, firmware-profile/fan interfaces and critical-battery policy | Use [power interfaces](#driver-and-userspace-interfaces). Firmware retains fan control; the pinned policy requests a 100% charge threshold. |
| N1X thermal/power monitoring | `spark_hwmon` platform/firmware matching patches, hwmon integration and the repository's thermal monitor | Follow [telemetry setup](improvements/telemetry/README.md); read with `sensors` or `scripts/p16-temperatures`. Channel availability depends on firmware. |

## Driver and userspace interfaces

**Audio:** the MT8901 AFE and SoundWire machine driver feed the existing
CS42L43/CS35L56 ALSA/ASoC stack. `alsa-ucm-conf` supplies routing profiles;
PipeWire and WirePlumber provide desktop integration. The P16 additions are
Cirrus firmware preparation, machine DAPM routes, a public speaker-band
crossover graph, and the opt-in DSP-backed DL0/DL1 playback and UL1 capture frontends. See
[speaker integration](improvements/audio/README.md) and the
[DSP/AFE interface](platform/dsp/README.md). The three DSPs use `n1x_adsp`
and SROOT rather than a SOF firmware port. The native HiFi5 capture transport is implemented; beamforming and noise
suppression are not established firmware capabilities. The DSP retains its
memory and provider leases until checked shutdown. Complete analog-endpoint
and sleep qualification is still required.
See the [interface versions and hardware evidence](docs/platform-driver-status.md#current-dsp-interface-requirements).

**Light/color sensor:** `spi_hid_acpi` → `hid_sensor_hub` →
`hid_sensor_als` → IIO. The SPI/GPIO/reset fixes restore transport; the
[ALS backport](platform/als/README.md) preserves each channel's descriptor
scale. `iio-sensor-proxy` is the desktop-facing consumer. `n1x_scp` provides
[firmware diagnostics](platform/scp/README.md), not a duplicate sensor driver.

**NPU and DSP secure loading:** `n1x_npu_bootstrap` owns the DLA/SROOT endpoints
and exposes the DRM accelerator interface at `/dev/accel/accel0`. This
repository packages its provider for DSP integration. ACPI binding, translated
DMA setup and firmware initialization belong to the kernel drivers. The
[companion project](https://github.com/johannhartmann/n1x-npu-linux) maintains
the inference driver, native `t254` compiler, ONNX runtime and cuDLA backend.
Its standalone `n1x-npu-driver` package is an alternative package path; do not install
both driver packages for the same devices.

**Power and telemetry:** ASUS WMI exposes firmware profiles, charge thresholds
and fan RPM. The patched `spbm` driver exposes N1X temperature/power channels
through hwmon as `spbm_n1x`; `scripts/p16-temperatures` is the repository's
read-only monitor. Firmware retains fan control. The pinned policy package
requests a 100% charge threshold; the Linux 7.3 patch series imposes no threshold.

**Pluton:** `n1x_pluton` exposes typed PCBI metadata queries through
`/dev/n1x-pluton` and the developer diagnostic CLI in `platform/pluton/pluton-info.py`. The
[protocol guide](platform/pluton/protocol.md) documents its allowlisted
commands. Key operations and firmware updates are not implemented.

**GPU integration:** NVIDIA supplies the open GPU modules, DRM/KMS and CUDA
userspace. This repository carries N1X IOMMU prerequisites, the
firmware-framebuffer boot policy, early NVIDIA initramfs loading and module/UKI
version checks. `cuda/vector-add.cu` and `scripts/check-cuda.sh` provide the
project's arithmetic smoke test (`sm_121`); compiler/device compatibility is
checked by CUDA rather than a BIOS-version restriction.
Hardware video encode/decode remains only partly qualified. Bounded H.264,
HEVC and AV1 VA-API and CUVID/NVDEC decode, short H.264/VP9/AV1 hardware
playback in the installed Chrome launcher, Vulkan Video encode including a live P16
RGB camera recording, an OBS raw-output bridge that records H.264/AAC with
Vulkan Video, mpv playback and camera use in Chromium WebRTC and OBS
are recorded in the [media evidence](docs/evidence/n1x-media-20261118/README.md).
The isolated NVENC FFmpeg candidate fails to open an encoder session on the
current driver; Vulkan Video encode is a separate API. Explicit AV1 Vulkan
rate-control settings produced invalid output in a bounded 720p test.
Optional [P16 media commands](platform/video/tools/README.md) expose the tested
mpv playback and Vulkan camera-recording paths without replacing FFmpeg.
The [media support plan](missing_parts.md) defines the codec, video-effects and
camera implementation and application-use gates.

## Components

| Path | Purpose |
| --- | --- |
| `ports/omarchy-7.3.6/` | Current Omarchy kernel and matched NVIDIA/P16 module packages |
| `kernel/` | Legacy Linux recipe and shared P16 kernel patches |
| `acpi/` | Attributed ACPI builder and verified input transformations |
| `platform/` | DSP, SCP, Pluton, SPI HID and HID ALS drivers |
| `packages/` | Platform policy, DisplayLink, Aquamarine and local firmware PKGBUILDs |
| `config/` | mkinitcpio, Limine, module, udev and systemd policy |
| `scripts/` | Source preparation, build tools and manual diagnostics |
| `upstream/spi-hid/` | Dependency-pinned SPI HID review series |

For the standard ALSA/PipeWire DSP audio candidate, see [audio setup](docs/audio.md).

See [driver status](docs/platform-driver-status.md),
[matching policy](platform/README.md) and
[upstream requirements](docs/upstream-readiness.md) for scope and limitations.

## Linux 7.3 hardware improvements (BIOS 303/305)

A separate [hardware patch guide](improvements/README.md) provides an ordered
Linux 7.3 series with N1X prerequisites, coordinated s2idle and LPS0 timing,
ASUS WMI, battery controls, SPI-HID/light-sensor fixes and the upstream MT7925
MLO correction. It also includes speaker routing, an open PipeWire graph,
telemetry and source regression tests.

This is an alternative source-patch path for maintainers and other Linux
distributions. Its patch order targets a pristine Linux 7.3 tree. The BIOS 303
validation ran without a DSDT override. See the [physical results and limits](improvements/VALIDATION.md).
18-CPU admission is tentative, and the neutral public audio graph still
requires runtime and physical listening validation.

## Build

Follow the [Omarchy 7.3.6 build and staging guide](ports/omarchy-7.3.6/README.md)
to prepare the pinned sources, package the kernel and matching drivers, and
build the DisplayLink and Aquamarine packages. Start from a working ARM64
installation with a verified [recovery entry](#recovery).

The [legacy guide](docs/legacy-7.2.8.md) covers the original package and
reference-ACPI firmware procedure.

Check the repository without installing packages or touching hardware:

```sh
python3 -m unittest discover -s tests -v
bash scripts/check-kernel-drivers.sh
```

## Recovery

Before changing packages, identify the UKI used by the working Limine entry.
Copy that **actual working image** to a separate filename; do not rename or
replace it. For example, replacing `WORKING.efi` with its real basename:

```sh
sudo cp -a /boot/EFI/Linux/WORKING.efi /boot/EFI/Linux/p16-recovery.efi
b2sum /boot/EFI/Linux/p16-recovery.efi
```

Save `/boot/limine.conf` separately and add a top-level entry using the full
128-character BLAKE2b digest just printed:

```text
/Omarchy-P16-Recovery
    protocol: efi
    path: boot():/EFI/Linux/p16-recovery.efi#BLAKE2B_DIGEST
```

Keep exactly one `timeout: 5` and `quiet: no` setting in the menu. Preserve
its existing working `default_entry`. Boot the recovery copy once before
relying on it, and retain that kernel's installed package, headers and modules:
a UKI copy alone does not preserve modules needed after mounting the root filesystem.
The managed wrapper does not rebuild this separate recovery copy.

If the candidate fails, select `Omarchy-P16-Recovery` in Limine and keep it as
the default while diagnosing. Do not unload NVIDIA during desktop use or
force-unload published DSP/provider modules. Repair/reinstall the failed
candidate's matching packages, rerun DKMS and the image checks, then retry
manually. If the menu itself is damaged, use a known-working ARM64 rescue
medium to mount the installed root and boot partitions and restore the saved
menu and recovery image; follow the distribution's unlock/mount/chroot procedure.

## Sources and licenses

Input versions and hashes are recorded in `sources.json`,
`config/platform-sources.json`, `config/platform-oem.json` and driver-local
`provenance.json` files. Protocol notes describe verified fields and remaining
unknowns. Python is used for input preparation, offline tests and diagnostics;
firmware transport, memory ownership and playback callbacks run in C drivers.

The board enablement builds on
[Josephine Pfeiffer's Arch Linux ARM ProArt P16 work](https://github.com/pfeifferj/archlinuxarm-proart-p16).
See [LICENSES.md](LICENSES.md) for source and OEM asset terms. Contributor
attribution, license headers and existing patch sign-offs are preserved.

## Acknowledgements

A big thank-you to **Josephine Pfeiffer**, **Jordi Ibáñez** and
**Sean Kenneth Doherty** for helping improve Linux support on the ProArt P16.
Your contributions and shared experience are much appreciated!
