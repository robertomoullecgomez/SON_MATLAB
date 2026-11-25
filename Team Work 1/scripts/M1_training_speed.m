%% M1_training_speed.m
% SON - Team Work 1 - Milestone 1: measure the training speed (episodes/min).
%
% Run through the logger so that the full output is saved:
%   tw1_run_logged("M1_training_speed", "results/M1/M1_training_speed_before_log.txt")
%
% Trains a NEW DDPG agent exactly as trainDDPGrobot.mlx (same environment,
% agent and training options), but only for 100 episodes, and measures the
% wall-clock time. The trained agent is discarded: this script measures
% speed only. Does not modify any course file.
%
% Prediction (written before the first run):
%   Claude: 10-30 episodes/min.
%   Victor: 15-30 episodes/min. Evaluation took ~18 ms per step (114 episodes/min,
%           ~29 steps each); training adds normal mode (~x1.3) and a network update
%           per step (~10 ms), so ~35 ms per step; an untrained agent runs about
%           60-120 steps per episode.
%   Optimisation A (robot visualization off), predicted before running it:
%     Claude: x2.5-x4 (70-115 episodes/min).
%     Victor: x2 (about 58 episodes/min). Training costs ~24 ms per step and
%             evaluation ~18 ms per step with the drawing included; I expect the
%             drawing (drawnow every step) to be about half of the training step.
%   Optimisation B (training-progress window off; A kept on), predicted before running it:
%     Claude: x1.0-x1.15 over A (the window is updated once per episode, ~1.3 s).
%     Victor: x1.05 over A (about 49 episodes/min). The window is updated once per
%             episode (~1.3 s long); even if one update costs as much as several robot
%             drawings (~9 ms each), it should be a small fraction of the episode.

P = tw1_setup("M1"); % paths, Simulink cache folder, creates results/M1/
rng(0); % fixed random seed (same episodes in every run)
nEpisodes=100;  % short run: we measure speed, not train a good agent
showRobot = false;   % course setting: true (robot drawn at every step); A: false
showProgress = false;   % course setting: true (training-progress window); B: false
%% Environment (as in trainDDPGrobot.mlx)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);

env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% Optimisation A: robot visualization (in memory only; whrobot.slx is never saved)
if ~showRobot
    load_system("whrobot");
    set_param("whrobot/visualization", "Commented", "on");   % draws only; the block has no outputs
end
%% Agent (as in  trainDDPGrobot.mlx)
dt = 0.25;

opts = rlDDPGAgentOptions("SampleTime",dt,"ExperienceBufferLength",1e6,"MiniBatchSize",128);
agent = rlDDPGAgent(obsInfo,actInfo,opts);

learnopts = rlOptimizerOptions("LearnRate",5e-5,"GradientThreshold",10);
agent.AgentOptions.ActorOptimizerOptions = learnopts;
agent.AgentOptions.CriticOptimizerOptions = learnopts;

%% Training (as in trainDDPGrobot.mlx, except MaxEpisodes), timed
maxsteps = round(30/dt);  % max episode time of 30 s = 120 agent steps
clear plotRobot           % make sure visualization starts fresh   
if showProgress
    plotsOption = "training-progress";   % course default
else
    plotsOption = "none";                % B: no training-progress window
end

trainOpts = rlTrainingOptions(...
    "MaxStepsPerEpisode",maxsteps,...
    "MaxEpisodes",nEpisodes,...
    "Plots",plotsOption,...
    "ScoreAveragingWindowLength",50,...
    "StopTrainingCriteria","AverageReward",...
    "StopTrainingValue",2.5);

tStart = tic;
info = train(agent,env,trainOpts);
wallTime = toc(tStart);


%% Speed: print and save
config = "after_B_noplot"; % which configuration was measured (later: "after_<change>")
nDone = numel(info.EpisodeSteps);   % episodes actually run
nSteps = sum(info.EpisodeSteps);    % agent steps actually run
episodesPerMin = nDone/(wallTime/60);   
stepsPerSec = nSteps/wallTime;

fprintf("\n=== Training speed: %s ===\n",config);
fprintf("  Episodes run           %d\n",nDone);
fprintf("  Agent steps run        %d (mean %.1f steps per episode)\n",nSteps,nSteps/nDone);
fprintf("  Wall-clock time        %.1f s\n", wallTime);
fprintf("  Episodes per minute    %.1f\n", episodesPerMin);
fprintf("  Agent steps per second %.1f\n", stepsPerSec);

speed = struct("config",config, "nEpisodes",nDone, "nSteps",nSteps, ...
    "wallTime",wallTime, "episodesPerMin",episodesPerMin, ...
    "stepsPerSec",stepsPerSec, "episodeSteps",info.EpisodeSteps);
save(fullfile(P.results, "M1_training_speed_" + config + ".mat"),"speed");

close_system("whrobot", 0);   % 0 = close without saving: whrobot.slx on disk stays unchanged