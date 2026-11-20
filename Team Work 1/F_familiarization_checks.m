%% F_familiarization_checks.m  (v3)
% SON - Team Work 1 - Stage F (familiarization, not an official milestone).
% Renamed from M0_familiarization_checks.m on 2026-11-20 (milestones renumbered 0-6 as in ATENEA).
%
% Run through the logger so that the full output is saved:
%   tw1_run_logged("F_familiarization_checks", "results\F\F_checks_log.txt")
%
% Read-only with respect to the course files: no model or course file is
% modified or saved. Writes only results\F\F_checks_results.mat.
%
% v2 changes: uses tw1_setup (cache outside OneDrive), no diary, adds the
% checks that were run ad hoc in the first session (robotmodel agent,
% weight comparison, N = 200 evaluations) and a reproducibility check
% against the results saved in the first session.
% v3 changes (2026-11-20): re-runnable. The previous results are read from
% either file format (first session: results.quick; v2 and later: results.eval).

P = tw1_setup("F");
results = struct();

% results of the previous run, loaded BEFORE anything is overwritten
prev = struct();
f = fullfile(P.results, "F_checks_results.mat");
if isfile(f)
    tmp = load(f);
    if isfield(tmp.results, "quick")          % file saved by the first session (v1)
        prev.quick = tmp.results.quick;
    elseif isfield(tmp.results, "eval")       % file saved by v2 or later
        prev.quick = tmp.results.eval.t15_20;
    end
end
f = fullfile(P.results, "F_trained15_N200_seed1.mat");
if isfile(f), tmp = load(f); prev.t15_200 = tmp.R200; end
f = fullfile(P.results, "F_robotmodelAgent_N200_seed1.mat");
if isfile(f), tmp = load(f); prev.rm_200 = tmp.Rrm200; end

%% 1. MATLAB version and required toolboxes
fprintf("\n=== 1. MATLAB version and toolboxes ===\n");
fprintf("  MATLAB %s\n", version);
v = ver;
installed = string({v.Name});
required = ["Simulink", "Reinforcement Learning Toolbox", "Deep Learning Toolbox"];
for k = 1:numel(required)
    fprintf("  %-32s installed: %d\n", required(k), ismember(required(k), installed));
end
results.matlabVersion = version;

%% 2. Reward function: effect of every term (calls the real rewardfun on the path)
fprintf("\n=== 2. rewardfun term checks ===\n");
s0 = zeros(6,1);                         % x = 0, y = 0, omega = 0
rBase   = rewardfun(s0, [0;0], false, false);
rAction = rewardfun(s0, [1;1], false, false);
rMadeit = rewardfun(s0, [0;0], true,  false);
rCrash  = rewardfun(s0, [0;0], false, true);
sW = s0; sW(6) = 2;                      % omega = 2 rad/s
rOmega  = rewardfun(sW, [0;0], false, false);
fprintf("  r(s0, a=0)                 = %+.4f   (expected 0.06 + 0.05 - 0.14 = -0.03)\n", rBase);
fprintf("  effect of action [1;1]     = %+.4f   (-0.02 if penalty, +0.02 if bonus)\n", rAction - rBase);
fprintf("  effect of omega = 2 rad/s  = %+.4f   (expected -0.004)\n", rOmega - rBase);
fprintf("  effect of madeit           = %+.4f   (expected +5)\n", rMadeit - rBase);
fprintf("  effect of collided         = %+.4f   (expected -2)\n", rCrash - rBase);
if rAction > rBase
    disp("  -> CONFIRMED: larger actions INCREASE the reward (effort term acts as a bonus).");
else
    disp("  -> Larger actions decrease the reward (effort term is a penalty).");
end
results.reward = struct("base", rBase, "actionEffect", rAction - rBase, ...
    "omegaEffect", rOmega - rBase, "madeitEffect", rMadeit - rBase, ...
    "crashEffect", rCrash - rBase);

%% 3. trainedDDPG.mat and configuration of trained15
fprintf("\n=== 3. trainedDDPG.mat / trained15 ===\n");
whos("-file", char(fullfile(P.course, "trainedDDPG.mat")))
S = load(fullfile(P.course, "trainedDDPG.mat"));
agent15 = S.trained15;
printAgentConfig("trained15", agent15);

%% 4. robotmodel.mat
fprintf("\n=== 4. robotmodel.mat ===\n");
whos("-file", char(fullfile(P.course, "robotmodel.mat")))
RM = load(fullfile(P.course, "robotmodel.mat"));
disp("  env:"); disp(RM.env);
fprintf("  env.ResetFcn is empty (fixed start position): %d\n", isempty(RM.env.ResetFcn));
printAgentConfig("robotmodel agent", RM.agent);
pRM = getLearnableParameters(getActor(RM.agent));
for name = ["trained02", "trained05", "trained10", "trained15"]
    fprintf("  actor weights identical to %s: %d\n", name, ...
        isequal(pRM, getLearnableParameters(getActor(S.(name)))));
