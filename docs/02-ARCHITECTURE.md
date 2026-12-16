# 2. Architecture

Paths are relative to the project root `my-fpv-7/`. Cross-references like "section 3" are listed in `tools/docs/README.md` (Doc map).


```
TX15 ─ELRS 2.4 GHz─> RX ─> FC (ArduPilot) <─UART MAVLink2 / DDS─> Pi 5 ─Wi-Fi 5 GHz─> field router ─> ground PC
TX15 Backpack ─Wi-Fi 2.4 GHz─> field router (ELRS MAVLink to the GCS; section 4 item 13)
                            ├─ GPS M10 + compass (tail)             ├─ USB 2.0: OAK-D Lite (forward, depth)
                            ├─ optical flow + lidar (down)          └─ CSI: OV9281 (down: StabX-lite, precision landing, VIO)
                            ├─ FPV camera ─> analog VTX (SmartAudio, OSD) ─5.8 GHz─> Cobra X V4 goggles
                            └─ 4-in-1 ESC ─> 4 motors
Battery ─> ESC/FC;  battery voltage ─> DC-DC 5 V on plate B top (front bay) ─> Pi GPIO 5 V (bought 2×5 header socket PBD-10, on pins 1–10, with the UART)
RTK (only if the M10 is replaced): NTRIP ─> ground PC ─Wi-Fi─> Pi ─MAVLink GPS_RTCM_DATA─> FC ─> GPS
```

- FC does all stabilization and must fly safely with the Pi dead. The Pi only sends Guided-mode setpoints, heartbeats, obstacle data and vision position.
- RC mode switch always overrides the Pi. Keep a Stabilize/AltHold position.
- Link options:
  - MAVLink2 (`SERIALx_PROTOCOL=2`) via the own app, pymavlink or MAVROS. **Default link.**
    - Only 1 process can open `/dev/ttyAMA0`. The own app, StabX-lite, the obstacle script, precision landing and MAVROS all need it. Run `mavlink-router` on the Pi; each client connects over UDP.
  - AP_DDS: custom firmware ("MicroXRCE DDS" on custom.ardupilot.org), H7 FC only. ArduPilot docs: "Currently, ROS 2 Humble is the only version supported." Humble end of life: May 2027.
- Pi 5 OS: **Yocto Wrynose**, one kas config, 2 images. `companion-image` flies: `mavlink-router`, own C++ MAVLink app, GStreamer camera, systemd watchdog, no ROS. `companion-image-ros` adds ROS 2 Lyrical, MAVROS and `camera_ros`; MAVROS is one more UDP client of `mavlink-router`. Choice and rejected options (Ubuntu 26.04 included): section 10.
  - Humble in Docker only when an official AP_DDS tutorial is needed; on Yocto it needs Docker from meta-virtualization in the dev image.
- SITL on the PC stays Ubuntu 22.04 + Humble + Gazebo Harmonic: `ardupilot_gz` and `ardupilot_ros` require Humble (checked 2026-10-13).
  - PC Humble ↔ Pi Lyrical: ROS 2 does not support DDS between distros. Link PC ↔ Pi by MAVLink only; view Pi data with `foxglove_bridge` + Foxglove.

### FC UART budget (TBS Lucid H7, 7 UARTs)

| UART use | Protocol | Stage | Notes |
|---|---|---|---|
| ELRS RX | CRSF (23) | 1 | ELRS MAVLink mode (RC + telemetry on one link) needs ELRS ≥3.5.0 and TX Backpack ≥1.5.0, then `SERIALx_PROTOCOL=2`, `SERIALx_BAUD=460`, `RSSI_TYPE=5` on a DMA UART (`tools/docs/parts/RX.md`) |
| Analog VTX | SmartAudio (37) | 1 | Channel and power from the OSD menu or GCS |
| ESC telemetry (optional) | ESC Telemetry (16) | 1 | Temperatures and per-ESC current; RPM already comes over bidirectional DShot |
| GPS M10 (or RTK later) | GPS (5) | 2 | Compass on I2C |
| Optical flow + range sensor | MTF-02P: MAVLink (1), 115200, `MAV2_OPTIONS=2` | 2 | `SERIAL1` pads R1 T1 (V2 board); one unit does flow + range (`tools/docs/03A`, `tools/docs/14B`) |
| Pi 5 | MAVLink2 (2) or DDS (45) | 3 | 921600 baud or higher |
| LD-06 (optional) | Lidar360 (11) | 5 | Section 12 |
| Spare | — | — | |

6 of 7 used without ESC telemetry; all 7 with it.

UART map from the ArduPilot hwdef READMEs (checked 2026-10-13):
- Lucid H7 V1/V2 (`TBS_LUCID_H7`), 7 of 7: ELRS→`SERIAL6` (DMA), Pi→`SERIAL7` (DMA + RTS/CTS), GPS→`SERIAL2` (DMA), LD-06→`SERIAL3` (DMA), flow sensor→`SERIAL1`, SmartAudio→`SERIAL4`, ESC telemetry→`SERIAL8`.
- Lucid H7 V3 (`TBS_LUCID_H7V3`): `SERIAL1` not broken out, `SERIAL5` internal to the OSD chip, `SERIAL7` shares the SmartAudio pad. Only 6 usable: LD-06 and ESC telemetry cannot both fit. Drop ESC telemetry (optional; RPM comes over bidirectional DShot): V3 still fits the plan. V3 map: ELRS→`SERIAL4` (DMA), GPS→`SERIAL2` (DMA), Pi→`SERIAL6` (DMA; never `SERIAL7`, its TX is the SmartAudio pad; no RTS/CTS listed: drop to 460800 if the log shows lost packets), flow sensor→`SERIAL3` (DMA, on the DJI connector), SmartAudio→`SERIAL7`, ESC telemetry or LD-06→`SERIAL8`.
- BrotherHobby H743 (`BROTHERHOBBYH743`, stack fallback), 7 of 7: ELRS→`SERIAL2` (DMA), GPS→`SERIAL7` (DMA), Pi→`SERIAL3` (DMA, no RTS/CTS on any port: drop to 460800 if the log shows lost packets), LD-06→`SERIAL6` (DMA, on the DJI connector), flow sensor→`SERIAL4`, SmartAudio→`SERIAL8`, ESC telemetry→`SERIAL1`.
