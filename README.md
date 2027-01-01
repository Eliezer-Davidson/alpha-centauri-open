# Alpha Centauri

**A robot designed, checked and simulated entirely in code.** It has four legs and a telescoping torso,
and there is no CAD program behind it. Every part is a Python script, the physics model is generated
from those same parts, and 181 automatic checks stop a build that goes wrong.

Design and code by [Eliezer Davidson](https://github.com/Eliezer-Davidson), working with an AI coding
assistant ([how that works](#built-with-ai-checked-by-measurement)).

> **Simulation only. Nothing has been printed, nothing has been assembled, no motor has turned.**
> The robot on this page exists as parametric CAD and as a MuJoCo model generated from that CAD.
> Every result here is measured off the geometry or off a simulation, and says which.

<p align="center">
  <img src="docs/media/crawl_walk.gif" width="600" alt="MuJoCo: the statically stable crawl at the WALK rail station, one cycle of three, sped up">
</p>

*Simulation in MuJoCo (a physics simulator), WALK station: one crawl cycle of three, sped up. The blocky
look is the model. Its shapes are simple boxes and cylinders, but the masses and inertias behind them
are measured off the CAD solids for the printed parts, with the servos, battery packs, arms and compute
stack entered as nominal masses.*

[Method](#built-with-ai-checked-by-measurement) · [Results](#results) · [Architecture](#architecture) ·
[Engineering highlights](#engineering-highlights) · [Status](#status) · [Quick start](#quick-start) ·
[Build order](BUILD.md) · [Evidence index](docs/EVIDENCE.md)

| at a glance | |
|---|---|
| code | **14 923** lines of Python in **35** scripts |
| checks | **181** `assert` statements. If one fails, its script stops with an error |
| simulation | WALK crawl of **145.0 mm** in 3 cycles: **0 falls**, never on fewer than three feet, **15.0 mm** minimum support margin |
| repeatable | The same model gives the same results to the last printed digit on Linux and on Windows ([how that was tested](docs/EVIDENCE.md#reproduction-what-matches-what-moves-and-why)) |
| model | **4.9734 kg**. The mass, balance point and inertia of the printed parts are measured off 20 CAD files. Servos, packs, arms and compute stack, about half the total, are nominal masses. Some drawn parts are [not in it yet](#status) |
| hardware | **none.** Nothing printed, nothing assembled, no motor has turned |
| run it | [Quick start](#quick-start): two Python environments, then `./smoke_test.sh`, which builds one part and runs all its checks in about a minute |

---

## What it is

A four-legged robot whose waist carries a rail. Slide the torso back and it is a walking machine. Slide
it forward and it is a workbench that reaches. It is designed to be fully 3D-printed.

The parts, the assembly, the analyses, the simulation model and the crawl are all code. The parts are
written with [build123d](https://github.com/gumyr/build123d), a Python library for CAD, and saved as
STEP files, the standard exchange format for CAD.

The simulation model is **generated from the CAD**, not typed by hand. `sim/mjcf_export.py` reads 20
STEP files, takes mass and inertia off the geometry, and saves the constants it used together with a
fingerprint (a hash) of each file. The simulator compares those constants with the current ones and
warns if one has changed. To be precise about which half is generated: the collision and visual shapes
are primitives sized from the same `interface_constants.py`, while the **mass, centre of mass and inertia
of the printed parts are measured off their STEP solids**. So that part of the dynamics, not the artwork,
comes from the CAD. What is *not* measured off a solid is entered as a nominal box or point mass and
listed in the provenance file: the servos (74.5 g each), the two battery packs (300 g each), the arms
(two 250 g halves), the compute stack (215 g) and a 271.4 g torso remainder. That is 2 480.4 g, about half
of the 4.9734 kg. Some parts that are drawn are not in the model yet: see [Status](#status).

<p align="center">
  <img src="docs/media/hero_mk1_mk2.png" width="900" alt="Mk1 and Mk2 at the WORK station: two CAD renders side by side, chest raised on the waist rail, with the 590.3 x 414.4 x 692.0 mm envelope captioned on the canvas">
</p>

*CAD renders of the two variants at the WORK station, chest raised. Mk1 (servo-rich) is on the left, Mk2
(servo-cheap) on the right, in the same 590.3 × 414.4 × 692.0 mm envelope. Servos are not drawn. Renders,
not photographs.*

Two official variants share every structural part:

|  | **Mk1: servo-rich** | **Mk2: servo-cheap** |
|---|---|---|
| chest lift | T8 lead screws + 1 servo, belted | ratchet racks + sprung pawls, arm-driven |
| waist slide | pinion + 1 servo | two-way detent + release lever, arm-driven |
| chest yaw | 1 servo on the slew | indexed ring + pull pin, arm-driven |
| servos | 15 | 12 |
| verticals | 4: 2 rods + 2 screws on the corners | 6: 4 corner rods + 2 centreline racks |

Only the drive modules and the vertical count differ, and each drive bolts to a pattern the other build
also carries. So one machine converts to the other without reprinting structure
(`cad/alpha_centauri/marks.py:10-16`).

The "arm-driven" mechanisms of Mk2 were sized against an early arm study that is not part of this copy.
No arm is designed here: see [Status](#status).

---

## Built with AI, checked by measurement

The code was written with an AI coding assistant, Claude. Every commit in the
[original repository](https://github.com/Eliezer-Davidson/alpha-centauri) names it as co-author. The
design decisions are Eliezer Davidson's, and the code and notes mark many of them where they were made:
the sliding waist rail (`cad/alpha_centauri/balance.py`), the bolt-on hip pods
(`cad/alpha_centauri/chassis.py`) and the return of the guide rods (`cad/alpha_centauri/marks.py`) are
three.

The working rule comes from the project's [research notes](edu/CENTAUR-RESEARCH.md): *AI as a code
generator writing build123d, never a geometry generator*. So nothing here is a generated mesh. Each part
is a script that a person can read, change and run again.

Generated code can look right and still be wrong. So the project trusts measurements instead:

- **Parts are measured after they are built.** [`partcheck.py`](edu/tools/partcheck.py) reports the mass,
  centre of mass, wall thickness, contact with the print bed and unsupported overhang of the chassis,
  leg, foot, hip, joint, spine and dock parts. It reports and warns, but stops nothing by itself.
- **A failed check stops the script.** There are 181 of them, on fit, clearance, size, printability and
  the simulation's own geometry.
- **Anything that moves is swept through its motion.** A calf once sat 1.62 cm³ inside a thigh and
  passed every single-part check. Now each build bends the knee through eight angles and checks every
  one.
- **A shared dimension lives in one file.** Every script imports it from
  [`interface_constants.py`](cad/alpha_centauri/interface_constants.py), which also says whether the
  number was verified, derived, decided or is still only nominal.
- **The simulation model comes from the parts themselves.** The export records the constants and the CAD
  files it used, and the simulator warns when one of those constants has changed since.
- **A mismatch is explained, not rounded away.** When this copy was made, 192 of the 370 saved
  simulation values came out slightly different. The cause was 4.4 g: six small chassis keys had been
  added to the model after the results were saved. Without them, all 370 values match exactly
  ([the full account](docs/EVIDENCE.md#reproduction-what-matches-what-moves-and-why)).

---

## Results

Every figure in this section is drawn by `cad/alpha_centauri/sim/crawl_sim.py`. The animation at the top
is cut by hand from the video that the same run writes. One image on this page is **not** redrawn by any
code here: the Mk1/Mk2 picture, which is two renders placed side by side.

Rebuilding the parts, exporting the model and running the crawl again gives the saved headline numbers
exactly: the minimum three-foot support margin and the time on fewer than three feet, for all four runs.
Some smaller values move slightly, for the reason above. The saved results are in
[`docs/evidence/sim_results.json`](docs/evidence/sim_results.json), and
[docs/EVIDENCE.md](docs/EVIDENCE.md) lists every difference. The simulation takes about half a minute on
a laptop that is plugged in.

### 1. The crawl works at the WALK station

| | |
|---|---:|
| distance covered | **145.0 mm** of a 150 mm script |
| cycles / falls | 3 / **0** |
| min three-foot support margin | **15.0 mm** |
| time on fewer than three feet | **0.0 s (0.0 %)** |
| IK↔FK closed-loop grid error | 1.67 × 10⁻⁹ m |

The crawl lifts one foot at a time. The support margin is how far the robot's centre of mass (CoM) stays
inside the triangle formed by the other three feet. The last row compares the joint angles worked out
from a foot position (inverse kinematics, IK) with the foot position those angles give in the simulator
(forward kinematics, FK).

![CoM path and support margin](docs/media/com_support_walk.png)

*Left, the CoM path over the three-foot support triangles of the WALK crawl. Right, the support margin
against time. Drawn by `crawl_sim.py` from the saved run.*

<details>
<summary><b>Eight mid-phase frames of cycle 2 of 3 at the WALK station</b></summary>

![crawl contact sheet](docs/media/crawl_walk_contactsheet.png)

*Eight mid-phase frames of cycle 2 of 3: the shifts, the four swings and the end pause, as rendered by
MuJoCo, each titled with its time and phase. The support triangles and the CoM path are drawn in the
figure above this one, not on these frames.*

</details>

Evidence: [`docs/evidence/sim_results.json`](docs/evidence/sim_results.json) →
`runs.walk_chest.crawl`.

### 2. The torque budget

![peak torque vs the measured servo limit](docs/media/torque_vs_limit.png)

*Peak joint torque at the static stand and over the WALK crawl, against the 2.4517 N·m servo limit.
Drawn by `crawl_sim.py` from the saved run.*

Peak joint torque over the WALK crawl is **1.41 N·m, which is 57 % of the 2.4517 N·m (25 kg·cm)** that
the FEETECH STS3250 servo held in
[Robonine's bench test](https://robonine.com/feetech-sts3250-smart-actuator-evaluation-of-accuracy-torque-and-backlash/),
with no joint saturated. The 50 kg·cm data-sheet peak is never used as a limit in the chassis, leg or
crawl analysis: a stall rating is not a duty rating. The limit is one constant, at
`cad/alpha_centauri/hand_load.py:47`, and the whole crawl and hand-load chain divides by it.

**The servo is not chosen yet.** The [servo plan](edu/REPLAN-2026-08-28.md#4-servos) uses the cheaper
ST3215 if a bench test shows that it holds, and expects about 15 kg·cm from it. Against that limit the
same 1.41 N·m is about 96 %, which leaves almost no headroom.

The servo's stiffness in the simulation, `kp`, is an assumption rather than a measurement, so it is
swept. At kp 280 instead of the assumed 60, all four knees touch the torque limit for 0.1–0.2 % of the
crawl while the margins barely move (WALK 16.6 mm, WORK 2.4 mm). The results file records this as
`saturated_joints_frac`. What does *not* hold still is WORK's time off three feet: **16.9 % at kp 60
against 4.5 % at kp 280**, a 3.7× move. Reporting the number that moves beside the one that does not is
the only version of this sweep worth publishing.

**One caveat on that sweep.** The kp-280 runs are 2 cycles. The WORK baseline is also 2 cycles, so the
WORK pair is a controlled comparison. The WALK baseline is 3 cycles, so the WALK pair changes stiffness
*and* run length together, and part of 15.0 → 16.6 mm is the shorter run. The confound is recorded at
`cad/alpha_centauri/sim/crawl_sim.py:697` and in [docs/EVIDENCE.md](docs/EVIDENCE.md).

### 3. The WORK station fails exactly as the layout predicted

![WORK failure strip](docs/media/work_failure_strip.png)

*The WORK station at its worst margin, beside both stations' margin traces. Drawn by `crawl_sim.py`
from the saved run.*

| | WALK | WORK |
|---|---:|---:|
| min three-foot margin | 15.0 mm | **2.2 mm** |
| time on fewer than three feet | 0.0 s (0.0 %) | **3.9 s (16.9 %)** |
| peak crawl torque | 1.41 N·m (57 %) | **2.00 N·m (81 %)** |
| saturated joints | none | none |

On two feet there is no support triangle at all, so those samples are left out of the minimum and
reported separately rather than hidden. Recovering WALK's margin at WORK would take a **45.2 mm**
sideways CoM shift, which costs **263.98 mm of leg extension = 98.4 % of reach**, past the 260.09 mm
guard. The legs cannot buy back what the forward CoM spends. So the crawl is allowed only at WALK, and
the sliding waist rail is a *mode switch*, not a convenience.

### 4. The compute placement was settled by an A/B test, not an argument

![brain placement A/B](docs/media/brain_ab.png)

*Standing CoM by station and compute placement, and the crawl margin each placement gives. Drawn by
`crawl_sim.py` from the saved runs.*

Where the phone and compute stack sits was decided by exporting it as a model variant and measuring.
Moving it to the rear drops standing CoM x by **8 mm at WALK** (−11.5 → −19.6) and **14 mm at WORK**
(+35.2 → +21.5). That lifts the WORK crawl margin from **2.2 mm to 9.4 mm** and costs 4.3 mm of WALK
margin (15.0 → 10.7 mm). One component changed, and both variants ran the same script.

---

## Architecture

```mermaid
flowchart TD
    IC["interface_constants.py<br/>single source of truth<br/>for every shared dimension"]

    subgraph CADLANE["CAD environment -- build123d"]
        PARTS["part modules<br/>chassis - hip_module - thigh - calf - foot<br/>waist_rail - spine_lock - dock - joint_parts<br/>a failed assert stops the script"]
        GATE["edu/tools/partcheck.py, for all but waist_rail<br/>mass - CoM - solids - watertight - winding<br/>min wall - bed contact - support in PRINT pose"]
        ASM["assembly.py / assembly_centaur.py"]
        PAGES["marks.py - build_report.py<br/>interactive pose pages"]
        STEP["STEP + STL + 3MF"]
        MJ["sim/mjcf_export.py<br/>mass + inertia read off the solids"]
    end

    subgraph SIMLANE["simulation environment -- MuJoCo"]
        SIM["sim/crawl_sim.py"]
        RES["results.json + figures"]
    end

    PROV["provenance.json<br/>20 STEP hashes + every constant used"]
    XML["4 MuJoCo models<br/>WALK / WORK x brain-chest / brain-aft"]

    IC --> PARTS
    PARTS --> GATE
    PARTS --> STEP
    GATE -->|"measured report"| PARTS
    STEP --> ASM --> PAGES
    STEP --> MJ
    IC --> MJ
    MJ --> PROV
    MJ --> XML
    XML --> SIM
    PROV -->|"warns if a constant changed"| SIM
    SIM --> RES
```

![hip and leg chain against a chassis half](docs/media/hip_leg_chain.png)

*The leg chain (chassis half, hip module, thigh, calf): 270.5 × 271.0 × 271.7 mm, 647.23 cm³, as measured
on the render's own canvas ([`docs/evidence/hip_leg_chain_hero.png`](docs/evidence/hip_leg_chain_hero.png)).
The link lengths and the IK come from the MIT-licensed
[DingoQuadruped](THIRD_PARTY_NOTICES.md#1-code-and-values-from-dingoquadruped) project, with one
deliberate departure: the knee is driven directly instead of through the donor's hip-mounted four-bar.*

**Why the model is generated.** A hand-typed model is a second copy of the design, and a second copy
drifts. The exporter instead measures the printed parts' STEP solids, so the model's total mass is an
output, not an input. It lands at **4.9734 kg** against a parts ledger of about **4.505 kg**, and the
**+468 g** delta is computed and recorded, with its cause named, rather than quietly reconciled. All
three numbers, the 20 STEP hashes and every constant the export used are in
[`docs/evidence/provenance.json`](docs/evidence/provenance.json).

**Why the two environments never mix.** build123d and MuJoCo need different versions of numpy. The seam
is files on disk: STEP in, a MuJoCo model and a provenance file out. So neither side can import the
other's packages by accident.

**Why the provenance snapshot exists.** `crawl_sim.py` treats the snapshot as the authority for the
model it came with, and warns if the live constants have moved since the export. Without it, a
simulation result silently becomes a claim about a robot that no longer exists. Two limits: it compares
constants, not shapes, and the 20 STEP fingerprints are only a record. They change on every rebuild,
because a STEP file stores the time it was written.

---

## Engineering highlights

**A 500 mm robot on a 180 mm bed.** The chassis is split into four quarters with keyed splices, and the
bed gate *still* refused the outer quarter, because the abduction pods pushed it to 208.3 mm in Y, and no
orientation or diagonal saves that. The fix was to make the pods bolt on. Every chassis part now passes
on a **measured** bounding box in its print pose: inner quarter 125.0 × 160.0 × 72.0 mm at 180.2 g / 3.4 %
support, outer quarter the same envelope at 229.4 g / 3.0 %, splice key 11.6 × 11.7 × 5.7 mm (its
print-pose box; the render below lists the same key as 5.7 × 11.7 × 11.6), abduction pod
72.0 × 34.2 × 70.0 mm at 43.9 g.

![bolt-on abduction pods](docs/media/chassis_pod_bolted.png)

*The outer quarter with both pods attached (orange): the 125 × 208.3 × 72 mm envelope that fits the
180 mm bed in no orientation when printed as one piece. The pods now bolt on, and each part passes the
bed gate on its own measured box.*

![keyed splice at x = 125](docs/media/chassis_splice_key.png)

*The splice at x = 125, exploded: post bolt bores, head and nut slots, and loose 5.7 × 11.7 × 11.6 mm
registration keys. The bolts clamp; the keys locate.*

**Splitting a 288 mm ratchet rack without changing what the pawl feels.** No orientation fits 288 mm on a
180 mm bed. The rack is split 12 + 12 teeth at the tooth-12 root plane, and the gates assert **parity
against a monolithic reference part**: the pawl fully seated on teeth 5, 11, 12 and 18 gives 0.000 mm³ of
overlap on both the assembled and the monolithic rack, and a 49-pose deflected sweep and a 21 × 49-pose
release sweep across the seam both come back 0.0000 mm³. The seam adds nothing and removes nothing the
pawl can feel, so the full **250 mm stroke** survives where the diagonal fallback would have cost about
50 mm. One thing those sweeps do not test: in the shipped geometry the pawl's leaf spring is fused to its
carrier and cannot deflect, so every "deflected" pose is a rigid translation of the whole pawl (see
[Status](#status)).

![spine rack seam, pawl engaged](docs/media/spine_rack_seam_engaged.png)

*The pawl engaged on tooth 12, the first tooth above the 12 + 12 seam.*

**Grade printability in the pose the part actually prints in.** The waist carriage read **24.1 %
support** until it was graded in its real print pose. Flipped, it reads **0.5 %**, with bed contact going
from 4 000 to 24 511 mm² (`cad/alpha_centauri/build_report.py:209-211`). The checker also leaves out
first-layer facets: on the chassis alone, counting them turned a real 4.8 % support requirement into a
meaningless 23.4 % (`edu/tools/partcheck.py`, "THE FIRST-LAYER TRAP").

**Anything that moves gets a permanent swept-interference check.** Single-part checks are blind to
assembly: a calf once sat **1.62 cm³** inside a thigh and passed everything else
(`cad/alpha_centauri/calf.py:158`). The foot is now swept 0–54.4° across 8 azimuths. That angle is itself
computed, not chosen (37.94° of swing + 11.48° of contact patch + 5° of margin), and the sweep reports
**2.71 mm** minimum TPU-to-PETG ground clearance at 55° of tilt, so only the rubber-like TPU ever touches
down.

The stowage study records **0.0 mm³** swept interference in the free case and **1856.1 mm³** in the full
case in [`docs/evidence/stowage_summary.json`](docs/evidence/stowage_summary.json), **and the 1856.1 no
longer reproduces.** Rebuilding the whole chain and running the study again returns **0.0 mm³ in both
cases**, while the other 13 fields in that file come back identical. The probe intersects only the chassis
halves and the rail rack, so one of those two has moved since the study was recorded, and neither old
solid was kept. The evidence file is left exactly as it was recorded and the discrepancy is written down
instead, here and in [docs/EVIDENCE.md](docs/EVIDENCE.md). Note also what that probe does *not* cover: the
dovetail ways are not in its obstacle set, so the 1.00 mm vertical-to-way overlap listed under
[Status](#status) is computed by `way_clash()`, not found by the sweep.

![foot section: bead seated in the dome groove](docs/media/foot_split_section.png)

*Axial section of the assembled foot: the 0.8 mm TPU bead seated in the PETG dome groove.*

The foot itself is two parts, an 8.9 cm³ PETG core and a 3.6 cm³ TPU tread. They are held together by a
0.8 mm bead that snaps into a dome groove and develops **10.4 mm³** of solid interference against a 1.0 mm
pull-off, then bonded with a flexible adhesive. Snap *plus* adhesive, never adhesive alone. 12.8 g per
foot, 51.4 g for four.

**`L1` is a diagonal: do not use it as a lateral offset.** The donor's `L1 = 51.62024721 mm` is the
hypotenuse of a link that goes 49.60 mm **outboard and** 14.30 mm **up** at the same time. Using the
hypotenuse as a lateral offset drew the robot 14.3 mm too tall and overstated the track by 4.04 mm. Both
primitives and the derived value now live in one file with the trap written beside them
(`cad/alpha_centauri/interface_constants.py:55-84`), because a shared dimension assumed in two places is a
latent bug.

**An eight-part charging dock that passes its checks.** Funnel, two-piece column, base, tag mast, contact
probe, and a sprung pack sled and latch, all inside a 180 mm cube on measured bounding boxes: largest part
178.0 × 100.0 × 8.0 mm, heaviest 141.9 g, worst support fraction 5.4 %. The gates cover fit and the sled and
latch motions. Docking yaw error and leg swing during the back-in are not swept, and no power connector or
charge electronics are drawn (`cad/alpha_centauri/dock.py`, "Yaw error was not swept").

![robot docked](docs/media/dock_robot_docked.png)

*The robot docked at the WALK stance. Orange is the dock and the contact probe.*

---

## Status

**Works**
- 14 923 lines of Python in 35 scripts, with 181 `assert` statements, 167 of them in
  `cad/alpha_centauri/`.
- Every chassis, leg, foot, rail, spine and dock part passes its checks on **measured** geometry. That
  means the checks as written, which is not the same as the part being right: the known defects they do
  not catch are under "Does not". `spine_lock.py` and `foot.py` print `ALL GATES GREEN`; `dock.py` prints
  `ALL GATES PASS`.
- **Two lines print `FAIL` inside that green run, and that is expected.** `partcheck`'s watertight probe
  cannot pass a sphere, because the pole fan leaves zero-length edges. So both foot solids print
  `FAIL watertight`, `foot.py` proves closure independently (`assert_closed`, `foot.py:537` and `:748`) and
  the run still ends `ALL GATES GREEN` with exit 0. Nothing is swept up; the word `FAIL` simply costs
  more than it should here, and that is the next thing to fix in `partcheck`.
- A passing build also prints **eight `WARN` lines**, for thin walls or little contact with the print bed.
  They stop nothing, and each is worth a look before printing. [BUILD.md](BUILD.md#stage-1-the-parts)
  lists them.
- The statically stable crawl at WALK is simulated and can be reproduced from a clean checkout.
- Measured off the assembly: 199.0 mm ride height, a 500 × 279.2 mm foot footprint, legs at 249.30 mm
  extension = 93.0 % of a 268.14 mm reach.

**Does not**
- **Nothing has been printed. Nothing has been assembled. No motor has turned.** There is no hardware
  result of any kind in this repository, and the crawl exists only in MuJoCo.
- There is **no unit-test suite**. The checks inside the scripts *are* the tests.
- Standing height is **671 mm** extended against an **850 mm** target, 179 mm short, and `assembly.py`
  prints the shortfall rather than moving the target.
- Every part with a servo pocket (the abduction pod, the thigh and the hip module) is **PRINT-BLOCKED** on
  one caliper measurement: servo height 35.00 vs 37.80 mm. Each is parametric and checked at both values,
  and each module says so at the end of its run (`chassis.py`, `thigh.py:282`, `hip_module.py:566`). None
  is printable until the real number is known.
- **The thigh has a known defect.** Its upper cover-bolt pair is cut in air, at z = 149.40 against a part
  top of 146.00. So the cover is held only at its lower pair, and no in-envelope relocation exists.
  `thigh.py:285` prints this as `KNOWN DEFECT`; the fix is deferred to the hip-pitch-cavity rework.
- **The spine pawl's leaf spring cannot bend.** In the shipped geometry the leaf is fused to its carrier
  over its whole 40 mm length, so the seam-parity sweeps above translate the pawl rigidly rather than
  flexing it. The carrier needs a relief pocket behind the leaf before the ratchet can work
  (`spine_lock.py` docstring, "FOLLOWUPS").
- **The chest verticals are not stowed.** As drawn they stand **250 mm proud** of the closed chest.
  `extension_stowage.py` measures a **1.00 mm interference** between a vertical and the dovetail ways over
  a 12 mm z band, which costs a 2 mm inboard shift of the verticals and the chest tower bores.
  (`way_clearance_mm: -1.0` in
  [`docs/evidence/stowage_summary.json`](docs/evidence/stowage_summary.json) is an overlap, not a margin.)
  Trimming the 37 mm of dead rod and running them into the body then still leaves **77 mm** of overhang, so
  the study's own recommendation buys it back with **+77 mm of permanent waist height**
  (`waist_growth_needed: 77.0`), a cost the closed pose pays whether the chest is up or down. Neither the
  2 mm shift nor the taller waist is drawn in the shipped geometry.
- **The arms and head are not designed.** There is no arm or head part anywhere in `cad/alpha_centauri/`.
  The simulation carries the arms as **two nominal 250 g boxes** and leaves the head out
  (`sim/SIM-NOTES.md`, "What sim CANNOT see").
- **The simulated robot is lighter than the drawn one.** The model leaves out the hip modules and their
  adapters, the feet, the spine pawl, the second spine rack of Mk2 and the four guide rods. Together they
  come to about **0.83 kg** on top of its 4.97 kg, of which 0.54 kg is the rods, taken as solid steel.
  Every simulation result on this page is for the lighter robot.
- The WORK station cannot crawl, and is not meant to (see Results 3).

**Next**
Measure the servo with a caliper, clear the print-blocked parts, print the first plate.

---

## Quick start

You need Python 3.12 and bash. On Windows, use Git Bash. There are two environments, one for CAD and one
for the simulation.

```bash
# Linux
python3.12 -m venv edu/.cadenv && edu/.cadenv/bin/pip install -r requirements-cad.txt
python3.12 -m venv .venv       && .venv/bin/pip install -r requirements-sim.txt

# Windows, in Git Bash
py -3.12 -m venv edu/.cadenv && edu/.cadenv/Scripts/pip install -r requirements-cad.txt
py -3.12 -m venv .venv       && .venv/Scripts/pip install -r requirements-sim.txt
```

Then build one part and run all its checks. It takes about a minute and ends with `ALL GATES GREEN`:

```bash
./smoke_test.sh
```

[BUILD.md](BUILD.md) has the rest: every part, the assemblies and the simulation in one block, which takes
about seven minutes. The order matters, and that page says what goes wrong when it is not followed. It also
covers the simulation's graphics settings on Linux, and setting up a computer without internet access.

The build also writes interactive HTML pages to `cad/alpha_centauri/output/`, with pose sliders: drag the
chest up and down, slide the waist between WALK and WORK, or drag single parts. Generated files are
deliberately **not** committed. The design is the Python, and [`docs/evidence/`](docs/evidence/) is the
selected proof set.

---

## The rules this project runs on

Each of these was paid for once already, and each cites the file that proves it.

1. **Grade printability in the PRINT orientation.** Same part, 24.1 % support vs 0.5 %.
   → `cad/alpha_centauri/build_report.py:209-211`, `edu/tools/partcheck.py`
2. **Anything that moves against another part gets a permanent swept-interference check.** Single-part
   checks are blind to it; a calf once sat 1.62 cm³ inside a thigh and passed everything else.
   → `cad/alpha_centauri/calf.py:158`, `foot.py`, `dock.py`
3. **25 kg·cm is the only measured servo figure**, and the crawl and hand-load analyses divide by it. A
   stall rating is not a duty rating. → `cad/alpha_centauri/hand_load.py:47`
4. **`L1` is a diagonal**, 49.60 mm outboard *and* 14.30 mm up. Using the 51.62 hypotenuse as a lateral
   offset drew the robot 14.3 mm too tall. → `cad/alpha_centauri/interface_constants.py:55-84`
5. **Never restate a shared dimension: import it.** `interface_constants.py` exists because a servo horn's
   screw circle was once assumed rather than measured.
6. **Every claim ships a picture.** A number without an image is not evidence.
   → [`docs/evidence/`](docs/evidence/), [`docs/EVIDENCE.md`](docs/EVIDENCE.md)

---

## What is where

| | |
|---|---|
| `cad/alpha_centauri/` | The robot: parts, assemblies and analyses |
| `cad/alpha_centauri/sim/` | The model export, the crawl and its simulation, with working notes in `SIM-NOTES.md` |
| `cad/telescopebot/` | The torso the robot inherits: chest box, waist box, spine base, and the leg linkage that the Dingo-derived leg replaced. `VERIFICATION.md` is a part-by-part printability audit |
| `edu/` | The design notes. `ALPHA-CENTAURI-PLAN.md` is partly superseded by `REPLAN-2026-08-28.md`, and both are kept |
| `edu/tools/` | The part checker, the renderers and the 3D page generator |
| `docs/` | The evidence index, the saved results and the figures |

---

## Author and licence

Alpha Centauri is a project by **Eliezer Davidson** ([GitHub](https://github.com/Eliezer-Davidson)). This
is a cleaned copy of [the original](https://github.com/Eliezer-Davidson/alpha-centauri), made on
2027-01-01. [PROVENANCE](PROVENANCE) says what was left out and what changed.

It is released under the [MIT licence](LICENSE). You may use, change and share it, including
commercially, as long as the copyright notice with the author's name stays with every copy.

The leg kinematics come from DingoQuadruped, which is also MIT, © 2020 Stanford Student Robotics.
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) lists that, and everything else here that is not the
author's.
