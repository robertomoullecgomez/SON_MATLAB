%% M2_train_speed_check.m
% SON - Team Work 1 - Milestone 2: why the 5000-episode training was so slow.
%
% Run through the logger, from a fresh MATLAB session:
%   tw1_run_logged("M2_train_speed_check", "results/M2/M2_train_speed_check_log.txt")
%
% Same agent and settings as M2_train.m (original reward, rng(0), A + B), trained for
% 500 episodes in 5 chunks of 100 with the same agent; each chunk is timed.
% Check: the first chunk must give 8647 agent steps (same as M1).
% Each chunk is also appended to a progress file, readable while the script runs.
% Prediction (written before running): the agent steps per second fall chunk by
% chunk, from about 100 in the first chunk, as the experience buffer grows.
% Does not modify any course file.

P = tw1_setup("M2");    % paths, Simulink cache folder, results/M2/
nChunks = 5;
chunkEpisodes = 100;
rng(0);                 % same seed as M2_train.m

%% Environment (as in M2_train.m)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% M1 optimisation A: robot drawing off (in memory only; whrobot.slx is never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Agent (as in M2_train.m), created from scratch
dt = 0.25;
opts = rlDDPGAgentOptions("SampleTime",dt,"ExperienceBufferLength",1e6,"MiniBatchSize",128);
agent = rlDDPGAgent(obsInfo,actInfo,opts);
learnopts = rlOptimizerOptions("LearnRate",5e-5,"GradientThreshold",10);
agent.AgentOptions.ActorOptimizerOptions = learnopts;
agent.AgentOptions.CriticOptimizerOptions = learnopts;

%% Training options for one chunk (as in M2_train.m, A + B)
maxsteps = round(30/dt);   % 30 s = 120 agent steps
trainOpts = rlTrainingOptions( ...
    "MaxStepsPerEpisode",maxsteps, ...
    "MaxEpisodes",chunkEpisodes, ...
    "Plots","none", ...
    "ScoreAveragingWindowLength",50, ...
    "StopTrainingCriteria","EpisodeCount", ...
    "StopTrainingValue",chunkEpisodes);

%% Train chunk by chunk, timing each one
progressFile = fullfile(P.results, "M2_train_speed_check_progress.txt");
header = sprintf("chunk  episodes  steps  seconds  steps/s  buffer  meanReward\n");
fprintf("%s", header);
fid = fopen(progressFile, "w"); fprintf(fid, "%s", header); fclose(fid);

res = zeros(nChunks, 5);   % per chunk: steps, seconds, steps/s, buffer length, mean reward
for c = 1:nChunks
    tStart = tic;
    info = train(agent, env, trainOpts);   % the same agent keeps learning
    sec = toc(tStart);
    steps = sum(info.EpisodeSteps);
    res(c,:) = [steps, sec, steps/sec, agent.ExperienceBuffer.Length, mean(info.EpisodeReward)];
    line = sprintf("%5d  %8d  %5d  %7.1f  %7.1f  %6d  %10.2f\n", c, c*chunkEpisodes, res(c,:));
    fprintf("%s", line);
    fid = fopen(progressFile, "a"); fprintf(fid, "%s", line); fclose(fid);   % visible during the run
end

%% Save
save(fullfile(P.results, "M2_train_speed_check.mat"), "res", "chunkEpisodes", "nChunks");
close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged