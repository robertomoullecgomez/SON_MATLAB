%% M3_train.m
% SON - Team Work 1 - Milestone 3: train one sweep variant from scratch.
%
% Run through the logger, one run per variant. The variant is chosen with m3Variant
% (default "mb30"). Plan B (OPEN_QUESTIONS Q13): both variants one after the other,
% from a fresh MATLAB session, in one command line:
%   m3Variant = "lr1e4"; try, tw1_run_logged("M3_train", "results/M3/M3_train_lr1e4_log.txt"); catch, end; m3Variant = "noise01"; tw1_run_logged("M3_train", "results/M3/M3_train_noise01_log.txt")
%
% Same as scripts/M2_train.m with the original course rewardfun (the reference
% agent results/M2/M2_agent_original.mat), except ONE factor per variant:
%   "mb30":    MaxMiniBatchPerEpoch = 30 instead of the default 100 (Q13);
%   "lr1e4":   actor and critic learning rate 1e-4 instead of 5e-5;
%   "noise01": exploration noise standard deviation 0.1 instead of 0.3.
% Saves the trained agent and the training curve to results/M3/.
% Does not modify any course file.
%
% Prediction (written before training, 2026-12-01), mb30 vs the M2 reference:
%   - wall-clock time: 1.5-3 h (reference: 7.0 h in a fresh session);
%   - TW1_evaluate, N = 1000, seed 0: success within 2 points of 98.8 %, and
%     mean time to goal within +/-0.3 s of 7.304 s; i.e. not significantly
%     worse, so the variant can be adopted for the rest of the work.
%   Reasoning: one gradient step per environment step is the standard DDPG
%   ratio; fewer updates per episode may slow learning a little, but 5000
%   episodes should still be enough (the reference was still improving at
%   episode 5000, so this is the main risk).
%
% Prediction (written before training, 2026-12-01), lr1e4 vs the M2 reference:
%   - wall-clock time: about 7 h (same learning cost per episode as the reference);
%   - TW1_evaluate, N = 1000, seed 0: mean time to goal 0.1-0.4 s lower than
%     7.304 s, and success at least 97 %.
%   Reasoning: mb30 showed that progress follows the number of gradient steps,
%   and the reference was still improving at episode 5000; larger steps should
%   get further in the same budget. Risk: larger steps make training less stable
%   (the reference already collapsed around episodes 3000-3500): lower success.
%
% Prediction (written before training, 2026-12-01), noise01 vs the M2 reference:
%   - wall-clock time: about 7 h;
%   - TW1_evaluate, N = 1000, seed 0: success at least 97 %, and mean time to
%     goal within +/-0.3 s of 7.304 s (no significant change).
%   Reasoning: the evaluation runs without noise; less noise makes the training
%   episodes closer to the evaluated policy, which may help the final refinement,
%   but less exploration may find good behaviour later. Risk: too little
%   exploration, the agent settles on a worse behaviour (lower success).

P = tw1_setup("M3");    % paths, Simulink cache folder, results/M3/
nEpisodes = 5000;       % training budget (same for every M3 variant)
if ~exist("m3Variant", "var"), m3Variant = "mb30"; end
variant = string(m3Variant);   % M3 variant name (used in the file names)
switch variant          % course values: MaxMiniBatchPerEpoch 100, LearnRate 5e-5, noise std 0.3
    case "mb30",    maxMiniBatch = 30;  learnRate = 5e-5; noiseStd = 0.3;
    case "lr1e4",   maxMiniBatch = 100; learnRate = 1e-4; noiseStd = 0.3;
    case "noise01", maxMiniBatch = 100; learnRate = 5e-5; noiseStd = 0.1;
    otherwise, error("M3_train:variant", "Unknown variant %s", variant);
end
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

%% Agent (as in trainDDPGrobot.mlx), created from scratch; one factor changes per variant
dt = 0.25;
opts = rlDDPGAgentOptions("SampleTime",dt,"ExperienceBufferLength",1e6,"MiniBatchSize",128, ...
    "MaxMiniBatchPerEpoch",maxMiniBatch);
opts.NoiseOptions.StandardDeviation = noiseStd;
agent = rlDDPGAgent(obsInfo,actInfo,opts);

learnopts = rlOptimizerOptions("LearnRate",learnRate,"GradientThreshold",10);
agent.AgentOptions.ActorOptimizerOptions = learnopts;
agent.AgentOptions.CriticOptimizerOptions = learnopts;

% check, printed in the log: the options really applied
fprintf("MaxMiniBatchPerEpoch = %d | LearningFrequency = %d | NumEpoch = %d\n", ...
    agent.AgentOptions.MaxMiniBatchPerEpoch, agent.AgentOptions.LearningFrequency, ...
    agent.AgentOptions.NumEpoch);
fprintf("LearnRate = %g | noise: %s, StandardDeviation = %g\n", ...
    agent.AgentOptions.ActorOptimizerOptions.LearnRate, ...
    class(agent.AgentOptions.NoiseOptions), agent.AgentOptions.NoiseOptions.StandardDeviation);

%% Training (as in M2_train.m: stop by episode count; A + B), timed
maxsteps = round(30/dt);   % 30 s = 120 agent steps
trainOpts = rlTrainingOptions( ...
    "MaxStepsPerEpisode",maxsteps, ...
    "MaxEpisodes",nEpisodes, ...
    "Plots","none", ...                            % M1 optimisation B
    "ScoreAveragingWindowLength",50, ...
    "StopTrainingCriteria","EpisodeCount", ...     % same budget for every variant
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
save(fullfile(P.results, "M3_agent_" + variant + ".mat"), ...
    "agent", "curve", "variant", "maxMiniBatch", "learnRate", "noiseStd", "nEpisodes", "wallTime");

close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged