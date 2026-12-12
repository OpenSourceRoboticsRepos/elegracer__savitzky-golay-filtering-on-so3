# Replication image for "Geometric Savitzky-Golay Filtering of Noisy Rotations on SO(3)
# with Simultaneous Angular Velocity and Acceleration Estimation" (IROS 2022).
#
# The upstream code is MATLAB; this image runs it unmodified with GNU Octave (8.4, Ubuntu 24.04),
# headless through Xvfb (figures are printed to PDF).
#
# Build:
#   docker build --progress=plain -t osrr/elegracer__savitzky-golay-filtering-on-so3:demo .
# Run the paper example (SavitzkyGolaySO3.m, fixed RNG seed), print the error table and
# "[demo] RESULT: PASS|FAIL"; mount /out to get the four paper figures as PDF:
#   docker run --rm --name osrr_sgso3 -v $PWD/out:/out osrr/elegracer__savitzky-golay-filtering-on-so3:demo
# Options (env): SEED=<int> (default 1), DO_PLOTS=0 to skip figure generation.
# Interactive Octave:  docker run --rm -it osrr/elegracer__savitzky-golay-filtering-on-so3:demo octave-cli
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        octave xvfb xauth fonts-freefont-otf fonts-dejavu-core ghostscript \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /work
COPY . /work
RUN chmod +x /work/docker/run_demo.sh
ENV SEED=1 DO_PLOTS=1
CMD ["/work/docker/run_demo.sh"]
