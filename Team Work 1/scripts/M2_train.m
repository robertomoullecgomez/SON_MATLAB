%% M2_train.m
% SON - Team Work 1 - Milestone 2: train an agent from scratch with a chosen reward.
%
% Run through the logger (one run per reward variant), e.g.:
%   tw1_run_logged("M2_train", "results/M2/M2_train_original_log.txt")
%
% Same environment, agent and training options as trainDDPGrobot.mlx, except:
%   - MaxEpisodes = nEpisodes and the training stops only by episode count (the
%     course also stops at average reward 2.5, which would give the two reward
%     variants different budgets);
%   - M1 configuration A + B (robot drawing off in memory only, no progress window).
% Saves the trained agent and the training curve to results/M2/.
% Prediction: see M2_reward_analysis.md (written before training).
% Does not modify any course file.

P = tw1_setup("M2");    % paths, Simulink cache folder, results/M2/
rewardVariant = "original";   % "original" (course rewardfun) or "sign_fixed" (M2 change)
nEpisodes = 5000;       % training budget (M2 decision, PROJECT_LOG)
rng(0);                 % same seed for both variants: same initial weights and first starts

if rewardVariant == "sign_fixed"
    addpath(fullfile(P.root, "rewards", "sign_fixed"));   % first on the path: shadows the course rewardfun
end
fprintf("Reward variant: %s | rewardfun used: %s\n", rewardVariant, which("rewardfun"));

%% Environment (as in trainDDPGrobot.mlx)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% M1 optimisation A: robot drawing off (in memory only; whrobot.slx is never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Agent (as in trainDDPGrobot.mlx), created from scratch
dt = 0.25;
opts = rlDDPGAgentOptions("SampleTime",dt,"ExperienceBufferLength",1e6,"MiniBatchSize",128);
agent = rlDDPGAgent(obsInfo,actInfo,opts);

learnopts = rlOptimizerOptions("LearnRate",5e-5,"GradientThreshold",10);
agent.AgentOptions.ActorOptimizerOptions = learnopts;
agent.AgentOptions.CriticOptimizerOptions = learnopts;


%% Training (as in trainDDPGrobot.mlx except the stop criterion; A + B), timed
maxsteps = round(30/dt);   % 30 s = 120 agent steps
trainOpts = rlTrainingOptions( ...
    "MaxStepsPerEpisode",maxsteps, ...
    "MaxEpisodes",nEpisodes, ...
    "Plots","none", ...                            % M1 optimisation B
    "ScoreAveragingWindowLength",50, ...
    "StopTrainingCriteria","EpisodeCount", ...     % same budget for both variants
    "StopTrainingValue",nEpisodes);

tStart = tic;
info = train(agent, env, trainOpts);
wallTime = toc(tStart);

%% Summary and save
nDone = numel(info.EpisodeSteps);
fprintf("\n=== Training: %s ===\n", rewardVariant);
fprintf("  Episodes run                    %d\n", nDone);
fprintf("  Agent steps run                 %d\n", sum(info.EpisodeSteps));
fprintf("  Wall-clock time                 %.1f min (%.1f episodes/min)\n", wallTime/60, nDone/(wallTime/60));
fprintf("  Mean reward, last 100 episodes  %.2f\n", mean(info.EpisodeReward(max(1, end-99):end)));

curve = struct("episodeReward",info.EpisodeReward, "episodeSteps",info.EpisodeSteps, ...
    "averageReward",info.AverageReward);
save(fullfile(P.results, "M2_agent_" + rewardVariant + ".mat"), ...
    "agent", "curve", "rewardVariant", "nEpisodes", "wallTime");

close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged
if rewardVariant == "sign_fixed"
    rmpath(fullfile(P.root, "rewards", "sign_fixed"));   % back to the course rewardfun
end