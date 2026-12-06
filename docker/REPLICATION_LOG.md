---
venue: IROS
year: 2022
repo: elegracer__savitzky-golay-filtering-on-so3
url: https://github.com/elegracer/savitzky-golay-filtering-on-so3
commit: be23ad7
paper: Geometric Savitzky-Golay Filtering of Noisy Rotations on SO(3) with Simultaneous Angular Velocity and Acceleration Estimation
languages: MATLAB (run with GNU Octave 8.4)
ros: none
upstream_docker: none
replication_files: CLAUDE.md, Dockerfile, docker/run_demo.sh, docker/demo.m, docker/octave/octavize.m, docker/octave/setel.m
base_image: ubuntu:24.04
gpu_required: "no"
data: synthetic
demo: "runs the paper script SavitzkyGolaySO3.m in headless Octave (seeded): SG filter on SO(3) vs finite differencing on a noisy 200 Hz rotation trajectory, error table + the 4 paper figures as PDF"
run_command: docker build --progress=plain -t osrr/elegracer__savitzky-golay-filtering-on-so3:demo . && docker run --rm --name osrr_sgso3 -v $PWD/out:/out osrr/elegracer__savitzky-golay-filtering-on-so3:demo
result: success
result_detail: "seed 1: mean error meas/FD vs SG -> rotation 0.0991 vs 0.0230 rad, omega 13.81 vs 0.629 rad/s, domega 2392 vs 15.6 rad/s^2; 4 figures written; seeds 2,3 similar; RESULT: PASS"
fixes: run-time translation of MATLAB-only graphics syntax (handle dot notation -> get/set, groot legend/ticklabel interpreter defaults, ambiguous 'rend' abbreviation, RGBA colour); fonts-freefont-otf needed for Octave text rendering under Xvfb; source() instead of run() to keep cwd; tolerance for Octave logm round-off imaginary parts
image_size: 949 MB
build_minutes: 2
work_minutes: 30
date: "2026-12-04"
---

## Summary

Small MATLAB repository (7 functions + one main script, no toolboxes). The paper's own example script `SavitzkyGolaySO3.m` runs in GNU Octave 8.4 inside Docker: the numerical part works unmodified, the plotting part needed run-time translation of MATLAB-only graphics syntax (the upstream file is not touched; a translated copy is generated in the container). The demo reproduces the paper's qualitative result: the geometric SG filter reduces the rotation error ~4x and the angular velocity / acceleration errors ~20x / ~150x relative to the noisy measurement / central finite differencing, and writes the four paper figures.

## Repository

- `SavitzkyGolaySO3.m`: synthetic trajectory on SO(3) (1 kHz, analytical omega/domega), downsampled to 200 Hz with 0.06 rad noise, filtered with `sgolayfiltSO3(R_noise, p=3, n=20, 200)`, compared to finite differencing; prints mean errors, saves `figures/*.pdf`. Uses unseeded `randn`.
- `functions/sgolayfiltSO3.m`: the filter (windowed LS polynomial fit in the Lie algebra, mapped back with exp / dexp / d(dexp)).
- No upstream Docker, no data, no ROS, no GPU.

## Steps

