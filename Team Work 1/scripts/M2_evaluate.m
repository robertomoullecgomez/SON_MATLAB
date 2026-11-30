%% M2_evaluate.m
% SON - Team Work 1 - Milestone 2: evaluate the two agents trained in M2.
%
% Run through the logger, from a fresh MATLAB session:
%   tw1_run_logged("M2_evaluate", "results/M2/M2_evaluate_log.txt")
%
% Each agent is evaluated with TW1_evaluate (unmodified), N = 1000, seed 0 (same as the
% M0 baseline), with the reward it was trained with (OPEN_QUESTIONS Q2; the terminal-reward
% sign check for the fixed reward is in PROJECT_LOG, 2026-11-26).
% Prediction: see M2_reward_analysis.md (written before training).
% Writes only to results/M2/. Does not modify any course file.

P = tw1_setup("M2");    % paths, Simulink cache folder, results/M2/
N    = 1000;            % assignment: N = 1000 for anything reported
seed = 0;               % same seed as the M0 baseline
variants = ["original", "sign_fixed"];

results = struct();
for v = variants
    %% Reward used by the model: the one the agent was trained with (Q2)
    if v == "sign_fixed"
        addpath(fullfile(P.root, "rewards", "sign_fixed"));   % shadows the course rewardfun
    end
    fprintf("\n=== Agent: %s | rewardfun used: %s ===\n", v, which("rewardfun"));

    %% Evaluation (TW1_evaluate, unmodified)
    S = load(fullfile(P.results, "M2_agent_" + v + ".mat"), "agent");
    label = "M2 " + v + " (N=1000, seed 0)";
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
        savefig(figEval(1), fullfile(P.results, "M2_evaluate_" + v + ".fig"));
        exportgraphics(figEval(1), fullfile(P.results, "M2_evaluate_" + v + ".png"), "Resolution", 200);
    end

    results.(v) = R;
    if v == "sign_fixed"
        rmpath(fullfile(P.root, "rewards", "sign_fixed"));   % back to the course rewardfun
    end
end

%% Reference: baseline trained15, M0 (same TW1_evaluate, N = 1000, seed 0)
fprintf("\nReference trained15 (M0): success 98.9 %%, mean time 7.235 +/- 0.063 s, penalised 7.486 s\n");

%% Save
save(fullfile(P.results, "M2_evaluate_results.mat"), "results", "N", "seed");