%% M5x_evaluate.m
% SON - Team Work 1 - Milestone 5, improvement plan: evaluate the snapshots of an M5x run
% (M5x_train.m). Selection on seed 1, report on seed 0, so that choosing the best of five
% snapshots does not inflate the reported result (propuestas_mejora_roberto.md, section 6).
%
% Run through the logger (no fresh session needed):
%   1) reference, once:  m5xRun = "chunk2"; m5xSeed = 1;
%                        tw1_run_logged("M5x_evaluate", "results/M5/M5x_chunk2_seed1_log.txt")
%   2) selection:        m5xRun = "noise01"; m5xSeed = 1;
%                        tw1_run_logged("M5x_evaluate", "results/M5/M5x_noise01_seed1_log.txt")
%   3) report:           m5xRun = "noise01"; m5xSeed = 0;
%                        tw1_run_logged("M5x_evaluate", "results/M5/M5x_noise01_seed0_log.txt")
% Seed 1 evaluates the 5 snapshots (no figure) and selects the one with the lowest mean
% time among those with success >= 98.3 %. Seed 0 evaluates only the selected snapshot
% (read from the seed 1 file), with the figure, and prints the adoption rule: significantly
% faster than chunk 2 on seed 0 (95 % CI of the difference, Q3) and success >= 98.3 %.
% TW1_evaluate unmodified, N = 1000, with the run's own reward first on the path (Q2).
% Round 2 runs (time035noise01, noise01lr; decided 2026-12-08) are compared with noise01
% snapshot 5, the final agent after round 1, and adopted with success >= 97.9 % on seed 0
% (professor's confirmation, Q10); selection on seed 1 keeps >= 98.3 %. Round 1 runs keep
% their rule (chunk 2, 98.3 %).
% Writes only to results/M5/.

P = tw1_setup("M5");    % paths, Simulink cache folder, results/M5/
N = 1000;               % assignment: N = 1000 for anything reported
minSucc = 98.3;         % selection on seed 1 (and adoption in round 1): 99.3 % minus 1 point
if ~exist("m5xRun", "var") || ~exist("m5xSeed", "var"), error("Set m5xRun and m5xSeed first (see the header)."); end
runName = string(m5xRun);
seed    = double(m5xSeed);
assert(ismember(seed, [0 1]), "m5xSeed must be 1 (selection) or 0 (report).");
round2 = ismember(runName, ["time035noise01", "noise01lr"]);
if round2
    refName = "noise01 snap 5"; adoptSucc = 97.9;   % our baseline 98.9 % minus 1 (Q10)
    prevHours = containers.Map(["time035noise01", "noise01lr"], {9.06, 2.60}); % round 1 run it starts from
    prevText = sprintf("18.08 h of chunk 2 + %.2f h of round 1", prevHours(char(runName)));
else
    refName = "chunk 2"; adoptSucc = minSucc;
    prevText = "18.08 h of chunk 2";
end

%% Which agents to evaluate
if runName == "chunk2"
    assert(seed == 1, "Chunk 2 on seed 0 is already in M5_evaluate_chunk2.mat.");
    files = fullfile(P.results, "M5_agent_chunk2.mat");
    snaps = 0;                                         % 0 = chunk 2 itself
elseif seed == 1
    snaps = 1:5;
    files = fullfile(P.results, "M5x_" + runName + "_snap" + snaps + ".mat");
else
    Sel = load(fullfile(P.results, "M5x_" + runName + "_seed1.mat"), "selected");
    assert(~isnan(Sel.selected), "No snapshot met success >= %.1f %% on seed 1: nothing to report.", minSucc);
    snaps = Sel.selected;
    files = fullfile(P.results, "M5x_" + runName + "_snap" + snaps + ".mat");
end

%% Evaluation (TW1_evaluate, unmodified), each agent with its own reward (Q2)
res = struct("snap", {}, "succ", {}, "time", {}, "ci", {}, "cum", {}, "hours", {});
for k = 1:numel(files)
    S = load(files(k));
    if runName == "chunk2", variant = "time028crash5"; else, variant = S.variant; end
    rewardDir = fullfile(P.root, "rewards", variant);
    addpath(rewardDir);
    fprintf("\n=== %s | rewardfun used: %s ===\n", files(k), which("rewardfun"));
    label = "M5x " + runName + " snap " + snaps(k) + " (N=1000, seed " + seed + ")";
    close all force
    R = TW1_evaluate(S.agent, N, "Seed", seed, "Plot", seed == 0, "Label", label);
    rmpath(rewardDir);                                 % back to the course rewardfun
    res(k).snap = snaps(k); res(k).succ = 100*R.Nsuccess/N;
    res(k).time = R.MeanTime; res(k).ci = R.CI95;
    res(k).cum = S.cumEpisodes; res(k).hours = S.wallTime/3600;
    fprintf("  Snapshot %d (%d episodes): success %.1f %%, mean time %.3f +/- %.3f s\n", ...
        snaps(k), S.cumEpisodes, res(k).succ, R.MeanTime, R.CI95);
end

%% Reference: chunk 2 on the same seed
if seed == 1
    if runName == "chunk2"
        save(fullfile(P.results, "M5x_chunk2_seed1.mat"), "res", "N", "seed");
        if bdIsLoaded("whrobot"), close_system("whrobot", 0); end
        return
    end
    if round2
        C = load(fullfile(P.results, "M5x_noise01_seed1.mat"), "res");
        c = C.res([C.res.snap] == 5);
    else
        C = load(fullfile(P.results, "M5x_chunk2_seed1.mat"), "res");
        c = C.res;
    end
    ref = struct("succ", c.succ, "time", c.time, "ci", c.ci);
elseif round2
    C = load(fullfile(P.results, "M5x_noise01_seed0.mat"), "res");
    ref = struct("succ", C.res(1).succ, "time", C.res(1).time, "ci", C.res(1).ci);
else
    C = load(fullfile(P.results, "M5_evaluate_chunk2.mat"), "R");
    ref = struct("succ", 100*C.R.Nsuccess/N, "time", C.R.MeanTime, "ci", C.R.CI95);
end
fprintf("\n%s on seed %d: success %.1f %%, mean time %.3f +/- %.3f s\n", refName, seed, ref.succ, ref.time, ref.ci);
for k = 1:numel(res)
    dTime = res(k).time - ref.time; ciTime = sqrt(res(k).ci^2 + ref.ci^2);
    fprintf("  Snapshot %d vs %s: %+.3f +/- %.3f s (significantly lower: %d) | success %+.1f points\n", ...
        res(k).snap, refName, dTime, ciTime, (dTime + ciTime) < 0, res(k).succ - ref.succ);
    res(k).dTime = dTime; res(k).ciTime = ciTime;
end

%% Seed 1: selection (rule fixed before training)
if seed == 1
    ok = [res.succ] >= minSucc;
    selected = NaN;
    if any(ok)
        t = [res.time]; t(~ok) = Inf;
        [~, i] = min(t); selected = res(i).snap;
    end
    fprintf("\nSelected snapshot (lowest mean time with success >= %.1f %% on seed 1): %d\n", minSucc, selected);
    save(fullfile(P.results, "M5x_" + runName + "_seed1.mat"), "res", "selected", "N", "seed", "minSucc");
end

%% Seed 0: report and adoption rule
if seed == 0
    r = res(1);
    adopted = (r.dTime + r.ciTime) < 0 && r.succ >= adoptSucc;
    fprintf("\nAdoption rule (significantly faster than %s and success >= %.1f %%): %d\n", refName, adoptSucc, adopted);
    fprintf("Mean time vs trained15 (7.235 s): %+.1f %% (assignment: -10 %% good, -20 %% excellent)\n", ...
        100*(r.time - 7.235)/7.235);
    fprintf("Training cost: %d episodes; this run %.2f h on top of the %s\n", r.cum, r.hours, prevText);
    figEval = findall(0, "Type", "figure", "Name", "TW1 evaluation - " + "M5x " + runName + " snap " + r.snap + " (N=1000, seed 0)");
    if ~isempty(figEval)
        savefig(figEval(1), fullfile(P.results, "M5x_" + runName + "_seed0.fig"));
        exportgraphics(figEval(1), fullfile(P.results, "M5x_" + runName + "_seed0.png"), "Resolution", 200);
    end
    save(fullfile(P.results, "M5x_" + runName + "_seed0.mat"), "res", "adopted", "N", "seed", "minSucc", "adoptSucc", "refName");
end
if bdIsLoaded("whrobot"), close_system("whrobot", 0); end