1. Read README and code; the code is plain MATLAB (logm, validateattributes, vecnorm, isfolder) and looked Octave-compatible apart from plotting.
2. Dockerfile on `ubuntu:24.04` with `octave`, `xvfb`, `xauth`, `ghostscript`; driver `docker/demo.m` (seeds `randn`/`rand` state, sources the script, checks results) run by `docker/run_demo.sh` under `xvfb-run`.
3. First run: `invalid default property specification` at line 2 (`set(groot,'defaultAxesTickLabelInterpreter'/'defaultLegendInterpreter',...)`, legend defaults do not exist in Octave). Numerical part alone (eval of the text before `%% Figures`) worked immediately: errors 0.093 -> 0.025 rad, 12.9 -> 0.61 rad/s, 2214 -> 16.3 rad/s^2.
4. Added `docker/octave/octavize.m` that rewrites the script text at run time: groot line -> Octave root defaults; `h.Prop = v` -> `set`, `h.Prop(k) = v` -> `setel` shim, reads `h.Prop` / `h(k).Prop` -> `get(...)` (two regex passes because Octave drops unmatched optional groups from tokens, which first produced `get(fig,'')`).
5. `run()` changed cwd to /tmp so `addpath('functions')` failed (`'expSO3' undefined`) -> use `source()`.
6. `__go_figure__: unable to create figure handle` -> `'rend'` is ambiguous in Octave (`renderer`/`renderermode`) -> rewrite to `'renderer'`.
7. `ft_text_renderer: invalid bounding box` / `unable to load font FreeSans.otf` -> install `fonts-freefont-otf`.
8. `invalid value for color property` -> MATLAB RGBA `[0 0.4470 0.7410 0.6]` replaced by the same colour blended on white.
9. All 4 figures written; final check failed only on `isreal` because Octave's `logm` returns complex matrices with ~1e-14 imaginary parts (MATLAB returns real) -> check `max|imag| < 1e-8` instead. PASS.
10. Repeated with `SEED=2,3 DO_PLOTS=0`: PASS with similar numbers. Rendered `omg.pdf` and `Rotation.pdf` to PNG and inspected: curves match the paper figures' layout (noisy FD, smooth SG on top of analytical).

## Result

```
[demo] Octave 8.4.0, seed 1, plots 1
Mean rotation error measured: 0.099115rad
Mean rotation error SG-estimate: 0.023006rad
Mean velocity error finite differencing: 13.8077rad/s
Mean velocity error SG-estimate: 0.62857rad/s
Mean acceleration error finite differencing: 2392.4062rad/s^2
Mean accelration error SG-estimate: 15.571rad/s^2
[demo] SG filter on SO(3): p=3, n=20, 401 noisy samples at 200 Hz (sigma=0.06 rad) -> 360 filtered samples
[demo] mean error         meas./FD     SG-SO(3)    ratio
[demo] rotation             0.0991       0.0230      4.3  rad
[demo] ang. velocity       13.8077       0.6286     22.0  rad/s
[demo] ang. accel.       2392.4062      15.5710    153.6  rad/s^2
[demo] max ||R_est'*R_est - I|| = 2.15e-15, max |imag| of outputs (Octave logm round-off) = 9.77e-15
[demo] figures written: Rotation.pdf domg.pdf norm_eR.pdf omg.pdf
[demo] RESULT: PASS
[demo] figures copied to /out: Rotation.pdf domg.pdf norm_eR.pdf omg.pdf
```

Run time about 8 s. Build log: `/data/ecervera/replication_scratch/elegracer__savitzky-golay-filtering-on-so3/build.log`; figures from the run: `/data/ecervera/replication_scratch/elegracer__savitzky-golay-filtering-on-so3/out7/`.

## How to reproduce

```bash
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/elegracer__savitzky-golay-filtering-on-so3.git
cd elegracer__savitzky-golay-filtering-on-so3
docker build --progress=plain -t osrr/elegracer__savitzky-golay-filtering-on-so3:demo .
docker run --rm --name osrr_sgso3 -v $PWD/out:/out osrr/elegracer__savitzky-golay-filtering-on-so3:demo
# other noise draw, numbers only:
docker run --rm --name osrr_sgso3 -e SEED=2 -e DO_PLOTS=0 osrr/elegracer__savitzky-golay-filtering-on-so3:demo
```

## Limitations / notes

- Run with GNU Octave, not MATLAB; the upstream script has an unseeded `randn`, so exact numbers differ from the paper (the paper's lambda vectors are fixed in the script, only the noise is random). The improvement factors are consistent across seeds.
- Figures: Octave has no LaTeX interpreter, so LaTeX labels/legends appear as raw strings (`sh: latex: not found` in the log is harmless); layout otherwise matches. MATLAB-only plot syntax is translated at run time (the translated script is copied to `/out/SavitzkyGolaySO3_octave.m` for inspection).
- Octave warns (suppressed in the demo) that `logm` is computing a non-principal logarithm for some relative rotations; resulting imaginary parts are ~1e-14 and do not affect the results.
- Only synthetic data is used (as in the paper); no real motion-capture data is provided in the repo.
- CPU only, no GPU path needed.
