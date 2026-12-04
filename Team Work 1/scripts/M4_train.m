%% M4_train.m
% SON - Team Work 1 - Milestone 4: train one agent with a redesigned reward, from scratch.
%
% Run through the logger (one run per reward variant), from a fresh MATLAB session:
%   m4Variant = "time028"; tw1_run_logged("M4_train", "results/M4/M4_train_time028_log.txt")
%
% Same as the M2/M3 reference (results/M2/M2_agent_original.mat): course agent and
% learning options (kept after M3), 5000 episodes, rng(0), M1 optimisations A + B.
% Only the reward changes: rewards/<variant>/rewardfun.m (a copy of the course
% rewardfun with one change) is put first on the MATLAB path during the training.
%   "time028": time term -0.28 per step instead of -0.14.
%   "crash10": crash term -10 instead of -2 (trained on Roberto's laptop, PROJECT_LOG M4):
%   m4Variant = "crash10"; tw1_run_logged("M4_train", "results/M4/M4_train_crash10_log.txt")
%   "time028crash10": both changes (-0.28 per step, crash -10); one change vs time028:
%   m4Variant = "time028crash10"; tw1_run_logged("M4_train", "results/M4/M4_train_time028crash10_log.txt")
%   "time028crash5": time -0.28 per step, crash -5 (Roberto's laptop, PROJECT_LOG M4):
%   m4Variant = "time028crash5"; tw1_run_logged("M4_train", "results/M4/M4_train_time028crash5_log.txt")
% Saves the trained agent and the training curve to results/M4/.
% Does not modify any course file.
%
% Prediction (written before training, 2026-12-03), time028 vs the M2 reference
% (98.8 %, 7.304 +/- 0.061 s):
%   - TW1_evaluate, N = 1000, seed 0, with its own reward (Q2): mean time to goal
%     0.3-0.8 s lower (6.5-7.0 s), and success at least 97 %;
%   - wall-clock about 7 h (5-11 h, depending on episode length).
%   Reasoning: arriving 1 s (4 steps) earlier is worth 1.12 instead of 0.56, so speed
%   is rewarded twice as much; the robot never goes above about 3 m/s (limit 5), so
%   there is room to accelerate. Risk: a crash becomes cheaper relative to a long
%   episode (M2_reward_analysis.md, conclusion 4): more early crashes, lower success.
%
% Prediction (written before training, 2026-12-03), crash10 vs the M2 reference
% (98.8 %, 7.304 +/- 0.061 s):
%   - TW1_evaluate, N = 1000, seed 0, with its own reward (Q2): success at least 98 %
%     (crashes at most as frequent as the reference's 1.2 %), and mean time to goal
%     similar or slower, 0 to +0.5 s;
%   - wall-clock on Roberto's laptop about 17-28 h (not comparable with Victor's).
%   Reasoning: an early crash now costs about -10, as much as a timeout (-6 to -12),
%   so the agent no longer gains by crashing rather than wandering
%   (M2_reward_analysis.md, conclusion 4); the speed incentive is unchanged and a
%   more cautious agent may be slower. Role: the safety lever to combine with
%   time028 if time028 crashes more. Trained on another machine: the result mixes
%   the reward change with a machine difference (PROJECT_LOG M4).
%
% Prediction (written before training, 2026-12-04), time028crash10 vs time028
% (80.0 %, 6.199 +/- 0.059 s) and trained15 (98.9 %, 7.235 +/- 0.063 s):
%   - TW1_evaluate, N = 1000, seed 0, with its own reward (Q2): success at least 97 %,
%     and mean time to goal between time028 and trained15 (6.2-7.0 s), so the
%     objective (time significantly lower than trained15, success >= 97.9 %) is
%     possible but not certain;
%   - wall-clock about 5-8 h.
%   Reasoning: time028 spent episodes 1000-3000 crashing after about 14 steps. With
%   time028 an early crash of 14 steps is worth at most -2 - 14*0.116 = -3.6 and a
%   25-step success at least 5 - 25*0.319 = -3.0: the worst success and an early
%   crash can be almost equal, so crashing early is a trap. With crash -10 the early
%   crash is at most -11.6, at least 8.6 below any 25-step success, while each step
%   still costs twice as much as with the course reward. Risk: a more cautious agent
%   loses part of time028's speed, or wanders until the timeout.
%
% Prediction (written before training, 2026-12-04), time028crash5 vs time028
% (80.0 %, 6.199 +/- 0.059 s) and trained15 (98.9 %, 7.235 +/- 0.063 s):
%   - TW1_evaluate, N = 1000, seed 0, with its own reward (Q2): success between
%     time028 and the reference (90-97 %), and mean time to goal 6.2-6.8 s; the
%     objective (success >= 97.9 %) is less likely than with time028crash10;
%   - wall-clock on Roberto's laptop about 3-8 h (not comparable with Victor's).
%   Reasoning: an early crash of 14 steps is worth at most -5 - 14*0.116 = -6.6, at
%   least 3.6 below a 25-step success (at least -3.0): the early-crash trap of
%   time028 is weaker but not closed. A 120-step timeout is worth at most
%   -120*0.116 = -13.9, below an early crash, so the wandering of crash10 should
%   not appear. Role: hedge for time028crash10 (same night, other laptop), in case
%   crash -10 makes the agent wander. Trained on another machine (PROJECT_LOG M4).

P = tw1_setup("M4");    % paths, Simulink cache folder, results/M4/
nEpisodes = 5000;       % same budget as M2 and M3
if ~exist("m4Variant", "var"), m4Variant = "time028"; end
variant   = string(m4Variant);                     % reward variant = folder in rewards/
rewardDir = fullfile(P.root, "rewards", variant);
assert(isfile(fullfile(rewardDir, "rewardfun.m")), "No rewardfun.m in rewards/%s", variant);
addpath(rewardDir);     % first on the path: shadows the course rewardfun
rng(0);                 % same seed as the reference: same initial weights and first starts
fprintf("Variant: %s | rewardfun used: %s\n", variant, which("rewardfun"));

%% Environment (as in trainDDPGrobot.mlx)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% M1 optimisation A: robot drawing off (in memory only; whrobot.slx is never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Agent (as in trainDDPGrobot.mlx; course learning options, kept after M3)
dt = 0.25;
opts = rlDDPGAgentOptions("SampleTime",dt,"ExperienceBufferLength",1e6,"MiniBatchSize",128, ...
    "MaxMiniBatchPerEpoch",100);
opts.NoiseOptions.StandardDeviation = 0.3;
agent = rlDDPGAgent(obsInfo,actInfo,opts);

learnopts = rlOptimizerOptions("LearnRate",5e-5,"GradientThreshold",10);
agent.AgentOptions.ActorOptimizerOptions = learnopts;
agent.AgentOptions.CriticOptimizerOptions = learnopts;

% check, printed in the log: the options really applied
fprintf("MaxMiniBatchPerEpoch = %d | LearnRate = %g | noise StandardDeviation = %g\n", ...
    agent.AgentOptions.MaxMiniBatchPerEpoch, agent.AgentOptions.ActorOptimizerOptions.LearnRate, ...
    agent.AgentOptions.NoiseOptions.StandardDeviation);

%% Training (as in M3_train.m: stop by episode count; A + B), timed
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

%% Summary and save
nDone = numel(info.EpisodeSteps);
fprintf("\n=== Training: %s ===\n", variant);
fprintf("  Episodes run                    %d\n", nDone);
fprintf("  Agent steps run                 %d\n", sum(info.EpisodeSteps));
fprintf("  Wall-clock time                 %.1f min (%.1f episodes/min)\n", wallTime/60, nDone/(wallTime/60));
fprintf("  Mean reward, last 100 episodes  %.2f\n", mean(info.EpisodeReward(max(1, end-99):end)));

curve = struct("episodeReward",info.EpisodeReward, "episodeSteps",info.EpisodeSteps, ...
    "averageReward",info.AverageReward);
save(fullfile(P.results, "M4_agent_" + variant + ".mat"), ...
    "agent", "curve", "variant", "nEpisodes", "wallTime");

rmpath(rewardDir);            % back to the course rewardfun
close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged