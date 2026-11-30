# SON - Team Work 1 (Reinforcement Learning, warehouse robot)

General rules for both team works (working conventions, pair work, git, tooling): see the root `CLAUDE.md`. This file: Team Work 1 specifics.

The assignment text is in `ASSIGNMENT.md` (verbatim). It is the authoritative source: read it, do not rely on summaries.

## Team Work 1 rules
- Every number we report comes from `TW1_evaluate.m`. Exploration: small N. Anything claimed (report, presentation, tables, figures): N = 1000 (see OPEN_QUESTIONS Q11).
- Baseline agent is **`trained15`** from `trainedDDPG.mat` (NOT trained05/trained10).
- Our agent is trained **from scratch** and compared with trained15; trained15 is the baseline to beat, not a starting point (professor, OPEN_QUESTIONS Q1).
- Speed measurements (episodes/min) always start from the same MATLAB session state: a freshly started MATLAB session (OPEN_QUESTIONS Q8).
- `TW1_evaluate.m` itself is never modified (assignment: "use it unmodified for every number you report"). A renamed copy may be used for exploration only, after team approval; no number from it is ever reported.
- Original course files (`reinforcementlearning_course_files/`) MAY be modified when the work requires it (e.g. the velocity limit in `whrobot.slx`), but: ask first, prefer a renamed copy (the headline result must be measured on the unmodified model), and record the change in `PROJECT_LOG.md` (file, block, parameter, old/new value).
- **Modified reward (professor, OPEN_QUESTIONS Q2): an agent trained with a modified `rewardfun` is also evaluated with that same `rewardfun`.** `TW1_evaluate` classifies success by the sign of the terminal reward, so before the first evaluation of every modified reward we check that the terminal-step reward is positive at the goal and negative at a crash (including madeit and collided in the same step). The baseline trained15 keeps its M0 numbers (original `rewardfun`).

## Layout and tooling
- `tw1_setup(milestone)`: call first in every script. Adds paths, sends Simulink build artefacts (generated code, accelerator mex, `slprj`) to `cache/` inside the project (machine-specific, regenerable, excluded from git) and creates `results/<milestone>/`.
- `tw1_run_logged(script, logFile)`: run every milestone script through it, so its full output is saved (it uses `evalc`).
- `scripts/`: milestone scripts (`M<k>_*.m`, `F_*.m`), one per milestone; `tw1_setup` and `tw1_run_logged` put it on the path. The helpers and `TW1_evaluate.m` stay in the project root.
- `results/<milestone>/`: logs (`*_log.txt`), results (`.mat`) and figures. M0-M6 are the assignment milestones, numbered 0-6 as on ATENEA (the PDF numbers them 1-7, see `ASSIGNMENT.md`); F is our own familiarization stage (not a milestone).
- Logs of this work: `AI_use_log.md`, `PROJECT_LOG.md`, `OPEN_QUESTIONS.md` (this folder).

## Environment facts (read from the files)
- Observation (6): `[x, y, sin(theta), cos(theta), v, omega]`. Actions (2) in [-1, 1]: translational force, torque.
- Model workspace: D = 1.5, L = 1.4, h = 1.8 (robot length), w = 1.2 (width), m = 2, dt = 0.25.
- Dynamics: no friction. dv/dt = F/m (max 0.5 m/s^2), domega/dt = 12 F_rot / (m (h^2 + w^2)) (max ~1.28 rad/s^2). Saturations: v in [-5, 5] (block `whrobot/robot/Integrator1`), omega in [-2pi, 2pi].
- Shelves: collision if a corner has y < D and |x| > L, or y > 3D and |x| < L. Goal: centre y < -1.5 (exit through the 2.8 m corridor).
- Start (`randomstart`): |x0| in [2.5, 6] (random side), y0 in [2.6, 6], theta0 uniform, v0 and w0 ~ N(0, 1/3^2).
- Solver: VariableStepAuto, RelTol = 1e-6. Visualization block calls `plotRobot` (drawnow) every step.
- Episode: max 30 s = 120 agent steps.

## rewardfun (per step)
`0.06 exp(-3y/10) + 0.05 exp(-8(x/10)^2) - 0.14 - 0.001 omega^2 + 0.01 sum(a.^2) + 5 madeit - 2 collided`
The effort term is written `- ... (newline) - 0.01*sum(action.^2)`, which MATLAB parses as **+0.01 sum(a.^2)** (bonus, not penalty). Confirmed in MATLAB (F). Documented and tested in M2 (see M2 results).

## Stage F results (familiarization; 2026-11-19, MATLAB R2025b; full log: results/F/F_checks_log.txt)
- rewardfun sign bug CONFIRMED by calling the real function: action [1;1] adds +0.02 (bonus). Other terms as expected (omega=2: -0.004, madeit +5, collided -2).
- trained15: DDPG, gamma 0.99, minibatch 128, buffer 1e6, tau 1e-3, LR 5e-5 (actor and critic), OU noise std 0.3 (no decay). Actor 6-256-256-2 (tanh), 68k params; critic 134k params. Saturates actions (e.g. [-0.985; -1]).
- trained15, N = 20, seed 0: 90 % success (2 crashes), 7.92 s. N = 200, seed 1: 99.0 %, 7.264 +/- 0.141 s, penalised 7.49 s. The N = 20 run was bad luck: a live example of why N = 20 is useless.
- robotmodel.mat: `env` has NO ResetFcn (always the fixed start x0 = -3, y0 = 3, theta0 = 0.7). Its `agent` is a DIFFERENT trained DDPG with a custom 6-100-100-100-2 actor (21k params), same hyperparameters as trained15. N = 200, seed 1: 99.0 %, 6.511 +/- 0.146 s, penalised 6.75 s, i.e. about -10 % vs trained15. Not our agent: reference only, not used unless the professor asks for it (OPEN_QUESTIONS Q5).
- Reproducibility: rerunning with the same seeds gives episode-by-episode identical results.
- Evaluation speed (accelerator, visualization ON): about 150-190 episodes/min at N = 200 but about 80 at N = 1000 on Roberto's machine; also about 83 at N = 200 right after a long run in the same MATLAB session. The speed varies with N or with the session state (OPEN_QUESTIONS Q8). The first run of a session is slower (accelerator compilation).

