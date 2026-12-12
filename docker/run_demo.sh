#!/bin/bash
# Runs the paper example headless in Octave and copies the figures to /out (if mounted).
set -u
cd /work
rm -rf figures
xvfb-run -a -s "-screen 0 1920x1080x24" octave --no-gui --norc --quiet --eval "run('/work/docker/demo.m')"
rc=$?
if [ -d /out ]; then cp /tmp/SavitzkyGolaySO3_octave.m /out/ 2>/dev/null; [ -d figures ] && cp figures/*.pdf /out/ 2>/dev/null && echo "[demo] figures copied to /out: $(ls figures | tr '\n' ' ')"; fi
exit $rc
