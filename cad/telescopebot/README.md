# TelescopeBot CAD Files

This folder holds the parametric CAD (build123d, a Python library for CAD) of the TelescopeBot, a
mid-sized humanoid. Alpha Centauri inherits its torso. The scripts write their STEP and STL files to
`output/`, which is not committed.

## Environment

Run every script here with the CAD interpreter, from the repository root. It is stage 2 of
[BUILD.md](../../BUILD.md), which also shows how to set `CADPY`. It is NOT the simulation environment.

```bash
$CADPY cad/telescopebot/spine_base.py                    # write the coupler and the test coupon again
$CADPY cad/render_stl.py out.png "label" part.stl        # proof render
```

Structural frame pieces are meant to be printed in PETG (the creep and warm-servo softening rule from
[`edu/MID_SIZE_HUMANOID_FEASIBILITY.md`](../../edu/MID_SIZE_HUMANOID_FEASIBILITY.md)). They are designed
to print without supports.

## Parts status

| Part | Script | State |
|---|---|---|
| Spine horn coupler + bore coupon | `spine_base.py` | Drawn, awaiting first print / fit test |
| Waist Box + servo deck | `waist_box.py` | Draft, adversarially verified (PASS_WITH_ISSUES — see `VERIFICATION.md`) |
| Chest Box | `chest_box.py` | Draft, adversarially verified (PASS_WITH_ISSUES — see `VERIFICATION.md`) |
| Thigh + Calf links | `leg_linkage.py` | Draft, adversarially verified (PASS_WITH_ISSUES — see `VERIFICATION.md`) |
| Hardware dimensions | `hardware_constants.py` | Researched (12 components); 54 UNVERIFIED constants need calipers |

Do NOT print the boxes/legs yet: `VERIFICATION.md` lists three open design
decisions (chest/waist nesting contradiction, hip DOF layout, MG996R slotted
holes) and every UNVERIFIED constant must be calipered first. The coupler +
coupon plate is the only print-ready job.

## First print: the fit test

1. Slice and print the coupler and the bore coupon that `spine_base.py` writes to `output/`.
2. Thread the M8 rod into each coupon bore, smallest first (notch count:
   1 notch = 7.6 mm … 5 notches = 8.4 mm). The right bore is the tightest
   one the rod still threads into by hand — self-threading gives free axial
   retention.
3. Caliper the FS5103R round horn (diameter + screw hole circle) and press
   it into the coupler recess.
4. Update `ROD_BORE_DIAMETER`, `HORN_DIAMETER`, `HORN_SCREW_PITCH_CIRCLE`
   in `spine_base.py` from what you measured, regenerate, reprint the
   coupler only.

## Architecture Modules
1. **Lower Body (`leg_linkage.py`)**: Thigh, calf, ankle brackets with anchor points for surgical tubing (gravity compensation).
2. **Base Box (`waist_box.py`)**: Houses the hip servos and the base of the telescoping spine (2x FS5103R pointing up).
3. **Upper Box (`chest_box.py`)**: The moving carriage. Captive M8 nuts, Jetson compute, RealSense, shoulder joints.
4. **Arms**: Standard 5-DOF MG996R-driven arms and MG90s grippers (not started).
5. **Spine (`spine_base.py`)**: FS5103R horn-to-M8-rod coupler; twin M8x1.25 rods at 120 mm spacing.

## Open design risk — spine sync drift

The two FS5103R servos are continuous-rotation with NO position feedback.
Driven open-loop, left/right screws WILL desynchronize over cycles; because
the parallel rods are also the anti-rotation guide, differential advance
racks the chest carriage until it binds. Mitigations, in order of
preference:
1. **Mechanical sync**: one servo driving both screws via GT2 belt loop —
   eliminates the failure mode entirely, frees one servo.
2. Bottom hard-stop homing at every power-up + periodic re-home (software).
3. Upgrade to T8x8 lead screws (8 mm lead): 6.4x faster (31 s vs 200 s full
   travel) and printer-standard anti-backlash nuts; same coupler, one
   constant change (`SPINE_LEAD_MM_PER_REV = 8.0` in the robot runtime's
   telescopebot module, which lives outside this repository).
