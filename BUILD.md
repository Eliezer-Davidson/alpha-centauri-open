# BUILD: the order that actually works

Nothing in this repository is a package you import. Every module is a script that reads STEP files
(STEP is the standard exchange format for CAD) from disk and writes STEP files back. So the
dependencies are *files*, and running the scripts out of order does not always give a helpful error.
It can stop with a `FileNotFoundError`, or worse, give you a **silently different number** or skip a
check. This page is the order that avoids both.

## Set-up

There are two Python environments, never mixed, because the CAD library and the simulator need
different versions of numpy. Both use Python 3.12.

| lane | folder | packages |
|---|---|---|
| CAD | `edu/.cadenv` | [`requirements-cad.txt`](requirements-cad.txt) |
| simulation | `.venv` | [`requirements-sim.txt`](requirements-sim.txt) |

Run everything from the repository root, in bash. On Windows that means Git Bash.

**Linux**

```bash
python3.12 -m venv edu/.cadenv && edu/.cadenv/bin/pip install -r requirements-cad.txt
python3.12 -m venv .venv       && .venv/bin/pip install -r requirements-sim.txt
export CADPY=edu/.cadenv/bin/python SIMPY=.venv/bin/python
```

On Debian and Ubuntu, `python3.12 -m venv` also needs the system package `python3.12-venv`.

**Windows**

```bash
py -3.12 -m venv edu/.cadenv && edu/.cadenv/Scripts/pip install -r requirements-cad.txt
py -3.12 -m venv .venv       && .venv/Scripts/pip install -r requirements-sim.txt
export CADPY=edu/.cadenv/Scripts/python.exe SIMPY=.venv/Scripts/python.exe
export PYTHONUTF8=1    # print ², → and — correctly
```

`CADPY` and `SIMPY` are the two interpreters. Every command below, and the usage line at the top of
every script, uses them.

**A computer without internet access** needs the packages brought to it. On a connected computer with
the same system and Python version, run `pip download -r requirements-cad.txt -d wheels` and the same
for `requirements-sim.txt`. Then add `--no-index --find-links wheels` to the two `pip install`
commands above.

**What has been tested.** The versions in the two files ran this whole page on Windows 11. They also
resolve for Linux on x86-64, but the chain has not been run there with these versions. The original
results came from a Linux laptop with older ones.

---

## Stage 1: the parts

```bash
for m in waist_rail chassis thigh calf joint_parts hip_module spine_lock foot dock; do
  $CADPY cad/alpha_centauri/$m.py || break
done
```

Four of them read what an earlier one wrote:

| script | reads | if those files are missing |
|---|---|---|
| `chassis.py` | the rail's rack and outer way | carries on, and prints `GATE 4 SKIPPED` and `GATE 5b SKIPPED` |
| `calf.py` | the thigh | carries on **without saying so**, and skips its calf-against-thigh collision check |
| `hip_module.py` | the thigh and chassis | stops: `run thigh.py and chassis.py first` |
| | the calf, for its leg-chain view | carries on **without saying so**, and skips that view |
| `dock.py` | the rail, thigh, calf and foot | stops with the list of scripts to run first |

**Trust the exit code, not the file.** A failed check stops the script with an error, but some scripts
write their STEP before they check it, so a file on disk does not prove that its part passed.
`thigh.py` and `joint_parts.py` have no check that stops them: they print the measured report and
leave the judgement to you.

> **Two lines print `FAIL` in a passing run, and that is expected.** `foot.py` prints
> `FAIL watertight` for both foot solids and still ends `ALL GATES GREEN` with exit 0. The watertight
> probe in `partcheck` cannot pass a sphere, because the pole fan leaves zero-length edges. So
> `foot.py` proves closure independently (`assert_closed`, `foot.py:537` and `:748`) and prints
> `closure: … verified independently (… the known sphere artifact)` for each part.

> **Eight lines print `WARN` in a passing run.** They come from `partcheck` and stop nothing, but each is
> worth a look before printing. Thin wall, floor 0.8 mm: the calf (0.41 mm), the hip module (0.00), the
> dock's pack latch (0.01), and the foot's core (0.01) and tread (0.03). Little contact with the print
> bed, floor 150 mm²: the chassis splice key (136 mm²), the thigh cover (124) and the pack latch (64).
> A wall of almost zero can be an edge that tapers to nothing: `foot.py` explains that case for the tread.

> **Seven tracked pictures are redrawn.** `foot.py` (three) and `spine_lock.py` (four) write their proof
> pictures straight into `docs/evidence/`, so git lists them as changed after a run. The parts look the
> same; caption fonts and edge pixels differ between computers. In a git clone,
> `git checkout -- docs/evidence` brings the originals back.

