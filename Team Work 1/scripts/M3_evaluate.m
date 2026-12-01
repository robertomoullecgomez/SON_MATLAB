%% M3_evaluate.m
% SON - Team Work 1 - Milestone 3: evaluate one sweep variant against the M2 reference.
%
% Run through the logger, from a fresh MATLAB session, after the training has finished:
%   tw1_run_logged("M3_evaluate", "results/M3/M3_evaluate_<variant>_log.txt")
%
% The agent is evaluated with TW1_evaluate (unmodified), N = 1000, seed 0 (as M0 and M2),
% with the original course rewardfun, the one it was trained with (OPEN_QUESTIONS Q2, Q14).
% Reference: M2_agent_original (same reward, course learning options; results/M2).
% Comparison: 95 % CI of the difference of the two means (OPEN_QUESTIONS Q3).
% Prediction: written in the header of scripts/M3_train.m before training.
% Writes only to results/M3/. Does not modify any course file.

P = tw1_setup("M3");    % paths, Simulink cache folder, results/M3/
N    = 1000;            % assignment: N = 1000 for anything reported
seed = 0;               % same seed as M0 and M2
variant = "mb30";       % must match the variant name used in M3_train.m

%% Reward used by the model: the original course rewardfun (the agent was trained with it)
fprintf("\n=== Variant: %s | rewardfun used: %s ===\n", variant, which("rewardfun"));

%% Training information saved by M3_train.m
S = load(fullfile(P.results, "M3_agent_" + variant + ".mat"));
fprintf("Training: %d episodes, MaxMiniBatchPerEpoch %d, LearnRate %g, noise std %g, wall-clock %.2f h\n", ...
    S.nEpisodes, S.maxMiniBatch, S.learnRate, S.noiseStd, S.wallTime/3600);

%% Evaluation (TW1_evaluate, unmodified)
label = "M3 " + variant + " (N=1000, seed 0)";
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
    savefig(figEval(1), fullfile(P.results, "M3_evaluate_" + variant + ".fig"));
    exportgraphics(figEval(1), fullfile(P.results, "M3_evaluate_" + variant + ".png"), "Resolution", 200);
end

%% Comparison with the reference M2_agent_original (same TW1_evaluate, N = 1000, seed 0)
Ref = load(fullfile(P.root, "results", "M2", "M2_evaluate_results.mat"), "results");
Ref = Ref.results.original;

% Mean time: difference of means, CI95 = sqrt(CI_variant^2 + CI_reference^2)
dTime   = R.MeanTime - Ref.MeanTime;
ciTime  = sqrt(R.CI95^2 + Ref.CI95^2);
% Success rate: difference of proportions, normal approximation
p1 = R.Nsuccess/N;  p0 = Ref.Nsuccess/N;
dSucc   = 100*(p1 - p0);
ciSucc  = 100*1.96*sqrt(p1*(1-p1)/N + p0*(1-p0)/N);

fprintf("\nReference M2_agent_original: success %.1f %%, mean time %.3f +/- %.3f s\n", ...
    100*p0, Ref.MeanTime, Ref.CI95);
fprintf("Difference (variant - reference):\n");
fprintf("  Mean time: %+.3f +/- %.3f s\n", dTime, ciTime);
fprintf("  Success:   %+.1f +/- %.1f points\n", dSucc, ciSucc);

% Significantly worse = the whole CI lies on the bad side (slower, or less success)
worseTime = (dTime - ciTime) > 0;
worseSucc = (dSucc + ciSucc) < 0;
fprintf("Significantly worse in mean time: %d | in success: %d\n", worseTime, worseSucc);

%% Save
save(fullfile(P.results, "M3_evaluate_" + variant + ".mat"), ...
    "R", "N", "seed", "variant", "dTime", "ciTime", "dSucc", "ciSucc", "worseTime", "worseSucc");
if bdIsLoaded("whrobot"), close_system("whrobot", 0); end