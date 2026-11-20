function R = TW1_evaluate(agent, N, varargin)
%TW1_EVALUATE  Standard evaluation harness for SON - Team Work 1.
%
%   Every team must report numbers produced by THIS function, unmodified,
%   so that results are comparable across teams and against the baseline.
%
%   R = TW1_EVALUATE(agent)              N = 1000 simulations (default)
%   R = TW1_EVALUATE(agent, N)           N simulations
%   R = TW1_EVALUATE(agent, N, 'Seed',   0)      fix the random seed
%   R = TW1_EVALUATE(agent, N, 'Plot',   true)   histogram + outcome pie
%   R = TW1_EVALUATE(agent, N, 'Label', "my agent")
%
%   Example - measure the MATLAB baseline:
%       S = load('trainedDDPG.mat');
%       R = TW1_evaluate(S.trained15, 1000, 'Plot', true, 'Label', "baseline trained15");
%
%   Example - measure your own agent:
%       S = load('myAgent.mat');
%       R = TW1_evaluate(S.agent, 1000, 'Plot', true, 'Label', "team 7 - v3");
%
%   OUTPUT STRUCT R
%       R.N                 simulations run
%       R.Nsuccess          episodes that reached the goal
%       R.Ncrash            episodes that hit a shelf
%       R.Ntimeout          episodes that ran out of time
%       R.SuccessRate       % of successful episodes          (higher is better)
%       R.MeanTime          mean time to goal, successes only (lower is better)
%       R.CI95              half-width of the 95% confidence interval on MeanTime
%       R.MedianTime, R.StdTime, R.MinTime, R.MaxTime
%       R.MeanTimePenalised mean time over ALL episodes, counting every failure
%                           as the full episode length (30 s).
%                           Report this one too: it cannot be gamed by an agent
%                           that gets "faster" simply by crashing on hard starts.
%       R.T                 vector of times of the successful episodes
%
%   NOTE ON N. The spread of the time to goal is about 1 s, so the 95%
%   confidence interval on the mean is roughly +/- 2/sqrt(N) seconds:
%       N =   20  ->  +/- 0.45 s   (~6% of the baseline: useless for comparing)
%       N =  200  ->  +/- 0.14 s
%       N = 1000  ->  +/- 0.06 s   (required for the final report)
%   Use a small N while exploring, N = 1000 for anything you claim.
%
%   SON - Smart Optical Networks, ETSETB-UPC, 2026-27

arguments
    agent
    N (1,1) double {mustBePositive, mustBeInteger} = 1000
end
arguments (Repeating)
    varargin
end

p = inputParser;
addParameter(p, 'Seed',  [], @(x) isempty(x) || isscalar(x));
addParameter(p, 'Plot',  false, @(x) islogical(x) || isnumeric(x));
addParameter(p, 'Label', "agent", @(x) isstring(x) || ischar(x));
parse(p, varargin{:});
seed  = p.Results.Seed;
doPlot = logical(p.Results.Plot);
label = string(p.Results.Label);

% ---- fixed experiment definition: do not change these -------------------
dt        = 0.25;
episodeT  = 30;                  % max episode length, seconds
maxsteps  = round(episodeT/dt);
% -------------------------------------------------------------------------

if ~isempty(seed)
    rng(seed);
end

mdl = "whrobot";
wasLoaded = bdIsLoaded(mdl);
if ~wasLoaded
    load_system(mdl);
end
prevMode = get_param(mdl, 'SimulationMode');
% leave the model exactly as we found it, whatever happens
cleanup = onCleanup(@() restoreModel(mdl, prevMode, wasLoaded));
set_param(mdl, 'SimulationMode', 'accelerator');

obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1], "UpperLimit", 1, "LowerLimit", -1);
env = rlSimulinkEnv(mdl, mdl + "/controller", obsInfo, actInfo);
env.ResetFcn = @randomstart;
env.UseFastRestart = "on";

fprintf('\nEvaluating "%s" over %d simulations...\n', label, N);
tStart = tic;
simout = sim(agent, env, rlSimulationOptions("MaxSteps", maxsteps, "NumSimulations", N));
wallTime = toc(tStart);

completed = arrayfun(@(x) any(x.IsDone.Data == 1), simout);
succeeded = false(size(completed));
succeeded(completed) = arrayfun(@(x) x.Reward.Data(x.IsDone.Data == 1) > 0, simout(completed));

R.Label     = label;
R.N         = N;
R.Nsuccess  = nnz(succeeded);
R.Ncrash    = nnz(completed) - R.Nsuccess;
R.Ntimeout  = N - nnz(completed);
R.SuccessRate = 100 * R.Nsuccess / N;

if R.Nsuccess > 0
    R.T = arrayfun(@(x) x.IsDone.Time(end), simout(succeeded));
    R.MeanTime   = mean(R.T);
    R.StdTime    = std(R.T);
    R.MedianTime = median(R.T);
    R.MinTime    = min(R.T);
    R.MaxTime    = max(R.T);
    R.CI95       = 1.96 * R.StdTime / sqrt(R.Nsuccess);
else
    R.T = [];
    [R.MeanTime, R.StdTime, R.MedianTime, R.MinTime, R.MaxTime, R.CI95] = deal(NaN);
end

% failures counted at the full episode length
allT = episodeT * ones(N, 1);
allT(succeeded) = R.T;
R.MeanTimePenalised = mean(allT);

R.WallClockSeconds = wallTime;

fprintf('--------------------------------------------------------\n');
fprintf(' %s   (N = %d, %.0f s wall clock)\n', label, N, wallTime);
fprintf('--------------------------------------------------------\n');
fprintf('  Success            %5d   %6.1f %%\n', R.Nsuccess, R.SuccessRate);
fprintf('  Crash              %5d   %6.1f %%\n', R.Ncrash,   100*R.Ncrash/N);
fprintf('  Timeout            %5d   %6.1f %%\n', R.Ntimeout, 100*R.Ntimeout/N);
fprintf('  Mean time to goal  %6.3f s   (95%% CI +/- %.3f)\n', R.MeanTime, R.CI95);
fprintf('  Median / std       %6.3f s / %.3f s\n', R.MedianTime, R.StdTime);
fprintf('  Min / max          %6.2f s / %.2f s\n', R.MinTime, R.MaxTime);
fprintf('  Penalised mean     %6.3f s   (failures counted as %g s)\n', R.MeanTimePenalised, episodeT);
fprintf('--------------------------------------------------------\n');

if doPlot
    figure('Name', "TW1 evaluation - " + label);
    subplot(1,2,1);
    pie([R.Nsuccess; R.Ncrash; R.Ntimeout], [], ["Success"; "Crash"; "Timeout"]);
    title(sprintf('Outcomes (N = %d)', N));
    subplot(1,2,2);
    if R.Nsuccess > 0
        histogram(R.T);
        xlabel('Time to goal (s)'); ylabel('Frequency');
        title(sprintf('Mean: %.2f s', R.MeanTime));
    end
end
end

% -------------------------------------------------------------------------
function restoreModel(mdl, prevMode, wasLoaded)
if bdIsLoaded(mdl)
    set_param(mdl, 'SimulationMode', prevMode);
    if ~wasLoaded
        close_system(mdl, 0);   % 0 = do not save
    end
end
end
