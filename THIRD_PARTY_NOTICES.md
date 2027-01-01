# Third-party notices

Alpha Centauri is © 2026 Eliezer Davidson, under the [MIT licence](LICENSE). This page lists what comes
from someone else: where it is from, its licence, and whether it is in this repository at all.

| | In this repository? | Licence |
|---|---|---|
| [1. Code and values from DingoQuadruped](#1-code-and-values-from-dingoquadruped) | **Yes**, in the six files listed | MIT, © 2020 Stanford Student Robotics |
| [2. Numbers from published sources](#2-numbers-from-published-sources) | The numbers only | no file is copied |
| [3. An optional servo model](#3-an-optional-servo-model) | No | its maker's |
| [4. Python packages](#4-python-packages) | No, `pip` installs them | listed below |

Everything else was written or drawn for this project.

---

## 1. Code and values from DingoQuadruped

The leg geometry, the leg's inverse kinematics (working out joint angles from a foot position) and the
shape of the foot lift come from
[MonashRobotics/DingoQuadruped](https://github.com/MonashRobotics/DingoQuadruped). Its licence file,
`dingo_ws/src/LICENSE`, is the MIT licence and reads **Copyright (c) 2020 Stanford Student Robotics**.
The full text is in [`licenses/DingoQuadruped-MIT.txt`](licenses/DingoQuadruped-MIT.txt). If you copy
any of these files, keep that text with them.

| File here | What comes from Dingo | Dingo's file |
|---|---|---|
| `cad/alpha_centauri/sim/dingo_ik.py` | The inverse kinematics, ported function by function. Its three differences are marked in the file. | `Kinematics.py`, `util.py` |
| `cad/alpha_centauri/sim/crawl_gait.py` | The triangular foot-lift profile, `tri()`, and the idea of moving the body by moving the planted feet. The crawl sequence is new. | `SwingLegController.py`, `Gaits.py`, `StanceController.py` |
| `cad/alpha_centauri/interface_constants.py` | Link lengths and hip angle (`L1`, `L2`, `L3`, `phi`), the 49.60 and 14.30 mm hip offsets, the `DINGO_*` reference stance and `DONOR_Z_CLEARANCE` | `Config.py`, `dingo.urdf` |
| `cad/alpha_centauri/sim/mjcf_export.py` | The joint armature, 0.0194 kg·m² (the motor rotor's inertia, felt through the gears) | `Config.py` |
| `cad/alpha_centauri/sim/crawl_sim.py` | The 100 Hz control rate | `Config.py` |
| `cad/telescopebot/analysis/door_seq.py` | Hip spacing and lower-leg length | `Config.py` |

Dingo's Python files are in `dingo_ws/src/dingo_control/src/dingo_control/`, and `dingo.urdf` is in
`dingo_ws/src/dingo_description/urdf/`.

Alpha Centauri departs from Dingo in one deliberate way: the knee is driven directly, where Dingo
drives it through a four-bar linkage from the hip.

## 2. Numbers from published sources

The code uses measurements from other people's drawings, data sheets and tests. Only the numbers are
here. No drawing, data sheet or CAD file is included.

| What | Source |
|---|---|
| The 25 kg·cm servo limit that the torque results are compared with | [Robonine's bench test of the FEETECH STS3250](https://robonine.com/feetech-sts3250-smart-actuator-evaluation-of-accuracy-torque-and-backlash/): 25 kg·cm sustained, 48 kg·cm peak, 0.43° of backlash |
| FEETECH STS3250 servo: size, mass, rated and stall torque | Its data sheet |
| Waveshare ST3215 (FEETECH STS3215) servo | The vendor model in the [SO-ARM100](https://github.com/TheRobotStudio/SO-ARM100) project, and the one in section 3 |
| FEETECH FS5103R servo | FEETECH's FS5103B drawing, published by Pololu, checked against Adafruit product 154 |
| FEETECH SCS15 servo | FEETECH's SCS15-C022 specification |
| DSSERVO DS5160 servo | Its data sheet and drawing |
| TowerPro MG996R servo | TowerPro/Handsontec drawing. **Hole pattern: three community CAD models whose authors are not recorded** |
| TowerPro MG90S servo | TowerPro/Electronicos Caldas drawing. **Hole spacing and shaft position: a community CAD model whose author is not recorded** |
| NVIDIA Jetson Orin Nano and Jetson Nano boards | NVIDIA's SP-11324-001 specification and P3449 drawing |
| Intel RealSense D435 and D455 cameras | Intel's drawings MD0600012 and MD0665201, and the D400 data sheet |
| 40 mm fan | ARCTIC's mounting-hole drawing |
| LM2596 power converter | Handsontec's drawing |
| Bambu Lab A1 mini print area | Bambu Lab's wiki and shop |
| SO-ARM101 arm mass, in the door study | The SO-ARM100 project |

Most of these are in `cad/telescopebot/hardware_constants.py`, which gives the source and a confidence
level for each group. The two entries in bold are the only sources here that cannot be named.

## 3. An optional servo model

`cad/alpha_centauri/marks.py` shows a servo on its interactive pages if the maker's own CAD model is at
`cad/vendor/waveshare_feetech_st3215_servo.step`. The file is not included, because its terms for
passing it on are not clear. It came from the [step.parts](https://step.parts) catalogue. Nothing else
needs it, and without it the page simply leaves the servo out. The pictures in this repository that used
to show it were redrawn without it, or left out.

## 4. Python packages

None of these is in the repository. `pip` installs them, in the exact versions listed in
[`requirements-cad.txt`](requirements-cad.txt) and [`requirements-sim.txt`](requirements-sim.txt). The
licences below were read from the packages themselves: the Windows versions, and the Linux versions of
those that contain compiled code.

### Copyleft parts

A copyleft licence sets conditions when you pass the software on. **One part is under the GPL, and
nothing is under the AGPL.**

| Package | Part | Licence |
|---|---|---|
| `imageio-ffmpeg` (simulation) | The FFmpeg program it ships with. `crawl_sim.py` runs it as a separate program to save videos. | **GPL-3.0-or-later** |
| `nanocct` (CAD) | OCCT, the geometry engine under build123d | LGPL-2.1 with the OCCT exception |
| `nanocct` (CAD) | FreeImage | FreeImage Public License |
| `shapely` (CAD) | GEOS | LGPL-2.1 |
| `lxml` (CAD) | iconv | LGPL-2.1 |
| `scipy` (CAD), `numpy` 2.3.5 (simulation), in their Linux versions only | libquadmath | LGPL-2.1-or-later |
| `certifi` (CAD) | The whole package | MPL-2.0 |
| `mujoco` (simulation) | Eigen | MPL-2.0 |
| `mujoco` (simulation) | A parser generated by Bison | GPL-3.0 with the Bison exception, which allows use under other licences |
| `numpy` (both), `scipy` (CAD) | GCC's runtime libraries | GPL-3.0 with the GCC runtime exception, which allows use under other licences |

This matters if you pass on the installed packages themselves, for example in a bundle for a computer
without internet access. Their licences then apply to that bundle.

### CAD environment

| Licence | Packages |
|---|---|
| Apache-2.0 | anytree, asttokens, bd-materials, build123d, nanocct (its own code), ocp-gordon, ocpsvg, requests, threejs-materials, tzdata |
| MIT | charset-normalizer, dataclasses-json, deprecated, executing, ezdxf, fonttools, jedi, marshmallow, mypy-extensions, parso, platformdirs, pure-eval, pygltflib, pyparsing, rtree, stack-data, svgelements, svgpathtools, svgwrite, trianglesolver, trimesh, typing-inspect, urllib3, wcwidth |
| BSD | colorama (Windows only), contourpy, cycler, idna, ipython, ipython-pygments-lexers, kiwisolver, lib3mf, lxml, matplotlib-inline, networkx, numpy, prompt-toolkit, psutil, pygments, python-dateutil, scipy, shapely, traitlets, webcolors, wrapt |
| PSF | matplotlib, typing-extensions |
| MIT-CMU | pillow |
| MPL-2.0 | certifi |
| Apache-2.0 or BSD-2-Clause | packaging |
| Only on Linux or macOS | pexpect and ptyprocess (ISC); py-lib3mf (Apache-2.0), on ARM Linux in place of lib3mf |

### Simulation environment

| Licence | Packages |
|---|---|
| Apache-2.0 | mujoco, mujoco-core, mujoco-studio, mujoco-studio-wasm, tzdata |
| MIT | fonttools, glfw, pyparsing |
| BSD | contourpy, cycler, imageio, imageio-ffmpeg (its own code), kiwisolver, numpy, psutil, pyopengl, python-dateutil, websockets |
| PSF | matplotlib |
| MIT-CMU | pillow |
| Apache-2.0 or BSD-2-Clause | packaging |
