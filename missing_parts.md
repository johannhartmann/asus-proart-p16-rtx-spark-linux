# Open hardware qualification

| Area | Acceptance test |
| --- | --- |
| NVENC | Record or stream live H.264, HEVC and AV1 using the [FFmpeg package](platform/video/README.md). Verify the hardware encoder, independent decode, frame continuity and A/V sync. Repeat after resume and under concurrent GPU load. |
| NVDEC | Test the remaining codec and profile variants in mpv, FFmpeg and Chrome. Verify hardware frames and pixel correctness. Repeat after resume and during concurrent playback. |
| Chrome WebRTC | Use a real two-participant Meet call. Confirm the outgoing codec and encoder implementation on the sending machine, measure CPU use and dropped frames, and check the received video. [Chrome H.264 bridge](platform/video/vaapi-h264/README.md) |
| Video processing | Measure sustained optical-flow interpolation throughput, frame retention, occlusion artifacts and visual quality on real footage. Verify HDR luminance and color accuracy on the internal panel and on supported external displays. [Media commands](platform/video/tools/README.md) |
| USB cameras | Check RGB and IR capture before and after suspend on both USB hosts. Verify device reopen, privacy control, indicator behavior and portal capture, including permission revocation. |
| MIPI/CSI cameras | Qualify on a machine with the actual ACPI sensor, receiver and ISP. Confirm capture through a normal libcamera application. The H7607BA uses USB cameras. |
| Internal audio and sleep | Capture the failing DL0 STOP request and mailbox completion. Verify the fix with ALSA and PipeWire plus repeated physical s2idle cycles and functioning audio after wake. [Audio](docs/audio.md) |
| Native USB4 | Disconnect and reconnect a dock that establishes a native USB4 tunnel. Check display, USB devices, runtime PM and suspend with Lockdep active. DisplayLink uses a separate USB graphics path. |
| Pluton | Add Linux consumer integration for any implemented service and exercise it via its normal userspace interface. Current support covers PCBI metadata queries. [Protocol](platform/pluton/protocol.md) |

Use the [codec probe](scripts/check-n1x-media.py), [WebRTC loopback](scripts/check-browser-encode.mjs), [camera portal check](scripts/check-p16-camera-portal.py) and [ALSA validator](scripts/validate-dsp-audio.py) to isolate failures before testing in the target applications. For codec checks, require the intended encoder or decoder and complete output. An application that silently falls back to software fails the hardware check.

Use the matching kernel and module bundle. Run offline checks before staging a change. Group physical checks for the same candidate into one attended boot.
