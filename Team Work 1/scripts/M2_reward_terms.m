%% M2_reward_terms.m
% SON - Team Work 1 - Milestone 2: size of each rewardfun term, and the action
% effort, in real episodes of one agent.
%
% Set agentName and rewardVariant below, then run through the logger so that
% the full output is saved, e.g.:
%   tw1_run_logged("M2_reward_terms", "results/M2/M2_reward_terms_M2_agent_sign_fixed_log.txt")
%
% Simulates N episodes of the agent chosen in agentName (random starts, rng(0),
% robot drawing off in memory only) with the rewardfun it was trained with
% (OPEN_QUESTIONS Q2), recomputes every term of rewardfun at every step and sums
% each term per episode. Check: the recomputed sum must equal the reward logged
% by Simulink. The action effort (mean sum(a.^2) per step, N = 1000) is reported
% in M2; the term sizes are exploration only. Success and time numbers always
% come from TW1_evaluate, never from this script.
% Does not modify any course file.
%
% Prediction (written before the first run, trained15), per episode:
%   time term -0.14 per step: about -4 (about 29 steps); goal_y and centre_x
%   terms: about +1 each; spin term: almost 0; action bonus: up to +0.6;
%   madeit +5 in successful episodes.
% Prediction for the M2 agents: see M2_reward_analysis.md (written before training).

P = tw1_setup("M2");    % paths, Simulink cache folder, creates results/M2/
rng(0);                 % fixed random seed (same start positions in every run)
N = 1000;                % episodes to simulate

agentName     = "M2_agent_sign_fixed";   % "trained15", "M2_agent_original" or "M2_agent_sign_fixed"
rewardVariant = "sign_fixed";            % reward the agent was trained with ("original" for trained15 and M2_agent_original)
assert(agentName == "trained15" || agentName == "M2_agent_" + rewardVariant, ...
    "Q2: an M2 agent is simulated with the reward it was trained with");
if rewardVariant == "sign_fixed"
    addpath(fullfile(P.root, "rewards", "sign_fixed"));   % first on the path: shadows the course rewardfun
    effortSign = -1;                                      % effort term is a penalty
else
    effortSign = +1;                                      % course rewardfun: effort term is a bonus
end
fprintf("Reward variant: %s | rewardfun used: %s\n", rewardVariant, which("rewardfun"));

if agentName == "trained15"
    S = load(fullfile(P.course, "trainedDDPG.mat"));  agent = S.trained15;   % baseline agent
else
    S = load(fullfile(P.results, agentName + ".mat"), "agent");  agent = S.agent;   % M2 agent
end

%% Environment (as in trainDDPGrobot.mlx)
obsInfo = rlNumericSpec([6 1]);
actInfo = rlNumericSpec([2 1],"UpperLimit",1,"LowerLimit",-1);
env = rlSimulinkEnv("whrobot","whrobot/controller",obsInfo,actInfo);
env.ResetFcn = @randomstart;

%% Robot drawing off (M1, optimisation A; in memory only, never saved)
load_system("whrobot");
set_param("whrobot/visualization", "Commented", "on");

%% Simulate N episodes (the agent acts with fixed weights, it does not learn)
simout = sim(agent, env, rlSimulationOptions("MaxSteps",120,"NumSimulations",N));

% data layout of one episode, printed to check the indexing used below
fprintf("Episode 1 data sizes: observation %s, action %s, reward %s\n", ...
    mat2str(size(simout(1).Observation.obs1.Data)), ...
    mat2str(size(simout(1).Action.act1.Data)), ...
    mat2str(size(simout(1).Reward.Data)));

%% Recompute the terms of rewardfun at every step
% rows: goal_y, centre_x, time, spin, action_bonus (states s: 6 x T, actions a: 2 x T)
terms = @(s, a) [0.06*exp(-3*s(2,:)/10); 0.05*exp(-8*(s(1,:)/10).^2); ...
                 -0.14*ones(1, size(s,2)); -0.001*s(6,:).^2; effortSign*0.01*sum(a.^2, 1)];

