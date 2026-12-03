%% M4_evaluate.m
% SON - Team Work 1 - Milestone 4: evaluate one reward variant.
%
% Run through the logger, from a fresh MATLAB session, after the training has finished:
%   m4Variant = "time028"; tw1_run_logged("M4_evaluate", "results/M4/M4_evaluate_time028_log.txt")
%
% TW1_evaluate (unmodified), N = 1000, seed 0, with the variant's own rewardfun first on
% the path (OPEN_QUESTIONS Q2; terminal-step sign shown in rewards/<variant>/rewardfun.m).
% Compared with (95 % CI of the difference, Q3):
%   - M2_agent_original (same training, course reward): the effect of the reward change;
%   - trained15 (M0 numbers, course reward): the assignment's objective.
% Writes only to results/M4/. Does not modify any course file.

P = tw1_setup("M4");    % paths, Simulink cache folder, results/M4/
N    = 1000;            % assignment: N = 1000 for anything reported
seed = 0;               % same seed as M0, M2 and M3
if ~exist("m4Variant", "var"), m4Variant = "time028"; end
variant   = string(m4Variant);
rewardDir = fullfile(P.root, "rewards", variant);
assert(isfile(fullfile(rewardDir, "rewardfun.m")), "No rewardfun.m in rewards/%s", variant);
addpath(rewardDir);     % the reward the agent was trained with (Q2)
fprintf("\n=== Variant: %s | rewardfun used: %s ===\n", variant, which("rewardfun"));

%% Training information saved by M4_train.m
S = load(fullfile(P.results, "M4_agent_" + variant + ".mat"));
fprintf("Training: %d episodes, wall-clock %.2f h\n", S.nEpisodes, S.wallTime/3600);

%% Evaluation (TW1_evaluate, unmodified)
label = "M4 " + variant + " (N=1000, seed 0)";
close all force
R = TW1_evaluate(S.agent, N, "Seed", seed, "Plot", true, "Label", label);

fprintf("  Success  %4d / %d = %5.1f %%\n", R.Nsuccess, N, 100*R.Nsuccess/N);
fprintf("  Crash    %4d / %d = %5.1f %%\n", R.Ncrash,   N, 100*R.Ncrash/N);
fprintf("  Timeout  %4d / %d = %5.1f %%\n", R.Ntimeout, N, 100*R.Ntimeout/N);
fprintf("  Mean time to goal: %.3f s, 95 %% CI +/- %.3f s\n", R.MeanTime, R.CI95);
fprintf("  Penalised mean time: %.3f s\n", R.MeanTimePenalised);

%% Figure
figEval = findall(0, "Type", "figure", "Name", "TW1 evaluation - " + label);
if ~isempty(figEval)
    savefig(figEval(1), fullfile(P.results, "M4_evaluate_" + variant + ".fig"));
    exportgraphics(figEval(1), fullfile(P.results, "M4_evaluate_" + variant + ".png"), "Resolution", 200);
end
rmpath(rewardDir);      % back to the course rewardfun

%% Comparisons (95 % CI of the difference; worse/better = whole CI on one side)
Ref = load(fullfile(P.root, "results", "M2", "M2_evaluate_results.mat"), "results");
refs = struct("name", {"M2_agent_original", "trained15 (M0)"}, ...
              "succ", {Ref.results.original.Nsuccess/N, 0.989}, ...
              "time", {Ref.results.original.MeanTime, 7.235}, ...
              "ci",   {Ref.results.original.CI95, 0.063});
p1 = R.Nsuccess/N;
cmp = struct([]);
for k = 1:numel(refs)
    dTime  = R.MeanTime - refs(k).time;
    ciTime = sqrt(R.CI95^2 + refs(k).ci^2);
    dSucc  = 100*(p1 - refs(k).succ);
    ciSucc = 100*1.96*sqrt(p1*(1-p1)/N + refs(k).succ*(1-refs(k).succ)/N);
    fprintf("\nVs %s (success %.1f %%, mean time %.3f +/- %.3f s):\n", ...
        refs(k).name, 100*refs(k).succ, refs(k).time, refs(k).ci);
    fprintf("  Mean time: %+.3f +/- %.3f s\n", dTime, ciTime);
    fprintf("  Success:   %+.1f +/- %.1f points\n", dSucc, ciSucc);
    if isnan(dTime)
        fprintf("  Mean time: not defined (no successful episode)\n");
    else
        fprintf("  Mean time significantly lower: %d | significantly higher: %d\n", ...
            (dTime + ciTime) < 0, (dTime - ciTime) > 0);
    end
    fprintf("  Success significantly lower: %d\n", (dSucc + ciSucc) < 0);
    cmp(k).name = refs(k).name; cmp(k).dTime = dTime; cmp(k).ciTime = ciTime;
    cmp(k).dSucc = dSucc; cmp(k).ciSucc = ciSucc;
end
% Assignment objective vs trained15: lower mean time (whole CI below 0) and
% success at most 1 point below the baseline (>= 97.9 %, OPEN_QUESTIONS Q10)
fprintf("\nObjective vs trained15 (time significantly lower and success >= 97.9 %%): %d\n", ...
    (cmp(2).dTime + cmp(2).ciTime) < 0 && 100*p1 >= 97.9);

%% Save
save(fullfile(P.results, "M4_evaluate_" + variant + ".mat"), "R", "N", "seed", "variant", "cmp");
if bdIsLoaded("whrobot"), close_system("whrobot", 0); end