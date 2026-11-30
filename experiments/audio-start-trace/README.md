# Read-only PCM START trace

This optional bpftrace program records the maintained AFE/DSP playback START
path for `aplay` and `arecord`. It prints the ALSA state, expected/current endpoint
format, memif/substream ownership, IRQ reservation/readiness, sleep gates,
DSP client/task/preparation state and endpoint/DSP/AFE start return values. It reads kernel
metadata; it writes no registers, sends no firmware commands and starts no PCM
stream. It exits after 30 seconds and is never installed or started by a service.

Use the matching, already loaded DSP and AFE modules with BTF enabled. From the
repository root:

```sh
pkexec --disable-internal-agent /usr/bin/bpftrace -B line \
  "$PWD/experiments/audio-start-trace/start.bt"
```

Run the intended bounded `aplay` request separately while the trace is attached.
A tracer may hold module references: stop it before attempting module reload.
Tracing changes timing and a passing traced request does not prove a race fixed.
No raw PCM samples are printed. Compilation or attachment failure produces no
hardware operation.

The two-pointer primary prefix is intentionally private to this trace. Its
offsets were checked against the matching module's DWARF: device at 0, DSP at
8. This avoids selecting an unrelated forward-only BTF declaration with the
same structure name. Recheck the layout when changing driver revisions.
