%% M5x_train.m
% SON - Team Work 1 - Milestone 5, improvement plan (propuestas_mejora_roberto.md, adopted
% by the team on 2026-12-08; PROJECT_LOG M5). Continues the final M5 agent (chunk 2,
% 15 000 episodes, 98.6 %, 6.221 +/- 0.042 s) with ONE change per run, for 5000 episodes
% in 5 blocks of 1000. After each block it saves a snapshot of the agent (without buffer);
% the snapshot to report is selected on seed 1 and reported on seed 0 (M5x_evaluate.m).
%
% Run through the logger, from a fresh MATLAB session, laptop idle and plugged in:
%   m5xRun = "time035crash625"; tw1_run_logged("M5x_train", "results/M5/M5x_time035crash625_train_log.txt")
%   m5xRun = "noise01";         tw1_run_logged("M5x_train", "results/M5/M5x_noise01_train_log.txt")
%   m5xRun = "time035noise01";  tw1_run_logged("M5x_train", "results/M5/M5x_time035noise01_train_log.txt")
%   m5xRun = "noise01lr";       tw1_run_logged("M5x_train", "results/M5/M5x_noise01lr_train_log.txt")
% Round 2 runs are added to the table below, with their prediction, before they are trained.
%
% Runs (each one change with respect to its starting agent):
%   time035crash625 (round 1, Victor): reward time -0.35 / crash -6.25 (both x 1.25).
%       The reward changes, so the saved buffer (old rewards) is NOT used: it starts from
%       M5_agent_chunk2.mat (saved without buffer) with NumWarmStartSteps = 10000, as chunk 1.
%   noise01 (round 1, Roberto): exploration noise StandardDeviation 0.3 -> 0.1, same reward;
%       starts from M5_agent_chunk2_buffer.mat (buffer of 350 816 experiences).
%   time035noise01 (round 2, Victor): time035crash625 snapshot 5 (M5x_time035crash625_buffer.mat,
%       same reward, buffer kept) with exploration noise 0.3 -> 0.1 (the change that worked in noise01).
%   noise01lr (round 2, Roberto): noise01 snapshot 5 (M5x_noise01_buffer.mat, buffer kept) with
%       the actor and critic learning rates 5e-5 -> 2.5e-5.
% Files (results/M5/): M5x_<run>_snap<b>.mat (b = 1..5, agent without buffer, cumulative
% 15 000 + 1000 b episodes) and M5x_<run>_buffer.mat (agent with buffer, after block 5,
% for round 2; committed only if < 100 MB). Writes only to results/M5/; no course file is
% modified.
%
% Predictions (written before training, 2026-12-08; propuestas_mejora_roberto.md, section 3),
% best snapshot vs chunk 2, mean time to goal (N = 1000):
%   time035crash625: -0.15 to -0.25 s (5.97-6.07 s, -16 % to -17.5 % vs trained15);
%       about 50 % chance of meeting the rule; risk: more crashes; wall-clock 6-7 h (Victor).
%   noise01: -0.05 to -0.15 s (6.07-6.17 s, -14.7 % to -16 %); about 50 % chance; low risk;
%       wall-clock 4-6 h (Roberto).
% Rule fixed before training: a run is adopted only if its selected snapshot (lowest mean
% time on seed 1 among snapshots with success >= 98.3 % on seed 1) is, on seed 0,
% significantly faster than chunk 2 (CI of the difference, Q3) and has success >= 98.3 %.
% Otherwise chunk 2 stays the final agent. The 15 000-episode agent (chunk 2) stays the
% main result; any adopted agent is reported with its extra episodes and hours.
%
% Round 2 (decided 2026-12-08 after round 1: noise01 adopted, 98.5 %, 6.090 +/- 0.041 s on
% seed 0; branch "both improve" of the tree, because the professor confirmed the 97.9 %
% limit, OPEN_QUESTIONS Q10; PROJECT_LOG M5). Predictions (written before training,
% 2026-12-08), selected snapshot vs noise01 snapshot 5 on seed 0:
%   time035noise01: mean time -0.03 to -0.12 s (about 5.97-6.06 s, -16.2 % to -17.5 % vs
%       trained15); success 97.5-98.5 % (time035crash625 had 98.0 %; lower noise did not
%       cost success in noise01); about 35 % chance of adoption; wall-clock 6-9 h (Victor).
%   noise01lr: mean time -0.03 to -0.10 s (about 5.99-6.06 s); success about 98.5 %; about
%       40 % chance of adoption; wall-clock 2.5-3.5 h (Roberto).
% Rule for round 2, fixed before training: selection on seed 1 as in round 1 (success
% >= 98.3 %); adopted only if, on seed 0, significantly faster than noise01 snapshot 5 (the
% current final agent; CI of the difference, Q3) and success >= 97.9 % (Q10). If both are
% adopted, the faster on seed 0 is the final agent. Results frozen on 2026-12-10 at midday.

P = tw1_setup("M5");    % paths, Simulink cache folder, results/M5/
nBlocks = 5; blockEpisodes = 1000;
if ~exist("m5xRun", "var"), error("Set m5xRun first (see the header)."); end
runName = string(m5xRun);

