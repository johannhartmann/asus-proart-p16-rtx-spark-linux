# P16 media commands

| Command | Use |
| --- | --- |
| `p16-video-play FILE_OR_URL` | mpv with NVIDIA VA-API decode and the Vulkan/libplacebo renderer. Add `--hwdec=hevc-vulkan` for HEVC 4:4:4. Use [FFplay with CUVID](../README.md) for HEVC 4:2:2. |
| `p16-hdr-play HDR10_HEVC_FILE` | HDR10 HEVC on the internal OLED. The launcher restores the monitor configuration on exit. |
| `p16-record-camera-vulkan SECONDS OUTPUT.mkv` | Internal RGB camera to H.264 with Vulkan Video. Add `--av1` for all-intra AV1 or `--fixed-fps` to temporarily disable variable-rate exposure. Set `P16_RGB_DEVICE` to override the V4L2 device. |
| `p16-record-camera-gstreamer SECONDS OUTPUT.h264` | Internal camera to an elementary H.264 stream via GStreamer Vulkan Video. |
| `p16-video-chrome [URL or options]` | Chrome with NVIDIA VA-API decode in a dedicated profile. Set `P16_CHROME_PROFILE` to choose a different profile. Check `chrome://media-internals` for `VaapiVideoDecoder`. |
| `p16-camera-privacy status\|off\|on\|self-test` | USB authorization for the internal RGB/IR device. Changes require graphical Polkit authorization. Authorization may reset on reboot or device re-enumeration. |

The camera recording commands produce video only. The internal USB camera exposes a read-only UVC privacy control.

## OBS recording

1. In OBS Advanced Output → Recording, choose Custom Output (FFmpeg), output to URL, container `nut`, video encoder `rawvideo`, audio encoder `pcm_s16le` and audio track 1.
2. Set the URL to `${XDG_RUNTIME_DIR}/p16-obs-vulkan/feed.nut` with the environment variable expanded.
3. Start `p16-record-obs-vulkan OUTPUT.mkv`, then start recording in OBS. Stop recording to close the pipe and finalize the file.

The bridge encodes H.264 with Vulkan Video and audio with AAC. It accepts `--bitrate 2500k` and refuses to overwrite files. For browser H.264 encoding, see the [Chrome bridge](../vaapi-h264/README.md).
