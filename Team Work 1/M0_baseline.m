%% M0_baseline.m
% SON - Team Work 1 - Milestone 0: reproduce the baseline (trained15).
% Renamed from M1_baseline.m on 2026-11-20 (milestones renumbered 0-6 as in ATENEA).
%
% Run through the logger so that the full output is saved:
%   tw1_run_logged("M0_baseline", "results/M0/M0_baseline_log.txt")
%
% Output is split into:
%   [required by M0]     what the assignment asks for milestone 0:
%                        the three outcome percentages, the mean time with its
%                        95 % CI, and the histogram (trained15, unmodified
%                        TW1_evaluate, N = 1000).
%   [added for rigour]   CIs of the outcome rates and of the penalised mean,
%                        comparison with the professor's reference, and
%                        exact reproduction check against Victor's run
%                        (R2024b, same seed).
%
% Writes only to results/M0/. Does not modify any course file.

P = tw1_setup("M0");

N    = 1000;   % assignment: N = 1000 for anything reported
seed = 0;      % same seed as Victor's run (results/M0/*_victor_R2024b.mat)
z    = 1.96;   % 95 % two-sided
REF  = struct("SuccessRate", 99.3, "MeanTime", 7.24, "N", 1000);  % assignment PDF
victorFile = fullfile(P.results, "M0_baseline_trained15_N1000_seed0_victor_R2024b.mat");

%% Evaluation (TW1_evaluate, unmodified)
S = load(fullfile(P.course, "trainedDDPG.mat"));
label = "baseline trained15 (N=1000, seed 0)";
close all force
R = TW1_evaluate(S.trained15, N, "Seed", seed, "Plot", true, "Label", label);
figEval = findall(0, "Type", "figure", "Name", "TW1 evaluation - " + label);

%% [required by M0] outcome percentages, mean time with 95 % CI, histogram
fprintf("\n=== [required by M0] ===\n");
fprintf("  Success  %4d / %d = %5.1f %%\n", R.Nsuccess, N, 100*R.Nsuccess/N);
fprintf("  Crash    %4d / %d = %5.1f %%\n", R.Ncrash,   N, 100*R.Ncrash/N);
fprintf("  Timeout  %4d / %d = %5.1f %%\n", R.Ntimeout, N, 100*R.Ntimeout/N);
fprintf("  Mean time to goal (successes only): %.3f s, 95 %% CI +/- %.3f s  [%.3f, %.3f]\n", ...
    R.MeanTime, R.CI95, R.MeanTime - R.CI95, R.MeanTime + R.CI95);
fprintf("  Histogram: see M0_baseline_figure.png / .fig\n");

%% [added for rigour] CIs of the outcome rates (Wilson score interval)
fprintf("\n=== [added for rigour] 95 %% CIs of the outcome rates (Wilson) ===\n");
names  = ["Success", "Crash", "Timeout"];
counts = [R.Nsuccess, R.Ncrash, R.Ntimeout];
rates = struct();
for k = 1:3
    [lo, hi] = wilsonCI(counts(k), N, z);
    rates.(names(k)) = [100*counts(k)/N, 100*lo, 100*hi];
    fprintf("  %-8s %5.1f %%   [%5.2f, %5.2f] %%\n", names(k), 100*counts(k)/N, 100*lo, 100*hi);
end
disp("  (Wilson interval: correct near 0 % or 100 %, where the normal approximation fails.)");

%% [added for rigour] penalised mean with 95 % CI
fprintf("\n=== [added for rigour] Penalised mean time (failures counted as 30 s) ===\n");
allT = [R.T(:); 30 * ones(N - R.Nsuccess, 1)];
assert(abs(mean(allT) - R.MeanTimePenalised) < 1e-9, "Penalised mean reconstruction mismatch");
ciPenNormal = z * std(allT) / sqrt(N);
rng(12345);                                 % bootstrap only; evaluation already done
B = 10000;
bootMeans = mean(allT(randi(N, N, B)), 1);
sb = sort(bootMeans);                       % percentile CI without toolbox dependencies
ciPenBoot = [sb(round(0.025*B)), sb(round(0.975*B))];
fprintf("  Penalised mean: %.3f s\n", R.MeanTimePenalised);
fprintf("  95 %% CI, normal approximation: +/- %.3f s  [%.3f, %.3f]\n", ciPenNormal, ...
    R.MeanTimePenalised - ciPenNormal, R.MeanTimePenalised + ciPenNormal);
