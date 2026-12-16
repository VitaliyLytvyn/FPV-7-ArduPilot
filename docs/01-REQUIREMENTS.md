# 1. Goal and requirements

Paths are relative to the project root `my-fpv-7/`. Cross-references like "section 3" are listed in `tools/docs/README.md` (Doc map).


Educational quad to learn ArduPilot, MAVLink, ROS 2, OpenCV. Order: SITL (simulator on PC) → bench without props → flight.

Built in stages (section 14): fly-ready ArduPilot FPV quad first, then GNSS + optical flow, then the Pi, then the depth camera. Owned gear: RadioMaster TX15 (ELRS), Skyzone Cobra X V4 analog goggles.

Fixed requirements:
- 7" frame, sold in Ukraine.
- Battery on the **top** plate.
- Raspberry Pi 5 8GB **under the bottom plate**, in an open printed tray (section 4, choice in section 10).
- Landing legs of correct height (section 5).
- **GNSS for self-navigation study**: one receiver. M10 GPS+compass, final pick (user, 2026-11-05); an RTK unit may replace it later (section 11 has the M10 vs RTK distinctions).
- **Optical obstacle avoidance**: forward stereo depth camera (OAK-D Lite) → Pi → ArduPilot proximity (section 12).
- **GNSS-denied navigation**: downward optical flow + rangefinder at low height, downward global-shutter camera for StabX-lite and precision landing. Full VIO (visual-inertial odometry) is optional.
- **StabX-lite**: DIY GPS-free optical position hold, heading hold and return home with the down camera (section 13).
- The drone must fly safely in Stabilize/AltHold with the Pi, GNSS and depth camera all dead.