sumAfter = zeros(N, 5);  sumBefore = zeros(N, 5);   % per-episode sum of each term
errAfter = zeros(N, 1);  errBefore = zeros(N, 1);   % max |recomputed - logged| per episode
lastAfter = zeros(N, 1); lastBefore = zeros(N, 1);  % terms 1-5 at the last step
rewLast = zeros(N, 1);   nSteps = zeros(N, 1);
effort = zeros(N, 1);   % per-episode sum of sum(a.^2) over the steps
for i = 1:N
    obs = squeeze(simout(i).Observation.obs1.Data);   % 6 x (T+1): includes the start state
    rew = simout(i).Reward.Data(:)';                  % 1 x T
    T   = numel(rew);
    act = reshape(simout(i).Action.act1.Data, 2, T);  % 2 x T
    effort(i) = sum(act.^2, "all");
    tA = terms(obs(:, 2:T+1), act);                   % with the state AFTER each action
    tB = terms(obs(:, 1:T),   act);                   % with the state BEFORE each action
    sumAfter(i,:) = sum(tA, 2)';   sumBefore(i,:) = sum(tB, 2)';
    if T > 1   % a 1-step episode has no step to check (its only step is the last one)
        errAfter(i)  = max(abs(rew(1:T-1) - sum(tA(:, 1:T-1), 1)));   % last step excluded:
        errBefore(i) = max(abs(rew(1:T-1) - sum(tB(:, 1:T-1), 1)));   % it adds +5 or -2
    end
    lastAfter(i) = sum(tA(:, T));  lastBefore(i) = sum(tB(:, T));
    rewLast(i) = rew(T);           nSteps(i) = T;
end
fprintf("Episodes with a single step (no alignment check): %d\n", nnz(nSteps == 1));


%% Choose the alignment that reproduces the logged reward
useAfter = max(errAfter) < max(errBefore);
if useAfter
    sums = sumAfter;  last = lastAfter;  align = "after";
else
    sums = sumBefore; last = lastBefore; align = "before";
end
fprintf("\nAlignment check (max |recomputed - logged|, all steps but the last):\n");
fprintf("  state after the action  %.2e\n  state before the action %.2e\n  -> using '%s'\n", ...
    max(errAfter), max(errBefore), align);

terminal = rewLast - last;              % +5 goal, -2 crash, 0 timeout
isGoal  = abs(terminal - 5) < 0.01;
isCrash = abs(terminal + 2) < 0.01;
isTime  = abs(terminal) < 0.01;
fprintf("  terminal term: %d goal (+5), %d crash (-2), %d timeout (0), %d other\n", ...
    nnz(isGoal), nnz(isCrash), nnz(isTime), N - nnz(isGoal | isCrash | isTime));

%% Mean contribution of each term per episode, by outcome
names  = ["goal_y" "centre_x" "time" "spin" "action_bonus"];
groups = {isGoal, isCrash, isTime};   gnames = ["goal" "crash" "timeout"];
fprintf("\nMean sum of each term per episode:\n");
fprintf("  %-8s %4s %6s", "outcome", "n", "steps");
fprintf(" %13s", names);  fprintf(" %9s %9s\n", "terminal", "total");
for g = 1:3
    k = groups{g};
    if nnz(k) == 0, continue; end      % skip outcomes with no episodes
    fprintf("  %-8s %4d %6.1f", gnames(g), nnz(k), mean(nSteps(k)));
    fprintf(" %13.3f", mean(sums(k, :), 1));
    fprintf(" %9.2f %9.2f\n", mean(terminal(k)), mean(sum(sums(k, :), 2) + terminal(k)));
end
fprintf("\nAction effort, mean sum(a.^2) per step (max 2): all episodes %.3f, goal episodes %.3f\n", ...
    sum(effort)/sum(nSteps), sum(effort(isGoal))/sum(nSteps(isGoal)));
results = struct("N",N, "alignment",align, "errAfter",errAfter, "errBefore",errBefore, ...
    "termNames",names, "termSums",sums, "terminal",terminal, "nSteps",nSteps,"effort",effort, "agentName",agentName);
save(fullfile(P.results, "M2_reward_terms_" + agentName + ".mat"), "results");
%% Q2 check: last-step reward positive at the goal, negative at a crash (real episodes)
fprintf("\nQ2 check: last-step reward, min over goal episodes %.3f (must be > 0), max over crash episodes %.3f (must be < 0)\n", ...
    min(rewLast(isGoal)), max(rewLast(isCrash)));

close_system("whrobot", 0);   % close without saving: whrobot.slx stays unchanged
if rewardVariant == "sign_fixed"
    rmpath(fullfile(P.root, "rewards", "sign_fixed"));   % back to the course rewardfun
end