%% M5_train.m
% SON - Team Work 1 - Milestone 5: final long training. Continues the M4 agent
% (reward time028crash5: time term -0.28, crash term -5; results/M4/M4_agent_time028crash5.mat,
% 5000 episodes on Roberto's laptop) with the same reward and the course agent options,
% in chunks of 5000 episodes (PROJECT_LOG M5, plan of 2026-12-06).
%
% Run through the logger, from a fresh MATLAB session, laptop idle and plugged in:
%   m5Chunk = 1; tw1_run_logged("M5_train", "results/M5/M5_train_chunk1_log.txt")
%   m5Chunk = 2; tw1_run_logged("M5_train", "results/M5/M5_train_chunk2_log.txt")   (only if decided)
%
% Chunk 1 starts from the M4 agent, which was saved without its experience buffer
% (Length 0, checked 2026-12-06). With an empty buffer the agent would make 100 updates
% per episode on a few hundred samples and could spoil a good policy, so
% NumWarmStartSteps = 10000: it first fills the buffer with about 10 000 steps (about
% 350 episodes) of its current behaviour, and only then learns. Each chunk saves two files:
%   M5_agent_chunk<k>.mat         agent without buffer (small: evaluation and git);
%   M5_agent_chunk<k>_buffer.mat  agent with its buffer (SaveExperienceBufferWithAgent),
%                                 used by the next chunk; committed only if < 100 MB.
% Cumulative training: 5000 episodes (M4) + 5000 per chunk.
% Writes only to results/M5/. Does not modify any course file.
%
% Prediction (written before training, 2026-12-06), chunk 1 (10 000 episodes in total)
% vs the M4 agent (98.2 %, 6.645 +/- 0.056 s) and trained15 (98.9 %, 7.235 +/- 0.063 s):
%   - TW1_evaluate, N = 1000, seed 0, reward time028crash5 (Q2): success still
%     >= 97.9 % (objective kept) and mean time to goal 6.3-6.9 s, i.e. no significant
%     change from the M4 agent is the most likely outcome; -10 % vs trained15 (6.51 s
%     or less) is possible but not expected;
%   - wall-clock about 4.5-6 h on Victor's laptop (5000 episodes of about 30 steps,
%     as time028: 4.7 h, plus the warm-up).
%   Reasoning: the M4 curve was still moving at episode 5000 (steps per episode 28 -> 34
%   from episode 3500), so more training changes the agent, but the direction is not
%   known: it can refine the route (faster) or drift towards caution (slower), as
%   time028crash10 did. Risks: a dip at the start of learning (new buffer), and drift.
%   Rule fixed before training: the final M5 agent is chunk 2 if it is run and is not
%   significantly worse than chunk 1 (CI of the difference, Q3); otherwise chunk 1;
%   if chunk 1 is significantly worse than the M4 agent, the M4 agent is reported.
% Prediction (written before training, 2026-12-06), chunk 2 (15 000 episodes in total)
% vs chunk 1 (98.5 %, 6.359 +/- 0.047 s): success >= 97.9 % and mean time 6.1-6.5 s;
% no significant change from chunk 1 is the most likely outcome (chunk 1 gained 0.29 s,
% and gains usually shrink with more training); wall-clock 6.5-7.5 h (chunk 1: 6.9 h).
% It starts from M5_agent_chunk1_buffer.mat (buffer 178 887 experiences, so the warm-up
% of 10 000 steps is already met and learning starts at once). Risk: drift towards caution.

P = tw1_setup("M5");    % paths, Simulink cache folder, results/M5/
nEpisodes = 5000;       % episodes per chunk
if ~exist("m5Chunk", "var"), m5Chunk = 1; end
chunk     = double(m5Chunk);
variant   = "time028crash5";                       % the M4 reward (PROJECT_LOG M4)
rewardDir = fullfile(P.root, "rewards", variant);
assert(isfile(fullfile(rewardDir, "rewardfun.m")), "No rewardfun.m in rewards/%s", variant);
addpath(rewardDir);     % first on the path: shadows the course rewardfun
rng(chunk);             % reproducible starting positions; not M4's rng(0) sequence again
fprintf("Chunk: %d | reward: %s | rewardfun used: %s\n", chunk, variant, which("rewardfun"));

