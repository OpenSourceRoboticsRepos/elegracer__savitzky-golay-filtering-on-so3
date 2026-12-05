% Headless replication driver for SavitzkyGolaySO3.m.
% The upstream script is read, its MATLAB-only graphics syntax translated in memory
% (docker/octave/octavize.m), saved to /tmp/SavitzkyGolaySO3_octave.m and run.
1;
addpath('/work/docker/octave');
seed = str2double(getenv('SEED')); if isnan(seed), seed = 1; end
randn('state', seed); rand('state', seed);
warning('off', 'all');            % logm / LaTeX-interpreter / abbreviated-property warnings
set(0, 'defaultfigurevisible', 'off');
global SG_DO_PLOTS; SG_DO_PLOTS = ~strcmp(getenv('DO_PLOTS'), '0');
printf('[demo] Octave %s, seed %d, plots %d\n', OCTAVE_VERSION, seed, SG_DO_PLOTS);
cd('/work');
src = fileread('SavitzkyGolaySO3.m');
if ~SG_DO_PLOTS
  k = strfind(src, '%% Figures'); src = src(1:k(1)-1);   % numerical part only
end
fid = fopen('/tmp/SavitzkyGolaySO3_octave.m', 'w'); fputs(fid, octavize(src)); fclose(fid);
try
  t0 = tic;
  source('/tmp/SavitzkyGolaySO3_octave.m');   % source (not run) keeps cwd = /work
  cd('/work');
catch err
  printf('[demo] ERROR: %s\n', err.message);
  for s = err.stack', printf('   at %s line %d\n', s.name, s.line); end
  printf('[demo] RESULT: FAIL\n'); exit(1);
end
global SG_DO_PLOTS;
printf('\n[demo] SG filter on SO(3): p=%d, n=%d, %d noisy samples at %g Hz (sigma=%g rad) -> %d filtered samples\n', ...
       p, n, N2, 1/dt2, sigma, size(R_est,3));
printf('[demo] mean error     %12s %12s %8s\n', 'meas./FD', 'SG-SO(3)', 'ratio');
printf('[demo] rotation       %12.4f %12.4f %8.1f  rad\n', mean_ER_meas, mean_ER_est, mean_ER_meas/mean_ER_est);
printf('[demo] ang. velocity  %12.4f %12.4f %8.1f  rad/s\n', mean_Eomg_FD, mean_Eomg_est, mean_Eomg_FD/mean_Eomg_est);
printf('[demo] ang. accel.    %12.4f %12.4f %8.1f  rad/s^2\n', mean_Edomg_FD, mean_Edomg_est, mean_Edomg_FD/mean_Edomg_est);
orth = 0; for i = 1:size(R_est,3), orth = max(orth, norm(R_est(:,:,i)'*R_est(:,:,i)-eye(3))); end
% Octave's logm returns complex matrices with round-off imaginary parts where MATLAB returns real ones
maximag = max([max(abs(imag(R_est(:)))) max(abs(imag(omg_est(:)))) max(abs(imag(domg_est(:))))]);
printf('[demo] max ||R_est''*R_est - I|| = %.2e, max |imag| of outputs (Octave logm round-off) = %.2e\n', orth, maximag);
ok = all(isfinite([mean_ER_est mean_Eomg_est mean_Edomg_est])) && maximag < 1e-8 && ...
     mean_ER_est < mean_ER_meas && mean_Eomg_est < mean_Eomg_FD && mean_Edomg_est < mean_Edomg_FD && orth < 1e-9;
if SG_DO_PLOTS
  f = dir('/work/figures/*.pdf'); printf('[demo] figures written: %s\n', strjoin({f.name}, ' '));
  ok = ok && numel(f) == 4;
end
if ok, printf('[demo] RESULT: PASS\n'); exit(0); else, printf('[demo] RESULT: FAIL\n'); exit(1); end
