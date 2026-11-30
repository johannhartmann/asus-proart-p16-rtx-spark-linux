# P16 audio

The internal SoundWire card uses ALSA/ASoC with CS42L43 and CS35L56. PipeWire and WirePlumber use the installed `mt8901-soundwire` UCM profiles for speakers, headset and microphones.

## Firmware

Prepare the local Cirrus assets and build their package from the repository root. The input manifest lists the required OEM files and SHA-256 digests.

```sh
python3 scripts/peripherals.py prepare
make -C packages p16-speaker-firmware
```

Install the resulting `p16-speaker-firmware` package. See the [speaker routing guide](../improvements/audio/README.md) and [firmware manifest](../config/speaker-firmware.json).

## DSP playback and capture

Use the matching [kernel and modules](../ports/omarchy-7.3.6/README.md). HiFi1 supplies DL0/DL1 playback, primary HiFi5 supplies UL1 capture, and secondary HiFi5 participates in boot and power management. See the [DSP configuration](../platform/dsp/README.md#normal-audio-integration) and [interface versions](platform-driver-status.md#current-dsp-interface-requirements).

## Qualification after the fresh boot

Run the ALSA playback, capture and duplex checks from the repository root.

```sh
python3 scripts/validate-dsp-audio.py --output build/audio-check
```

Use a new output directory per run. Check the speaker, internal mic, headset and headset mic in PipeWire. The standalone device-PM test is blocked with NVIDIA kernel suspend notifiers. Use the packaged [VT handoff](../platform/nvidia/sleep/README.md) for attended system sleep tests.

An intermittent DL0 STOP timeout can latch the audio DSP fault and block another suspend. [Current hardware results](../ports/omarchy-7.3.6/README.md#native-qualification)

## Module reload qualification

Install replacement module files built for the running kernel before starting. Close audio applications first. The maintenance command stops and restores the invoking user’s PipeWire services and keeps the NPU provider loaded.

```sh
pkexec --disable-internal-agent /usr/bin/python3 "$(realpath scripts/qualify-dsp-reload.py)" --reload
```

If a correctable module or service operation fails, fix it and run the same command with `--resume` in the same boot. The helper refuses to replay uncertain power transitions. Never force-unload published DSP modules. Repeat the PCM checks after reload.
