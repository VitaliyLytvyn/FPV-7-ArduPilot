# FPV-7-ArduPilot

This is a study project. It builds a 7-inch quadcopter that runs ArduPilot and carries a Raspberry Pi 5. The goal is to learn ArduPilot, MAVLink, ROS 2 and OpenCV on a real drone. The build happens in stages, and each stage ends with a quad that flies safely. First comes the simulator on a PC, then a bench test without propellers, then flight.

Current stage: 1, flight tests. Only the material of stages 1 and 2 is published; stage 3 follows after it passes.

## The quad

Model names only. Sizes and the reasons for each pick are kept in a private file.

| Part | Pick |
|---|---|
| Frame | FT Systems KHARAK 7″ |
| Flight controller and ESC | TBS Lucid H7 with an AM32 4-in-1 ESC |
| Motors and propellers | Emax ECO II 2807 1300KV, HQProp 7x4x3 |
| Radio | RadioMaster TX15 transmitter, RP3 V2 receiver, ELRS 2.4 GHz |
| Video | RunCam Phoenix 2 SP camera, AKK FX2-Dominator transmitter, analog goggles |
| Battery | 6S2P Li-ion pack from Molicel P42A cells, on the top plate |
| Navigation | Matek M10Q-5883 GNSS with compass, MicoAir MTF-02P optical flow sensor |
| Companion computer | Raspberry Pi 5 under the bottom plate, with a downward camera and later an OAK-D Lite depth camera |

## Stages

| Stage | What it adds |
|---|---|
| 0 | The simulator (SITL) on the PC |
| 1 | A flying ArduPilot FPV quad |
| 2 | GNSS and optical flow |
| 3 | The Raspberry Pi and the downward camera |
| 4 | The depth camera and obstacle avoidance |
| 5 | Optional: lidar, RTK GNSS |

## Folders

Only the folders marked "yes" are published in this repository. The other folders stay on the owner's computer. Paths in the published files that start with `tools/`, `prices/`, `prints/` or `components/`, and `docs/03-PARTS.md`, point to these private files. The "section N" references in `docs/` point to the private technical docs in `tools/docs/`.

| Folder | What is inside | Published |
|---|---|---|
| `docs/` | The design: requirements (`01`) and architecture (`02`). The part choices (`03`) are private. | yes, without `03` |
| `docs/guides/` | Step-by-step guides: Mission Planner setup for stages 1 and 2 and flashing the flight controller. | yes |
| `fc-config/` | Files loaded into the flight controller: parameter files for stages 1 and 2 and a Lua script. | yes |
| `pages/` | Pages you open in a browser. Published: the 3D exploded views of stages 1 and 2. Private: assembly manuals, other 3D views, the solder map. | 3D exploded views only |
| `prices/` | Money: what was bought and what is left to buy. | no |
| `prints/` | 3D-print packs for a print studio: STL and STEP models, drawings, order text. | no |
| `components/` | Photos and maker manuals of the owned parts. | no |
| `tools/` | Scripts that build and check the pages, the drawings and the print models. `tools/docs/` holds the technical detail. | no |

Hidden folders (`.archive/`, `.my-pilot/`, `.claude/`) hold old versions, design-run records and assistant settings. Git does not track them.

## Opening a page

Open a page in a web browser. `pages/stage1_exploded_3d.html` and `pages/stage2_exploded_3d.html` show the quad of each stage in 3D. Each page needs the `.js` files beside it in `pages/`.
