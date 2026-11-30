# NVIDIA kernel fixes

Use the [620.70.06 package](620/README.md) for the current Omarchy port.

| Patch | Behavior |
| --- | --- |
| [DRM master-drop recovery](nvidia-drm-colorspace-deadlock.patch) | Back off a contended atomic modeset lock and rebuild the colorspace reset transaction. |
| [PM notifier lock ownership](nvidia-pm-notifier-owner.patch) | Keep ownership of the PM transition locks in one kernel worker from suspend preparation through resume. |
| [UVM PM lock order](nvidia-uvm-pm-lock-order.patch) | Preserve the UVM lock order during suspend preparation and recovery. |

Run `python3 platform/nvidia/test_deadlock.py` for the DRM regression and the [PM notifier fixture](../tests/pm-notifier-lock/README.md) for notifier transitions.

The package in this directory is bound to NVIDIA 615.78.08. The NVIDIA 620 package reuses the three patch files.
