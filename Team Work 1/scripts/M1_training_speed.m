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
%   Optimisation C (accelerator mode; A and B kept on), predicted before running it:
%     Claude: x1.0-x1.3 over B once compiled; the first run may be slower than B
%             (the accelerator build is inside the timed train call).
%     Victor: x1.25 over B once compiled (about 80 episodes/min); the first run
%             slower than B (x0.8) because the build is timed. Accelerator only
%             speeds up the Simulink part of each ~10.8 ms step, which I guess is
%             about a third (the rest is the agent's network update).
%   Optimisation D (parallel training, 4 workers; A and B kept on), predicted before running it:
%     Claude: x1.1-x1.6 over B (learning stays serial in the client; heat, slow
%             efficiency cores and communication eat part of the gain).
%     Victor: x1.5-x2 over B (about 105-140 episodes/min). The simulation of each
%             step is split over 4 workers; if learning (which stays in the main
%             MATLAB) is about half of the ~10.5 ms step or less, the gain is
%             x1.6-x2.1, a bit less because of heat on the 15 W CPU.
%     Changed to 2 workers before running: the "Processes" profile allows at most 2
%     (4 requested: parpool error) and 4 would not fit in memory (85 % used with one
%     MATLAB). Re-predicted: Claude x1.0-x1.3, Victor x1.3-x1.5 over B.
%   Final M1 measurement (before vs A + B, alternated, 3 runs each, other programs
%   closed), predicted before running it:
%     Claude: x2.2-x2.6 (earlier runs: before about 29, A + B 65-74 episodes/min).
%     Victor:  x2.4 (about 29 -> 70 episodes/min), the ratio of the earlier runs;
%             closing the other programs did not change B (70.0 vs 65-74), so I
%             expect the same factor, now with a narrower range thanks to the
%             alternated runs.

P = tw1_setup("M1"); % paths, Simulink cache folder, creates results/M1/
rng(0); % fixed random seed (same episodes in every run)
nEpisodes=100;  % short run: we measure speed, not train a good agent
showRobot = false;   % course setting: true (robot drawn at every step); A: false
showProgress = false;   % course setting: true (training-progress window); B: false
accelMode = false;   % course setting: false (normal mode); C: true (accelerator), tested: no gain
useParallel = false;   % course setting: false; D: true (parallel training), tested: not feasible on this laptop (see PROJECT_LOG)
nWorkers = 2;         % D: number of parallel workers (limited by the 16 GB of memory)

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

%% Optimisation C: simulation mode (in memory only; whrobot.slx is never saved)
if accelMode
    load_system("whrobot");
    set_param("whrobot", "SimulationMode", "accelerator");
end

%% Optimisation D: parallel workers (started outside the timed train call)
if useParallel
    delete(gcp("nocreate"));                  % close any pool left from an earlier run
    tPool = tic;
    pool = parpool("Processes", nWorkers);    % start the workers
    poolTime = toc(tPool);
    if ~showRobot                             % A must also be applied on every worker
        spmd
            load_system("whrobot");
            set_param("whrobot/visualization", "Commented", "on");
        end
    end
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
    "UseParallel",useParallel,...
    "ScoreAveragingWindowLength",50,...
    "StopTrainingCriteria","AverageReward",...
    "StopTrainingValue",2.5);

tStart = tic;
info = train(agent,env,trainOpts);
wallTime = toc(tStart);


%% Speed: print and save
config = "final_AB"; % which configuration was measured 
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
fprintf("  Simulation mode        %s | fast restart %s\n", ...
    get_param("whrobot","SimulationMode"), env.UseFastRestart);
if useParallel
    fprintf("  Parallel pool          %d workers, started in %.1f s (not timed)\n", ...
        pool.NumWorkers, poolTime);
    spmd
        if bdIsLoaded("whrobot")
            visState = string(get_param("whrobot/visualization", "Commented"));
        else
            visState = "model not loaded";
        end
    end
    for w = 1:numel(visState)
        fprintf("  Worker %d: visualization commented = %s\n", w, visState{w});
    end
end
speed = struct("config",config, "nEpisodes",nDone, "nSteps",nSteps, ...
    "wallTime",wallTime, "episodesPerMin",episodesPerMin, ...
    "stepsPerSec",stepsPerSec, "episodeSteps",info.EpisodeSteps);
save(fullfile(P.results, "M1_training_speed_" + config + ".mat"),"speed");
if useParallel
    delete(gcp("nocreate"));   % stop the workers (their in-memory model is discarded)
end
close_system("whrobot", 0);   % 0 = close without saving: whrobot.slx on disk stays unchanged