%% Environment (as in M4_train.m)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% M1 optimisation A: robot drawing off (in memory only; whrobot.slx is never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Agent: continue the previous one (weights and options kept)
if chunk == 1
    src = fullfile(P.root, "results", "M4", "M4_agent_" + variant + ".mat");
else
    src = fullfile(P.results, "M5_agent_chunk" + (chunk-1) + "_buffer.mat");
end
S = load(src);
agent = S.agent;
if chunk == 1
    agent.AgentOptions.NumWarmStartSteps = 10000;  % empty buffer: fill it before learning
end
agent.AgentOptions.SaveExperienceBufferWithAgent = true;

% check, printed in the log: what the chunk starts from and the options really applied
fprintf("Starting agent: %s\n", src);
fprintf("Experience buffer at start: %d | NumWarmStartSteps = %d\n", ...
    agent.ExperienceBuffer.Length, agent.AgentOptions.NumWarmStartSteps);
fprintf("MaxMiniBatchPerEpoch = %d | LearnRate = %g | noise StandardDeviation = %g\n", ...
    agent.AgentOptions.MaxMiniBatchPerEpoch, agent.AgentOptions.ActorOptimizerOptions.LearnRate, ...
    agent.AgentOptions.NoiseOptions.StandardDeviation);

%% Training (as in M4_train.m: stop by episode count; A + B), timed
dt = 0.25;
maxsteps = round(30/dt);   % 30 s = 120 agent steps
trainOpts = rlTrainingOptions( ...
    "MaxStepsPerEpisode",maxsteps, ...
    "MaxEpisodes",nEpisodes, ...
    "Plots","none", ...                            % M1 optimisation B
    "ScoreAveragingWindowLength",50, ...
    "StopTrainingCriteria","EpisodeCount", ...
    "StopTrainingValue",nEpisodes);

tStart = tic;
info = train(agent, env, trainOpts);
wallTime = toc(tStart);

%% Summary
nDone = numel(info.EpisodeSteps);
cumEpisodes = 5000 + (chunk-1)*nEpisodes + nDone;
fprintf("\n=== Training: M5 chunk %d (%s) ===\n", chunk, variant);
fprintf("  Episodes run                    %d (cumulative %d)\n", nDone, cumEpisodes);
fprintf("  Agent steps run                 %d\n", sum(info.EpisodeSteps));
fprintf("  Wall-clock time                 %.1f min (%.1f episodes/min)\n", wallTime/60, nDone/(wallTime/60));
fprintf("  Mean reward, last 100 episodes  %.2f\n", mean(info.EpisodeReward(max(1, end-99):end)));

%% Save: with buffer (next chunk), then without buffer (evaluation and git)
curve = struct("episodeReward",info.EpisodeReward, "episodeSteps",info.EpisodeSteps, ...
    "averageReward",info.AverageReward);
fBuf = fullfile(P.results, "M5_agent_chunk" + chunk + "_buffer.mat");
fAg  = fullfile(P.results, "M5_agent_chunk" + chunk + ".mat");
save(fBuf, "agent", "curve", "chunk", "nEpisodes", "cumEpisodes", "wallTime", "src");
agent.AgentOptions.SaveExperienceBufferWithAgent = false;
save(fAg, "agent", "curve", "chunk", "nEpisodes", "cumEpisodes", "wallTime", "src");

% check, printed in the log: the buffer really is in the file
B = load(fBuf);
fprintf("  Saved: %s, buffer %d experiences, %.0f MB\n", "M5_agent_chunk" + chunk + "_buffer.mat", ...
    B.agent.ExperienceBuffer.Length, dir(fBuf).bytes/1e6);
fprintf("  Saved: %s, %.1f MB\n", "M5_agent_chunk" + chunk + ".mat", dir(fAg).bytes/1e6);

rmpath(rewardDir);            % back to the course rewardfun
close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged
