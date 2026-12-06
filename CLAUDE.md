# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

MATLAB reference code for "Geometric Savitzky-Golay Filtering of Noisy Rotations on SO(3) with Simultaneous Angular Velocity and Acceleration Estimation" (Jongeneel & Saccon, IROS 2022). A Savitzky-Golay filter that works directly on a sequence of noisy rotation matrices: in each window of `2n+1` samples it fits a polynomial of order `p` in the Lie algebra (relative rotations `vee(logm(R_{i+k} R_i^{-1}))`, least squares), and maps the coefficients back to the estimated rotation, angular velocity and angular acceleration with `exp`, `dexp` and its directional derivative. No toolboxes are required.

## Files

- `SavitzkyGolaySO3.m` — main script reproducing the paper example: synthetic rotation trajectory `R(t) = exp(lambda0 + lambda1*a*sin(2*pi*Fc*t))` at 1 kHz with analytical omega / domega, downsampled by `m=5` (200 Hz) and perturbed by `exp(sigma*randn)` (sigma = 0.06 rad); compares the SG estimate (`n=20`, `p=3`) with central finite differencing, prints mean errors and writes `figures/{norm_eR,Rotation,omg,domg}.pdf`. Uses `randn` without a seed, so numbers vary per run.
- `functions/sgolayfiltSO3.m` — the filter: `[R_est, omg_est, domg_est, tf] = sgolayfiltSO3(R, p, n, freq)` on a 3x3xN array; returns N-(2n+1) samples (window edges dropped). Note it reads only `rho(1:9)`, i.e. derivatives up to order 2 regardless of `p`.
- `functions/expSO3.m`, `dexpSO3.m`, `DdexpSO3.m`, `hat.m`, `vee.m` — SO(3) helpers (Rodrigues exp, right-trivialised dexp and its directional derivative; `dexpSO3`/`DdexpSO3` divide by `|x|` and are undefined at exactly zero).
- `functions/tight_subplot.m` — third-party plotting helper.

## Run

MATLAB: `SavitzkyGolaySO3` from the repo root. GNU Octave: the numerical part runs unmodified; the plotting part uses MATLAB-only syntax (graphics-handle dot notation, `groot` legend/ticklabel interpreter defaults, RGBA colours, the ambiguous property abbreviation `'rend'`), which `docker/octave/octavize.m` translates at run time.

## Docker

`Dockerfile` (base `ubuntu:24.04`, GNU Octave 8.4, Xvfb, FreeFont) — usage in its header:

```bash
docker build --progress=plain -t osrr/elegracer__savitzky-golay-filtering-on-so3:demo .
docker run --rm --name osrr_sgso3 -v $PWD/out:/out osrr/elegracer__savitzky-golay-filtering-on-so3:demo
```

`docker/run_demo.sh` runs `docker/demo.m` under `xvfb-run`: it seeds the RNG (`SEED`, default 1), translates `SavitzkyGolaySO3.m` with `docker/octave/octavize.m` (+ `setel.m` shim) into `/tmp/SavitzkyGolaySO3_octave.m`, sources it, prints a table of mean rotation / velocity / acceleration errors (measurement or finite differencing vs. SG on SO(3)) and `[demo] RESULT: PASS` if the SG estimate beats the baseline on all three, the estimates are orthogonal and (numerically) real, and the four figures were written. Figures and the translated script are copied to `/out`. `DO_PLOTS=0` runs only the numerical part. No GPU, no ROS. LaTeX in labels is shown as raw text (Octave has no LaTeX interpreter).

<!-- osrr-prebuilt-image -->
- Prebuilt image (instead of building): the fork's GitHub Actions workflow (`.github/workflows/osrr-docker.yml`)
  builds this Dockerfile on every push to `osrr-replication` and publishes it as a public package (linux/amd64):
  `docker pull ghcr.io/opensourceroboticsrepos/elegracer__savitzky-golay-filtering-on-so3:demo`
  `docker tag ghcr.io/opensourceroboticsrepos/elegracer__savitzky-golay-filtering-on-so3:demo osrr/elegracer__savitzky-golay-filtering-on-so3:demo`
  then use the same `docker run` command as above. The demo itself still runs locally (data/GPU as noted above).
