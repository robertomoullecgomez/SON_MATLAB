%% M5_evaluate.m
% SON - Team Work 1 - Milestone 5: evaluate the agent of one M5 chunk.
%
% Run through the logger, from a fresh MATLAB session, after the chunk has finished:
%   m5Chunk = 1; tw1_run_logged("M5_evaluate", "results/M5/M5_evaluate_chunk1_log.txt")
%
% TW1_evaluate (unmodified), N = 1000, seed 0, with the reward time028crash5 first on
% the path (OPEN_QUESTIONS Q2). Compared with (95 % CI of the difference, Q3):
%   - the M4 agent time028crash5 (where M5 started): the effect of the longer training;
%   - M2_agent_original (course reward, 5000 episodes);
%   - trained15 (M0 numbers): the assignment's objective, and the improvement in %.
% For chunk 2 it also compares with chunk 1 (rule in the header of M5_train.m).
% Prints the total training cost (episodes and hours). Writes only to results/M5/.

P = tw1_setup("M5");    % paths, Simulink cache folder, results/M5/
N    = 1000;            % assignment: N = 1000 for anything reported
seed = 0;               % same seed as M0, M2, M3 and M4
if ~exist("m5Chunk", "var"), m5Chunk = 1; end
chunk     = double(m5Chunk);
variant   = "time028crash5";
rewardDir = fullfile(P.root, "rewards", variant);
assert(isfile(fullfile(rewardDir, "rewardfun.m")), "No rewardfun.m in rewards/%s", variant);
addpath(rewardDir);     % the reward the agent was trained with (Q2)
fprintf("\n=== M5 chunk %d | rewardfun used: %s ===\n", chunk, which("rewardfun"));

%% Training information and total cost
S = load(fullfile(P.results, "M5_agent_chunk" + chunk + ".mat"));
M4 = load(fullfile(P.root, "results", "M4", "M4_agent_" + variant + ".mat"), "wallTime");
hours = M4.wallTime/3600;                          % M4 part, Roberto's laptop
for k = 1:chunk
    C = load(fullfile(P.results, "M5_agent_chunk" + k + ".mat"), "wallTime");
    hours(end+1) = C.wallTime/3600;                %#ok<SAGROW> M5 chunks, Victor's laptop
end
fprintf("Total training cost: %d episodes, %.2f h (M4 %.2f h on Roberto's laptop + M5 %s h on Victor's)\n", ...
    S.cumEpisodes, sum(hours), hours(1), strjoin(compose("%.2f", hours(2:end)), " + "));

%% Evaluation (TW1_evaluate, unmodified)
label = "M5 chunk " + chunk + " (N=1000, seed 0)";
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
    savefig(figEval(1), fullfile(P.results, "M5_evaluate_chunk" + chunk + ".fig"));
    exportgraphics(figEval(1), fullfile(P.results, "M5_evaluate_chunk" + chunk + ".png"), "Resolution", 200);
end
rmpath(rewardDir);      % back to the course rewardfun

%% Comparisons (95 % CI of the difference; worse/better = whole CI on one side)
Ref = load(fullfile(P.root, "results", "M2", "M2_evaluate_results.mat"), "results");
E4  = load(fullfile(P.root, "results", "M4", "M4_evaluate_" + variant + ".mat"), "R");
refs = struct("name", {"M4 agent time028crash5", "M2_agent_original", "trained15 (M0)"}, ...
              "succ", {E4.R.Nsuccess/N, Ref.results.original.Nsuccess/N, 0.989}, ...
              "time", {E4.R.MeanTime, Ref.results.original.MeanTime, 7.235}, ...
              "ci",   {E4.R.CI95, Ref.results.original.CI95, 0.063});
if chunk > 1
    E1 = load(fullfile(P.results, "M5_evaluate_chunk" + (chunk-1) + ".mat"), "R");
    refs(end+1) = struct("name", "M5 chunk " + (chunk-1), "succ", E1.R.Nsuccess/N, ...
                         "time", E1.R.MeanTime, "ci", E1.R.CI95);
end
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
% Assignment objective vs trained15 (refs(3)): lower mean time (whole CI below 0) and
% success at most 1 point below the baseline (>= 97.9 %, OPEN_QUESTIONS Q10)
fprintf("\nObjective vs trained15 (time significantly lower and success >= 97.9 %%): %d\n", ...
    (cmp(3).dTime + cmp(3).ciTime) < 0 && 100*p1 >= 97.9);
fprintf("Mean time vs trained15: %+.1f %% (assignment: -10 %% good, -20 %% excellent)\n", ...
    100*cmp(3).dTime/7.235);

%% Save
save(fullfile(P.results, "M5_evaluate_chunk" + chunk + ".mat"), "R", "N", "seed", "chunk", "cmp", "hours");
if bdIsLoaded("whrobot"), close_system("whrobot", 0); end
