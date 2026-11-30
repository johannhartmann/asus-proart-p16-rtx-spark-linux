# N1X FFmpeg codec package

Build the pinned ARM64 package in this directory.

```sh
MAKEFLAGS=-j16 makepkg --cleanbuild
```

The package provides `ffmpeg-n1x`, `ffprobe-n1x` and `ffplay-n1x`. On NVIDIA 620.70.06, install the [NVENC session correction](../nvidia/620/nvenc/PKGBUILD). `ffmpeg-n1x-video 9.0.2-8` calls the launcher automatically.

```sh
ffmpeg-n1x -i input.mkv -c:v h264_nvenc -c:a copy output.mkv
ffplay-n1x -enable_vulkan -vcodec hevc_cuvid input.mkv
```

Use `hevc_nvenc` or `av1_nvenc` for HEVC or AV1 output. For HEVC 4:2:2 playback, use CUVID with the Vulkan renderer. For 10/12-bit HEVC 4:4:4 VA-API readback, use `hwdownload,format=yuv444p16le` with the packaged Q416 mapping.

This package installs separate binaries alongside the distribution’s FFmpeg. [Hardware checks](../../missing_parts.md)