%% Run table (one change per run; see the header)
noise = []; warmStart = []; lr = [];         % [] = keep the starting agent's value
switch runName
    case "time035crash625"
        variant = "time035crash625";
        src = fullfile(P.results, "M5_agent_chunk2.mat");          % no buffer: new reward
        warmStart = 10000;
        rngSeed = 11;
    case "noise01"
        variant = "time028crash5";
        src = fullfile(P.results, "M5_agent_chunk2_buffer.mat");   % same reward: keep buffer
        noise = 0.1;
        rngSeed = 12;
    case "time035noise01"
        variant = "time035crash625";
        src = fullfile(P.results, "M5x_time035crash625_buffer.mat"); % same reward: keep buffer
        noise = 0.1;
        rngSeed = 21;
    case "noise01lr"
        variant = "time028crash5";
        src = fullfile(P.results, "M5x_noise01_buffer.mat");        % same reward: keep buffer
        lr = 2.5e-5;
        rngSeed = 22;
    otherwise
        error("Unknown run %s (add it to the run table first).", runName);
end
rewardDir = fullfile(P.root, "rewards", variant);
assert(isfile(fullfile(rewardDir, "rewardfun.m")), "No rewardfun.m in rewards/%s", variant);
addpath(rewardDir);     % first on the path: shadows the course rewardfun
rng(rngSeed);           % reproducible starting positions, different from the M5 chunks
fprintf("Run: %s | reward: %s | rewardfun used: %s\n", runName, variant, which("rewardfun"));

%% Environment (as in M5_train.m)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% M1 optimisation A: robot drawing off (in memory only; whrobot.slx is never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Agent: the starting agent, with the run's one change
S = load(src);
agent = S.agent;
startEpisodes = S.cumEpisodes;              % 15 000 for chunk 2, 20 000 for round 1 runs
if ~isempty(noise),     agent.AgentOptions.NoiseOptions.StandardDeviation = noise; end
if ~isempty(warmStart), agent.AgentOptions.NumWarmStartSteps = warmStart;          end
if ~isempty(lr)                             % as the course sets them (M3_train.m): both
    agent.AgentOptions.ActorOptimizerOptions.LearnRate  = lr;
    agent.AgentOptions.CriticOptimizerOptions.LearnRate = lr;
end

% check, printed in the log: what the run starts from and the options really applied
fprintf("Starting agent: %s (%d episodes)\n", src, startEpisodes);
fprintf("Experience buffer at start: %d | NumWarmStartSteps = %d\n", ...
    agent.ExperienceBuffer.Length, agent.AgentOptions.NumWarmStartSteps);
fprintf("MaxMiniBatchPerEpoch = %d | LearnRate actor %g, critic %g | noise StandardDeviation = %g\n", ...
    agent.AgentOptions.MaxMiniBatchPerEpoch, agent.AgentOptions.ActorOptimizerOptions.LearnRate, ...
    agent.AgentOptions.CriticOptimizerOptions.LearnRate, agent.AgentOptions.NoiseOptions.StandardDeviation);

%% Training in blocks of 1000 episodes (as M5_train.m: stop by episode count; A + B)
dt = 0.25;
maxsteps = round(30/dt);   % 30 s = 120 agent steps
trainOpts = rlTrainingOptions( ...
    "MaxStepsPerEpisode",maxsteps, ...
    "MaxEpisodes",blockEpisodes, ...
    "Plots","none", ...                            % M1 optimisation B
    "ScoreAveragingWindowLength",50, ...
    "StopTrainingCriteria","EpisodeCount", ...
    "StopTrainingValue",blockEpisodes);

curve = struct("episodeReward",[], "episodeSteps",[]);
wallTime = 0;
for b = 1:nBlocks
    tStart = tic;
    info = train(agent, env, trainOpts);
    wallTime = wallTime + toc(tStart);
    curve.episodeReward = [curve.episodeReward; info.EpisodeReward(:)];
    curve.episodeSteps  = [curve.episodeSteps;  info.EpisodeSteps(:)];
    cumEpisodes = startEpisodes + numel(curve.episodeSteps);

    % snapshot without buffer (evaluation and git)
    agent.AgentOptions.SaveExperienceBufferWithAgent = false;
    fSnap = fullfile(P.results, "M5x_" + runName + "_snap" + b + ".mat");
    save(fSnap, "agent", "curve", "runName", "variant", "b", "cumEpisodes", "wallTime", "src");
    fprintf("Block %d: %d episodes (cumulative %d), %.1f min so far, mean reward last 100 %.2f, buffer %d | saved %s\n", ...
        b, numel(info.EpisodeSteps), cumEpisodes, wallTime/60, ...
        mean(info.EpisodeReward(max(1, end-99):end)), agent.ExperienceBuffer.Length, "M5x_" + runName + "_snap" + b + ".mat");
end

%% Summary
nDone = numel(curve.episodeSteps);
fprintf("\n=== Training: M5x %s ===\n", runName);
fprintf("  Episodes run                    %d (cumulative %d)\n", nDone, cumEpisodes);
fprintf("  Agent steps run                 %d\n", sum(curve.episodeSteps));
fprintf("  Wall-clock time                 %.1f min (%.1f episodes/min)\n", wallTime/60, nDone/(wallTime/60));

%% Save the final agent with its buffer (round 2)
agent.AgentOptions.SaveExperienceBufferWithAgent = true;
fBuf = fullfile(P.results, "M5x_" + runName + "_buffer.mat");
save(fBuf, "agent", "curve", "runName", "variant", "b", "cumEpisodes", "wallTime", "src");
B = load(fBuf);
fprintf("  Saved: %s, buffer %d experiences, %.0f MB\n", "M5x_" + runName + "_buffer.mat", ...
    B.agent.ExperienceBuffer.Length, dir(fBuf).bytes/1e6);

rmpath(rewardDir);            % back to the course rewardfun
close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged
