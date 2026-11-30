# Linux 7.3 patch series validation

The exported series targets a pristine Linux 7.3 tree. Source tests cover patch application, Kconfig, component behavior and the telemetry module. Physical results from integrated H7607BA kernels cover BIOS 303 and 305 on 20-core N1X hardware. The compact export still needs a full build and hardware run as a unit.

| Area | Verified behavior and limits |
| --- | --- |
| Suspend | Physical s2idle and wake worked on tested 20-core systems. Test 18-core systems, RTC wake, native USB4 and sustained power separately. |
| ASUS WMI | Power profiles, battery threshold and fan RPM were available. Firmware retains fan control. |
| SPI HID / IIO | Sensor readings changed with illumination and resumed after sleep. Absolute calibration remains open. |
| MT7925 | Simultaneous 5/6 GHz links passed bounded connectivity tests. AP roaming and resume still need qualification. |
| Audio | Speaker routing and jack switching worked. The public PipeWire graph still needs on-device listening validation. |

```sh
python3 improvements/verify.py
```
