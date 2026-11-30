# Driver qualification

Use the [Omarchy kernel and driver build](../ports/omarchy-7.3.6/README.md). Keep a working boot entry with its matching package set.

## Reproducible candidates

```sh
python3 -m unittest discover -s tests -v
bash scripts/check-kernel-drivers.sh
```

For external modules, match the kernel release, symbol CRCs and split BTF to the target build. Keep the kernel and driver input receipts together. For memory and race diagnostics, build separate KASAN and KCSAN candidates.

## Hardware sequence

1. Verify Limine image hashes, effective root selection, firmware and matching modules before selecting the candidate.
2. After boot, check kernel release, root, module versions and the kernel journal. Verify login, networking, the internal panel and external display hotplug.
3. Run numerical NPU tests and exercise Pluton, SCP, the ambient light sensor, camera capture and codec workloads.
4. Run the [audio checks](audio.md#qualification-after-the-fresh-boot) and [checked reload](audio.md#module-reload-qualification) if driver code changed.
5. Run attended s2idle with Lockdep enabled. Check audio, displays, codecs, cameras and NPU operation after resume in the same boot.