end
xs = [0.4; 0.4; 0; 1; 0; 0];             % sample observation
fprintf("  action on sample obs %s: trained15 %s | robotmodel agent %s\n", mat2str(xs'), ...
    mat2str(cell2mat(getAction(agent15, {xs}))', 3), mat2str(cell2mat(getAction(RM.agent, {xs}))', 3));

%% 5. Simulink model: solver, model workspace, saturations
fprintf("\n=== 5. whrobot.slx ===\n");
mdl = "whrobot";
wasLoaded = bdIsLoaded(mdl);
load_system(mdl);
for p = ["SolverType", "SolverName", "RelTol", "AbsTol", "MaxStep", "StopTime", "SimulationMode"]
    fprintf("  %-16s %s\n", p, string(get_param(mdl, p)));
end
mws = get_param(mdl, "ModelWorkspace");
w = whos(mws);
disp("  Model workspace variables:");
for k = 1:numel(w)
    fprintf("    %-8s = %s\n", w(k).name, mat2str(getVariable(mws, w(k).name)));
end
disp("  Integrator blocks:");
integ = find_system(mdl, "LookUnderMasks", "all", "BlockType", "Integrator");
for k = 1:numel(integ)
    fprintf("    %-28s IC=%-7s LimitOutput=%-3s Upper=%-6s Lower=%-6s Wrap=%s\n", integ{k}, ...
        get_param(integ{k}, "InitialCondition"), get_param(integ{k}, "LimitOutput"), ...
        get_param(integ{k}, "UpperSaturationLimit"), get_param(integ{k}, "LowerSaturationLimit"), ...
        get_param(integ{k}, "WrapState"));
end
if ~wasLoaded
    close_system(mdl, 0);   % 0 = do not save
end

%% 6. Evaluations (TW1_evaluate, unmodified). N = 20 runs are NOT reportable numbers.
fprintf("\n=== 6. Evaluations ===\n");
close all force
R.t15_20   = TW1_evaluate(agent15,  20,  "Seed", 0, "Label", "trained15 N=20 seed 0");
results.figureOpenedDuringEvaluation = ...
    ~isempty(findall(0, "Type", "figure", "Name", "Warehouse Robot"));
R.t15_200  = TW1_evaluate(agent15,  200, "Seed", 1, "Label", "trained15 N=200 seed 1");
R.rm_20    = TW1_evaluate(RM.agent, 20,  "Seed", 2, "Label", "robotmodel agent N=20 seed 2");
R.rm_200   = TW1_evaluate(RM.agent, 200, "Seed", 1, "Label", "robotmodel agent N=200 seed 1");
results.eval = R;
fprintf("  Visualization window opened during evaluation: %d\n", results.figureOpenedDuringEvaluation);
for name = string(fieldnames(R))'
    fprintf("  %-34s %6.1f episodes/min\n", R.(name).Label, R.(name).N / (R.(name).WallClockSeconds/60));
end

%% 7. Reproducibility: same seed must give exactly the same episodes as in the first session
fprintf("\n=== 7. Reproducibility vs previous run ===\n");
pairs = ["quick", "t15_20"; "t15_200", "t15_200"; "rm_200", "rm_200"];
for k = 1:size(pairs, 1)
    if isfield(prev, pairs(k,1))
        a = prev.(pairs(k,1)); b = R.(pairs(k,2));
        same = isequal(a.T, b.T) && a.Nsuccess == b.Nsuccess && a.Ncrash == b.Ncrash;
        fprintf("  %-34s previous: %.4f s (%d ok)  now: %.4f s (%d ok)  identical: %d\n", ...
            b.Label, a.MeanTime, a.Nsuccess, b.MeanTime, b.Nsuccess, same);
    else
        fprintf("  %-34s no previous result found\n", R.(pairs(k,2)).Label);
    end
end

%% Save
save(fullfile(P.results, "F_checks_results.mat"), "results");
fprintf("\nResults saved in %s\n", fullfile(P.results, "F_checks_results.mat"));

%% Local function
function printAgentConfig(name, agent)
o = agent.AgentOptions;
fprintf("  [%s] class %s\n", name, class(agent));
fprintf("  SampleTime %.3g | DiscountFactor %.4g | MiniBatchSize %d | ExperienceBufferLength %g | TargetSmoothFactor %g\n", ...
    o.SampleTime, o.DiscountFactor, o.MiniBatchSize, o.ExperienceBufferLength, o.TargetSmoothFactor);
fprintf("  LearnRate actor %g | critic %g\n", o.ActorOptimizerOptions.LearnRate, o.CriticOptimizerOptions.LearnRate);
disp("  Exploration noise options:"); disp(o.NoiseOptions);
a = getModel(getActor(agent)); c = getModel(getCritic(agent));
disp("  Actor network:");  disp(a.Layers);
disp("  Critic network:"); disp(c.Layers);
fprintf("  Learnable parameters: actor %d | critic %d\n", ...
    sum(cellfun(@numel, a.Learnables.Value)), sum(cellfun(@numel, c.Learnables.Value)));
end