## M0 results (baseline; 2026-11-20; script `M0_baseline.m`; full log: results/M0/M0_baseline_log.txt)
- Baseline trained15, `TW1_evaluate` unmodified, N = 1000, seed 0: success 98.9 % (Wilson 95 % CI [98.04, 99.38] %), crash 1.1 %, timeout 0.0 %; mean time to goal 7.235 +/- 0.063 s (std 1.017 s, median 7.25 s, min 4.50 s, max 10.00 s); penalised mean 7.486 s (bootstrap 95 % CI [7.334, 7.651] s).
- Identical episode by episode on MATLAB R2024b (Victor, 2026-11-18) and R2025b (Roberto, 2026-11-20).
- Consistent with the professor's reference (99.3 %, 7.24 s): differences -0.40 pp and -0.005 s, inside the 95 % CI of the difference (assumes the reference has our standard deviation, OPEN_QUESTIONS Q3).
- These are the baseline numbers for every later comparison (same seed and N).
- Figures: only the `TW1_evaluate` figure is used for now (OPEN_QUESTIONS Q9).

## M1 results (training speed; 2026-11-21/26; Victor's laptop, R2024b; script `scripts/M1_training_speed.m`; details in PROJECT_LOG, M1)
- Measured: training episodes/min with the course training settings (`trainDDPGrobot.mlx`), 100 episodes, `rng(0)`, fresh MATLAB session.
- Course settings: about 28 episodes/min. Final configuration A + B: about 64 episodes/min. Factor x2.28 (95 % CI x1.5-x3.0; 3 alternated pairs).
- A: comment out the block `whrobot/visualization` in memory only (never save the model). B: "Plots","none" in `rlTrainingOptions`. C (accelerator mode): no measurable gain. D (parallel training): not feasible on Victor's laptop (cluster profile limited to 2 workers, memory full, needs the model saved and unchanged); see Q12.
- Every long training uses A + B, in a fresh MATLAB session with the laptop idle. The x2.28 gain was measured on the first 100 episodes only; in long trainings the per-episode learning cost dominates: 5000 episodes took 7.0 h and 17.3 h in M2, and 15 000 would take about 20-50 h on Victor's laptop (Q13).
- With `rng(0)` the training is reproducible episode by episode (8647 agent steps in 100 episodes): a change that does not alter the learning must give the same count.
- The speed on Victor's laptop drifts by up to about 15 %: compare configurations by alternating runs.
- If MATLAB asks "Save whrobot before closing?", always answer No.

## M2 results (reward function; 2026-11-26/30; Victor's laptop, R2024b; details in `M2_reward_analysis.md` and PROJECT_LOG, M2)
- `rewardfun` term by term: the time term (-0.14 per step) dominates the path; the goal (+5) and crash (-2) terms dominate the episode; speed is weakly rewarded; the effort term is a bonus (sign bug).
- Modified rewards are copies in `rewards/<variant>/rewardfun.m`, put first on the path with `addpath` and removed with `rmpath`; every log prints `which("rewardfun")`. The course `rewardfun.mlx` is never modified.
- Change tested: effort-term sign fixed (penalty). Two agents trained from scratch, 5000 episodes each, `rng(0)`, A + B (`scripts/M2_train.m`). `TW1_evaluate`, N = 1000, seed 0:
  - original reward: 98.8 %, 7.304 +/- 0.061 s, penalised 7.577 s; action effort 0.854 +/- 0.009 per step;
  - sign fixed: 98.6 %, 7.646 +/- 0.068 s, penalised 7.959 s; action effort 0.629 +/- 0.010 per step.
  - Fixing the sign: effort -26 %, mean time +0.34 +/- 0.09 s (significant), success unchanged; prediction met. One training per reward.
- The original-reward agent trained from scratch (5000 episodes) matches trained15 (+0.07 +/- 0.09 s, not significant).
- Action effort: `scripts/M2_reward_terms.m` (per-episode mean of sum(a.^2) / steps, 95 % CI); `TW1_evaluate` does not record actions.
- Which reward later milestones use: open (Q14; working assumption: original reward for M3).

## Known issues / open points
- `trainDDPGrobot.mlx` indexes `simout(succeeded)` with a vector of the wrong length (fixed in `TW1_evaluate`). Do not reuse its numbers.
- Edge case: madeit and collided in the same step gives reward ~ +3 > 0, counted as success.
- "Better than the 95 % CI" is ambiguous; we use the stricter criterion: CI of the difference of means.
- Success-rate CI at p = 99.3 %, N = 1000 is about +/-0.5 pp, so the realistic route is lower mean time.