fprintf("  95 %% CI, bootstrap (%d resamples): [%.3f, %.3f]\n", B, ciPenBoot(1), ciPenBoot(2));
disp("  (Failures at 30 s make this distribution very skewed: the bootstrap CI is the reliable one.)");

%% [added for rigour] comparison with the professor's reference (99.3 %, 7.24 s, N = 1000)
fprintf("\n=== [added for rigour] Comparison with the professor's reference ===\n");
p1 = R.Nsuccess / N;  p2 = REF.SuccessRate / 100;
dP = 100 * (p1 - p2);
ciDP = 100 * z * sqrt(p1*(1-p1)/N + p2*(1-p2)/REF.N);
fprintf("  Success rate: ours %.1f %% vs ref %.1f %%  diff %+.2f pp, 95 %% CI of the difference +/- %.2f pp -> %s\n", ...
    100*p1, REF.SuccessRate, dP, ciDP, verdict(abs(dP) <= ciDP));
nRefSucc = round(p2 * REF.N);               % reference std unknown: assumed equal to ours
dT = R.MeanTime - REF.MeanTime;
ciDT = z * sqrt(R.StdTime^2/R.Nsuccess + R.StdTime^2/nRefSucc);
fprintf("  Mean time:    ours %.3f s vs ref %.2f s  diff %+.3f s, 95 %% CI of the difference +/- %.3f s -> %s\n", ...
    R.MeanTime, REF.MeanTime, dT, ciDT, verdict(abs(dT) <= ciDT));
disp("  (Assumption: the reference has the same standard deviation as ours. See OPEN_QUESTIONS Q3.)");
comparison = struct("dSuccessPP", dP, "ciSuccessPP", ciDP, "dMeanTime", dT, "ciMeanTime", ciDT);

%% [added for rigour] exact reproduction of Victor's run (MATLAB R2024b, same seed)
fprintf("\n=== [added for rigour] Reproduction of Victor's run (R2024b, seed 0) ===\n");
reproduced = false;
if isfile(victorFile)
    V = load(victorFile);
    Rv = V.Rbase;
    sameCounts = isequal([Rv.Nsuccess Rv.Ncrash Rv.Ntimeout], [R.Nsuccess R.Ncrash R.Ntimeout]);
    sameTimes  = isequal(Rv.T(:), R.T(:));
    reproduced = sameCounts && sameTimes;
    fprintf("  Victor: %d / %d / %d, %.4f s | ours: %d / %d / %d, %.4f s\n", ...
        Rv.Nsuccess, Rv.Ncrash, Rv.Ntimeout, Rv.MeanTime, R.Nsuccess, R.Ncrash, R.Ntimeout, R.MeanTime);
    fprintf("  Same counts: %d | same episode times (all %d): %d -> %s\n", sameCounts, R.Nsuccess, sameTimes, ...
        verdict(reproduced, "IDENTICAL", "DIFFERENT"));
else
    fprintf("  Victor's file not found: %s\n", victorFile);
end

%% Wall-clock time (information only)
fprintf("\n=== Wall-clock time (information only) ===\n");
fprintf("  This run: %.0f s (%.0f episodes/min) | MATLAB %s | %s\n", R.WallClockSeconds, ...
    N / (R.WallClockSeconds/60), version, computer);
if isfile(victorFile)
    fprintf("  Victor's run: %.0f s (%.0f episodes/min)\n", Rv.WallClockSeconds, N / (Rv.WallClockSeconds/60));
end

%% Save
if ~isempty(figEval)
    savefig(figEval(1), fullfile(P.results, "M0_baseline_figure.fig"));
    exportgraphics(figEval(1), fullfile(P.results, "M0_baseline_figure.png"), "Resolution", 200);
end
meta = struct("date", string(datetime("now")), "matlab", version, "computer", computer, ...
    "N", N, "seed", seed, "reference", REF);
save(fullfile(P.results, "M0_baseline_results.mat"), "R", "rates", "ciPenNormal", "ciPenBoot", ...
    "comparison", "reproduced", "meta");
fprintf("\nSaved: M0_baseline_results.mat, M0_baseline_figure.fig/.png in %s\n", P.results);

%% Local functions
function [lo, hi] = wilsonCI(k, n, z)
p = k / n;
den = 1 + z^2/n;
c = (p + z^2/(2*n)) / den;
h = z * sqrt(p*(1-p)/n + z^2/(4*n^2)) / den;
lo = max(0, c - h);
hi = min(1, c + h);
end

function s = verdict(ok, yes, no)
if nargin < 2, yes = "consistent"; no = "NOT consistent"; end
if ok, s = yes; else, s = no; end
end