## Stage 2: the torso

`cad/telescopebot/` is a separate set of parts. Both the assembly views **and the simulation export**
read its output.

```bash
for m in waist_box chest_box spine_base leg_linkage; do
  $CADPY cad/telescopebot/$m.py || break
done
```

> **This stage is not optional, and skipping it fails quietly in one place.**
> `sim/mjcf_export.py` stops with an error about the missing `waist_box.step`, which is fine. But
> `assembly.py` *succeeds* without the chest box and falls back to a lower reference plane, printing
> `STANDING HEIGHT ... 331 mm` instead of the real **671 mm**. Run stage 2 before you read any height
> off stage 3.

## Stage 3: assemblies and the interactive pages

```bash
$CADPY cad/alpha_centauri/assembly.py           # quadruped, with a stance check
$CADPY cad/alpha_centauri/assembly_centaur.py   # + torso, at the WALK and WORK stations
$CADPY cad/alpha_centauri/build_report.py       # needs assembly_centaur's output
$CADPY cad/alpha_centauri/marks.py work         # pose page, chest up
$CADPY cad/alpha_centauri/marks.py work_condensed
$CADPY cad/alpha_centauri/extension_stowage.py  # stowage study
```

On an empty `output/` folder, `marks.py` stops with a `FileNotFoundError` and `build_report.py` prints
`run assembly.py first`. That message is not quite right: what it reads is `output/centaur/*.stl`,
which `assembly_centaur.py` writes.

The HTML pages land in `cad/alpha_centauri/output/` and have pose sliders: drag the chest up and down,
slide the waist between WALK and WORK, or drag single parts. Press `N` in the page to hide the notes.

`marks.py` also shows a servo if its maker's CAD model is in `cad/vendor/`. That file is not included
([why](THIRD_PARTY_NOTICES.md#3-an-optional-servo-model)), and nothing else needs it.

## Stage 4: the simulation

```bash
$CADPY cad/alpha_centauri/sim/mjcf_export.py    # CAD -> 4 MuJoCo models + provenance.json
$SIMPY cad/alpha_centauri/sim/crawl_sim.py
```

`mjcf_export.py` needs stages 1 and 2 (20 STEP files). `crawl_sim.py` needs
`cad/alpha_centauri/output/sim/provenance.json` and refuses to run without it. It also compares the
constants saved there with the current ones and warns if they have moved.

**Graphics.** `crawl_sim.py` opens no window, but it draws its figures and videos with OpenGL, so it
needs a working OpenGL driver. Without one it stops before it writes `results.json`.

| system | what to do |
|---|---|
| Windows | Nothing. Leave `MUJOCO_GL` unset: MuJoCo rejects the Linux values there. |
| Linux with a screen | Put `MUJOCO_GL=glx` in front of the command. The original results were made this way. |
| Linux without a screen | The script's default there is `egl`, which failed on the original laptop. The alternatives are `MUJOCO_GL=osmesa`, which draws on the CPU and needs the system library OSMesa, and `MUJOCO_GL=glx xvfb-run -a`. These have not been tested with this copy. |

---

## The whole chain, in one block

After the set-up above. The brackets make it stop at the first error without closing your terminal:

```bash
(
set -e
for m in waist_rail chassis thigh calf joint_parts hip_module spine_lock foot dock; do
  $CADPY cad/alpha_centauri/$m.py; done
for m in waist_box chest_box spine_base leg_linkage; do
  $CADPY cad/telescopebot/$m.py; done
$CADPY cad/alpha_centauri/assembly.py
$CADPY cad/alpha_centauri/assembly_centaur.py
$CADPY cad/alpha_centauri/build_report.py
$CADPY cad/alpha_centauri/sim/mjcf_export.py
$SIMPY cad/alpha_centauri/sim/crawl_sim.py      # Linux with a screen: MUJOCO_GL=glx in front
)
```

It takes about seven minutes on a laptop, and longer on battery power. It ends with
`cad/alpha_centauri/output/sim/results.json`. Compare that with `docs/evidence/sim_results.json`: the
headline numbers match exactly, and [docs/EVIDENCE.md](docs/EVIDENCE.md) lists the small differences
to expect and their cause.

## What is deliberately not committed

`cad/*/output/` and `cad/*/assembly/`: about 140 MB of STEP, STL, 3MF and HTML that the scripts write
again on every run. The design is the Python. The selected proof images and results are in
`docs/evidence/`, and the README's figures are in `docs/media/`.
