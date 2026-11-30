# Legacy Arch/Omarchy installation on Linux 7.2.8

This procedure uses the reference ACPI inputs and the older kernel package
under [kernel/](../kernel/). It documents how to reproduce that installation
and retain a recovery setup. For the current Omarchy kernel, use the
[7.3.6 port](../ports/omarchy-7.3.6/README.md).

## Build

The steps below are for the reference-ACPI Arch/Omarchy package path. Start from a
working AArch64 installation with mounted `/boot`, Limine, mkinitcpio, matching
running-kernel headers and a working NVIDIA installation. Before any package
changes, prepare the [recovery entry](../README.md#recovery). This repository
does not provision a base OS, disk layout, encryption or firmware bootloader.

On a fresh Omarchy Nightly installation, run `omarchy update -y` before
installing dependencies. Required tools include `base-devel`, `dkms`, `git`,
`python`, `binutils`, `libarchive`, `gnupg`, `patch`, `7zip`, `innoextract` and
`wimlib`. The kernel's complete build dependency list is in
[`kernel/PKGBUILD`](../kernel/PKGBUILD); the policy also requires UPower 1.91.5 or
newer. Install the distribution's NVIDIA open DKMS/kernel-module package and
matching `nvidia-utils`; this repository does not package NVIDIA's driver.
Secure Boot signing/enrolment is not automated here; a signing setup must cover
the kernel/UKI and external modules before using them under an enforcing system.

### 1. Check out and test the sources

Run builds as a normal user. Commands below start at the repository root;
subshells keep directory changes local to each build.

```sh
git clone https://github.com/johannhartmann/asus-proart-p16-rtx-spark-linux.git
cd asus-proart-p16-rtx-spark-linux
python3 -m unittest discover -s tests -v
```

### 2. Prepare board firmware and policy packages

```sh
sudo scripts/dump-acpi.sh
python3 scripts/build-acpi.py
python3 scripts/peripherals.py prepare
make -C packages MAKEPKG='makepkg --nodeps'
```

The dump creates `build/firmware`; it refuses to overwrite an existing capture.
The ACPI builder uses only the original ASUS power SSDT and produces
`build/acpi/kernel/firmware/acpi/SSDT.aml`; it generates no DSDT override or
combined ACPI CPIO archive. `peripherals.py prepare`
downloads/verifies the ASUS archive and extracts three
Cirrus files into `build/speaker-firmware`. No Windows installer is executed.

| Package | Built package directory | Installed role |
| --- | --- | --- |
| `p16-acpi-firmware` | `build/packages/p16-acpi-firmware/` | Early BIOS-300 SSDT at `/usr/lib/firmware/acpi/p16/SSDT.aml` |
| `p16-speaker-firmware` | `build/packages/p16-speaker-firmware/` | Cirrus images and speaker-ID aliases under `/usr/lib/firmware/cirrus/` |
| `p16-platform-policy` | `build/packages/p16-platform-policy/` | Initramfs, boot/update guards, input and battery policy |

Only the generated SSDT is installed. A captured DSDT embeds boot-dependent
memory addresses and must never be included in an initramfs. OEM firmware and
machine captures remain local and are not redistribution grants.

### 3. Build the platform drivers and their firmware

Build the independent DKMS packages:

```sh
(
  for component in sensorhub als scp pluton; do
    (cd "platform/$component" && makepkg --nodeps) || exit 1
  done
)
```

Every build must succeed before continuing. The resulting packages remain in
the corresponding `platform/COMPONENT/` directory. `--nodeps` defers dependency
installation until the package transaction; it does not disable checksums/tests.
The sensorhub/ALS packages replace their corresponding modules: follow the
[ALS initramfs checks](../platform/als/README.md) and do not retain competing copies.

For the SROOT provider, place the companion NPU checkout at `../n1x-lab/npu`
and use the matching revision linked by this checkout's
[qualification guide](../docs/driver-qualification.md#reproducible-candidates).
Follow its [firmware acquisition procedure](https://github.com/johannhartmann/n1x-npu-linux/blob/master/docs/setup.md)
to obtain and verify `sources/sroot-v0.bin` and `sources/sroot-v1.bin`; copy
those two files into `platform/dsp/provider/firmware/`. Then:

```sh
python3 scripts/prepare-sroot-provider.py
(cd platform/dsp/provider/firmware && makepkg)
(cd platform/dsp/provider && makepkg --nodeps)
(cd platform/dsp && makepkg --nodeps)
```

The snapshot script rejects a provider/client header mismatch and writes the
provider PKGBUILD and receipt. Do not bypass that check or combine a newer
companion driver with an older DSP client. Outputs are respectively
`n1x-sroot-firmware-local`, `n1x-sroot-provider-dkms` and `n1x-adsp-dkms` in
the three build directories. Installing the DSP module does not enable boot.

If explicitly qualifying DSP firmware, prepare its signed images separately:

```sh
python3 scripts/prepare-platform-sources.py --fetch-vendor
python3 scripts/extract-platform-drivers.py
python3 scripts/prepare-dsp-firmware.py --dest platform/dsp/firmware
(cd platform/dsp/firmware && makepkg)
```

Extraction uses the pinned OEM inputs and produces `n1x-adsp-firmware-local`.
Leave DSP startup disabled during ordinary platform qualification.

Prepare and register the matching hwmon source without loading it:

```sh
bash scripts/prepare-spark-hwmon.sh
sudo dkms add "$PWD/build/spark_hwmon"
```

Skip `dkms add` if that exact source version is already registered; preserve
and investigate any source conflict instead of overwriting it. Target-kernel
DKMS builds happen after its headers are installed. The helper's printed
`install-dkms.sh` command reloads the running kernel's module and is not the
candidate-staging path. See [telemetry instructions](../improvements/telemetry/README.md)
for the separate Linux 7.3 source path.

### 4. Build the matching kernel and headers

```sh
bash scripts/build-kernel.sh
```

This verifies upstream signatures with an isolated keyring and produces
`linux-p16-platform` and `linux-p16-platform-headers` in `kernel/` (unless
`PKGDEST` is set). To identify exact package filenames without guessing a
version, run `makepkg --packagelist` from each package's build directory.

For isolated candidate builds, use
`scripts/prepare-kernel-candidate.py --output DIR --build`; its packages go
under `DIR/packages/`, with a manifest recording input/output identities.
See [candidate qualification](../docs/driver-qualification.md) for matching
platform and NVIDIA module builds. A successful build is not a boot result.

## Installation and updates

Use the exact newly built package paths, excluding stale versions and `.sig`
files. The sequence for the pinned package path is:

1. Install `p16-acpi-firmware`, `p16-speaker-firmware` and `p16-platform-policy`
   together with `pacman -U`. This installs board policy before the new kernel;
   keep the recovery copy and original kernel/modules intact. With the default
   `.pkg.tar.zst` package suffix and one fresh build in each directory:

   ```sh
   sudo pacman -U build/packages/p16-acpi-firmware/*.pkg.tar.zst \
     build/packages/p16-speaker-firmware/*.pkg.tar.zst \
     build/packages/p16-platform-policy/*.pkg.tar.zst
   ```

2. Install the update guard immediately, before another package transaction:

   ```sh
   sudo /usr/lib/p16-platform/install-guard
   ```

3. Install the kernel and headers together with the four independent DKMS
   packages, SROOT firmware/provider and DSP module. Include the optional DSP
   firmware only for an explicit candidate. For example, on a fresh build tree:

   ```sh
   sudo pacman -U kernel/linux-p16-platform-*.pkg.tar.zst \
     platform/sensorhub/n1x-sensorhub-dkms-*.pkg.tar.zst \
     platform/als/hid-sensor-als-dkms-*.pkg.tar.zst \
     platform/scp/n1x-scp-dkms-*.pkg.tar.zst \
     platform/pluton/n1x-pluton-dkms-*.pkg.tar.zst \
     platform/dsp/provider/firmware/n1x-sroot-firmware-local-*.pkg.tar.zst \
     platform/dsp/provider/n1x-sroot-provider-dkms-*.pkg.tar.zst \
     platform/dsp/n1x-adsp-dkms-*.pkg.tar.zst
   ```

   The kernel glob includes its headers. Review the expanded files first; use
   exact paths instead if the directories contain multiple builds. Required
   NVIDIA and `spbm` modules must also be installed for the new release.
4. Confirm every DKMS build succeeded. The managed hook checks module ABIs and
   then invokes `limine-mkinitcpio linux-p16-platform`. Its expected UKI is
   `/boot/EFI/Linux/omarchy_linux-p16-platform.efi`, with a generated Limine
   entry carrying `kernel-id=linux-p16-platform`. After correcting any failed
   hook, explicitly run:

   ```sh
   sudo dkms autoinstall -k TARGET_RELEASE
   sudo limine-mkinitcpio linux-p16-platform
   sudo p16-platform-update-check --all
   ```

   Replace `TARGET_RELEASE` with the release in the built package/manifest,
   not the old value from `uname -r`. A post-transaction failure can leave
   packages installed; stop and fix it before rebooting.
5. Keep the working entry as default and select the candidate manually for the
   first boot. The pinned ACPI-override image needs the packaged
   `acpi_osi="!Windows 2022"` policy, early SSDT, input/GPU modules and the existing
   root/encryption arguments. Preserve `console=tty0 acpi=nospcr`. Do not copy
   another machine's complete command line. Check the generated image before
   choosing it:

   ```sh
   sudo python3 scripts/verify-boot.py \
     --image /boot/EFI/Linux/omarchy_linux-p16-platform.efi
   ```

   This verifier is specific to the pinned ACPI-override package path; it checks
   image/menu hashes, the reference SSDT, payload and module dependencies. It
   does not check a BIOS label, establish Secure Boot trust or apply to the
   separate Linux 7.3 patch path.
6. Enable `p16-charge-limit.service`. NPU/DSP startup uses ACPI module aliases,
   without a boot service. Restart UPower so its
   critical-battery power-off policy is active:

   ```sh
   sudo systemctl enable p16-charge-limit.service
   sudo systemctl restart upower
   ```

The pinned battery policy requests 100%; adjust it through normal systemd
configuration overrides if desired. The Linux 7.3 patch path imposes no charge
threshold. Follow [update procedures](../docs/update-safe.md) for subsequent
transactions and `.pacnew` files. DSP firmware publication remains opt-in;
retained allocations cannot be released by unloading a live instance.

## Verify the installation

After manually selecting the new entry, confirm the running release matches
the build, then inspect the interfaces changed here:

```sh
uname -r
dkms status
nvidia-smi
cat /sys/firmware/acpi/platform_profile_choices
cat /sys/power/mem_sleep
sensors
cat /proc/asound/cards
lsmod | grep -E "n1x_(npu_bootstrap|adsp)"
journalctl -b -p err
```

Expected results: DKMS lists the required modules as installed for the new
release; NVIDIA reports the matching userspace driver; firmware profiles are
exposed; `[s2idle]` is selected; `spbm_n1x`/ASUS monitoring and the SoundWire
card appear. The NPU and DSP kernel probes must report successful initialization. These checks
establish interfaces, not physical audio, inference accuracy or sleep recovery.

For the fully installed pinned platform bundle, the bounded diagnostic audit
writes a new report without installing/replacing modules or starting services:

```sh
sudo python3 scripts/verify-platform-install.py --report build/postboot-report.json
```

It performs firmware queries and fails on missing/mismatched components.
Choose a new report filename each run. For proof of a new boot, record
`cat /proc/sys/kernel/random/boot_id` beforehand and pass that old value with
`--after-boot-id`. The auditor is not a generic check for the Linux 7.3 path.

Physical qualification must cover early keyboard input, the packaged touchpad
policy, light response, corrected audio routes and numerical NPU output. Test suspend only in a disposable session
using the relevant [sleep guide](../improvements/kernel/README.md#suspend-and-recovery)
and DSP restrictions. Promote a candidate only after those results are recorded.

## Installation field report

A second H7607BA (BIOS H7607BA.300, EC 2.16) completed the older
installation guide at commit
`4b34f31` on Nightly 2026.10.26.466, with `omarchy update -y` before
installing dependencies. On `7.2.8-23-omarchy-p16-asus`, the boot checks
passed; the keyboard and touchpad (`093A:4F01`) enumerated, and the
touchpad worked in use. Battery charge,
power profiles, the SoundWire card and NVIDIA driver 615.78.08 were present.
Audible playback, CUDA and suspend were outside the scope of this field report.
