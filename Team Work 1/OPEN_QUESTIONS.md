# Open questions - SON Team Work 1

Questions that block or condition decisions. Update the status when something changes; never delete a question: resolved ones stay, with their answer.

**Severity:** A = blocking, or may affect the grade · B = important · C = minor.
**Status:** open · asked (waiting for an answer) · decided (team decision) · partially resolved · resolved (answered by the professor or verified).
**Working assumption:** what we assume while the question is open, so that work can go on. Every result that depends on an assumption must say so.
**Needed by:** the point in the work where the question must be answered (by the professor, or decided by the team) before going on. Until then we work under the working assumption; some questions may get resolved on the way. Check this column at the start of every milestone.

## Next blocking points
- **M3-M5** closed (2026-12-07): every question they needed was answered or decided.
- **M6** (presentation): no open question blocks it.

## Summary

| ID | Sev. | Question | Owner | Status | Working assumption | Needed by |
|---|---|---|---|---|---|---|
| Q1 | A | Does "starting from trained15" require starting from its weights? | Team (ask professor) | resolved | Not relevant for M0: the baseline is trained15 by definition | - |
| Q4 | A | Format of the UPC AI-use declaration (Annex 2) | Team | resolved | Keep logging in our own format (`AI_use_log.md`) | - |
| Q10 | A | "Success rate no more than 1 point below the baseline": which baseline value, ours (98.9 %) or the professor's (99.3 %)? | Team | resolved | Our own measured baseline: success >= 97.9 % (confirmed by the professor) | - |
| Q11 | B | Does every variant in a results table (e.g. the M3 sweep) need N = 1000? | Team (ask professor) | decided | N = 1000 for every variant in the M3 table | - |
| Q2 | B | When evaluating an agent trained with a modified reward, may we use our modified `rewardfun` (terminal reward positive at the goal, negative at a crash), or must we use the original one, as for trained15? | Team (ask professor) | resolved | Our modified `rewardfun` to train and to evaluate, its terminal-reward sign checked (professor's answer) | - |
| Q3 | B | Which 95 % CI defines "demonstrably better"? | Team | decided | CI of the difference of means, stated in the report | - |
| Q5 | B | Do we mention the `robotmodel.mat` agent, and can its architecture be our starting point? | Team (ask professor) | decided | Not part of M0 | - |
| Q6 | B | Victor's OS and MATLAB version | Victor Gargallo | resolved | Results do not depend on the MATLAB version (supported by identical episodes, see Q6) | - |
| Q7 | B | Why is Victor's evaluation about 2 times slower than Roberto's? | Victor Gargallo | decided | Does not affect M0 results (only wall-clock time) | - |
| Q8 | B | Why does the evaluation speed drop (with N, or with the MATLAB session state?), and how do we measure speed in M1? | Team | decided | Does not affect M0 results; wall-clock times are information only | - |
| Q12 | B | Is it worth training on the lab's remote virtual desktop (Terra VDI, announced on ATENEA) instead of Victor's laptop? | Team | decided | Not used: all trainings ran on the two laptops | - |
| Q13 | A | Long trainings take 5-12 s per episode (end-of-episode learning, default agent options; speed varies 2.5x between runs): do we change the learning options, and why does the speed vary? | Team | decided | 5000 episodes; first M3 variant tests `MaxMiniBatchPerEpoch` = 30 and is adopted if not significantly worse; trainings split between both laptops | - |
| Q14 | B | Which reward do later milestones train with: the course `rewardfun` (sign bug, faster agent in M2) or the sign-fixed one? | Team | decided | Original course `rewardfun` in M3; final reward decided in M4 | - |
| Q9 | C | May we present results with a clearer figure than the one produced by `TW1_evaluate`? | Team (ask professor) | decided | `TW1_evaluate` figures plus own PowerPoint charts from saved N = 1000 results (presentation) | - |

## Details

### Q1 (A) - What does "starting from trained15" mean?
- **Context:** the assignment says *"Starting from MATLAB's pre-trained agent trained15, develop an agent that is demonstrably better"*.
- **Options:** (a) the final agent must be initialised from trained15's weights (fine-tuning); (b) trained15 is only the baseline to beat, and we may train from scratch with any architecture or algorithm.
- **Impact:** decides the whole strategy for milestones 3-5 (M3-M5) and the training budget. (a) is cheap but fixes the 256-256 network; (b) gives freedom but trained15 needed 15 000 episodes.
- **Working assumption for M0:** not relevant; the baseline is trained15 by definition.
- **Answer:** Professor (2026-11-20): train our agent from scratch and compare it with trained15. trained15 is the baseline to beat, not a starting point.

### Q4 (A) - Format of the AI-use declaration (Annex 2)
- **Context:** mandatory; *"work submitted without it will not be evaluated"*. Our `AI_use_log.md` format is a guess until we see the form.
- **Action:** obtain Annex 2 (ATENEA / professor) and adapt `AI_use_log.md` to its fields.
- **Working assumption for M0:** keep logging in our own format.
- **Answer:** Found by Roberto (2026-11-20): Annex 2 is the authorship and AI-use declaration of the UPC "Marc d'actuació per a la integritat acadèmica en l'avaluació dels estudis de grau i màster" (2026-07-21), accepted through Atenea with the final delivery. Fields: Option A/B (AI used or not), tools, scope of use (checkboxes), description of how the AI results were validated and integrated, and a commitment to attend an authorship-verification interview. `AI_use_log.md` adapted to these fields on 2026-11-20.

### Q2 (B) - Which reward function is used to evaluate an agent trained with a modified reward?
- **Context:** `TW1_evaluate` counts an episode as a success if the terminal reward is > 0. That reward is computed by whatever `rewardfun` is on the MATLAB path. With a redesigned reward (milestone 4, M4; or the first reward change in M2), crashes could be counted as successes or vice versa, without modifying `TW1_evaluate`. Related edge case: madeit and collided in the same step gives about +3 and counts as a success. (Originally the question was whether to tell the professor; he was told on 2026-11-20.)
- **Asked to the professor (2026-11-20):** no specific rule, just do things that make sense. The team is not yet sure that evaluating with the original reward is the right choice, so the question stays open.
- **Reformulated (Roberto, 2026-11-20):** during evaluation the agent's weights are fixed and its actions depend only on the observations, so the robot's trajectories are the same whatever reward is in the model; the reward only labels each finished episode (positive terminal-step reward = success). Question: (a) may we evaluate with our modified `rewardfun`, after making sure that the terminal-step reward is positive when the robot reaches the goal and negative when it crashes? or (b) must we always evaluate with the original `rewardfun`, the one used to evaluate trained15?
- **Re-asked by email** (Roberto, 2026-11-20), with this formulation.
- **Checked in the model (2026-11-20):** the `reward function` block of `whrobot.slx` computes `madeit = (y < -1.5)`, calls `rewardfun` by name and sets `isdone = collided || madeit`; these are the reward and is-done inputs of the agent block. `TW1_evaluate` (fixed model name `whrobot`) only sees `Reward` and `IsDone`, so it tells success from crash by the sign of the terminal reward.
- **Working assumption:** train with any reward (renamed copy), but evaluate with the original `rewardfun` on the path. Reasons: a trained agent does not use the reward when it acts, and the original reward keeps the success/crash classification of `TW1_evaluate` the same as for the baseline.
- **Needed by:** M2, first evaluation of an agent trained with a modified reward.
- **Answer:** Professor, by email (reply to the email of 2026-11-20; logged 2026-11-23 by Roberto): our modified `rewardfun` is used both to train and to evaluate our agent. It is our responsibility that the terminal-step reward is positive when the robot reaches the goal and negative when it crashes, so that `TW1_evaluate` classifies every episode correctly. Every modified reward is checked for this before its first evaluation, including the edge case of madeit and collided in the same step. The baseline trained15 keeps its M0 numbers (original `rewardfun`).

### Q3 (B) - Which 95 % confidence interval?
- **Context:** "better" requires a difference *"larger than the 95 % confidence interval"*, without saying which one.
- **Options:** (a) CI of one mean (about +/-0.06 s at N = 1000); (b) CI of the difference of the two means (about +/-0.09 s), which is the statistically correct one.
- **Proposed decision:** (b), stated explicitly in the report. It only matters if the improvement is small.
- **Working assumption for M0:** (b), used to check whether our baseline is consistent with the professor's reference (whose standard deviation is unknown and is assumed equal to ours).
- **Answer (team decision, Victor Gargallo, 2026-12-01):** (b), the 95 % CI of the difference of the two means, stated explicitly in the report.

### Q5 (B) - The `robotmodel.mat` agent
- **Context:** the course files include a second trained DDPG agent (actor 6-100-100-100-2) that scores 99.0 % and 6.51 +/- 0.15 s (N = 200), about 10 % faster than trained15. It is not our work.
- **Questions:** do we mention it to the professor? May we use its architecture or weights as a starting point? Linked to Q1.
- **Working assumption for M0:** not part of M0.
- **Answer:** Team decision (Roberto, 2026-11-20): not used unless the professor asks for it; its data stays in `CLAUDE.md` as reference only.

### Q6 (B) - Victor's setup
- **Context:** Roberto's results were obtained with MATLAB R2025b on Windows 11. A different MATLAB version could give slightly different numbers or fail to load agents.
- **Known so far:** Victor uses Windows (PCWIN64) and MATLAB R2024b (from the headers of his result files), and Claude as AI tool. The first 18 successful episodes of his trained15 run (N = 1000, seed 0) are identical to Roberto's N = 20, seed 0 run on R2025b.
- **Still to do:** Victor runs `F_familiarization_checks` once the repository exists.
- **Working assumption for M0:** results do not depend on the MATLAB version.
- **Answer:** resolved (Victor Gargallo with Claude, 2026-11-21). `F_familiarization_checks` run on Victor's machine (Windows 11, MATLAB R2024b, fresh session) through `tw1_run_logged`: status OK, same `rewardfun` checks, and the three reproducibility checks identical episode by episode to Roberto's R2025b results (trained15 N=20 seed 0 and N=200 seed 1; robotmodel agent N=200 seed 1). Log: `results/F/F_checks_log_victor_R2024b.txt`.

### Q7 (B) - Why is Victor's evaluation about 2 times slower?
- **Context:** same evaluation (trained15, N = 1000, seed 0): Victor 1496 s (about 40 episodes/min, R2024b), Roberto 747 s (about 80 episodes/min, R2025b). An earlier "4-5 times" estimate compared against Roberto's N = 200 runs and was wrong (see Q8). Relevant to decide who runs the long training sessions.
- **Questions for Victor:** (a) how was the evaluation launched (command window, script, live script)? (b) were other programs or MATLAB windows open while it ran (e.g. the robot visualization)? (c) which CPU (and RAM) does his computer have?
- **Working assumption for M0:** does not affect the results, only the wall-clock time.
- **Answers from Victor (2026-11-21):** (a) launched from the command window; (b) the robot visualization window was open, but the model opens it itself (`plotRobot` block), so it was open in Roberto's runs too; (c) Intel i7-1255U (10 cores, 12 threads, 15 W laptop CPU), 16 GB RAM.
- **Fresh-session measurement (2026-11-21):** F on Victor's machine: trained15 N=200 seed 1 at 114 episodes/min (Roberto, fresh session on 2026-11-19: about 150-190); whole script 304 s (Roberto, 2026-11-19: 213 s). So in comparable conditions Victor's machine is about 1.5 times slower, not 2; the M0 gap probably also includes the session-state effect of Q8. Hypothesis (not measured): the 15 W CPU.
- **Still to do:** team decision on who runs the long trainings (M1).
- **Answer:** Team decision (Victor Gargallo and Roberto Moullec, 2026-11-25): Victor runs the long trainings and the M1 speed measurements (before and after optimising, both on his machine). The cause of the speed gap is only partly explained (see above; the CPU hypothesis is not measured).

### Q8 (B) - Why does the evaluation speed drop when N grows?
- **Context:** on Roberto's machine, evaluations with N = 200 ran at about 150-190 episodes/min, but the N = 1000 run (M0) ran at about 80 episodes/min. More episodes should not make each episode slower. Hypothesis (not verified): `sim` keeps the logged data of all episodes in memory.
- **New observation (2026-11-20):** the F re-run (N = 200, same seeds as on 2026-11-19) ran at about 83 episodes/min (172 on 2026-11-19), just after the N = 1000 M0 run in the same MATLAB session. So the slowdown may depend on the state of the MATLAB session (e.g. memory accumulated by earlier simulations), not on N itself. Second hypothesis, not verified.
- **Why it matters:** milestone 1 (M1) asks to measure episodes/min before and after optimising. If the number depends on how it is measured, we need a fixed, documented measurement protocol.
- **To do (M1):** measure episodes/min as a function of N on one machine, both in a fresh MATLAB session and after long runs, to separate the effect of N from that of the session state and find the cause.
- **Working assumption for M0:** does not affect the results; wall-clock times are information only.
- **Answer:** Team decision (Roberto, 2026-11-20): no fixed protocol; when comparing speeds, always start from the same MATLAB session state. Rule in `CLAUDE.md`: every speed measurement starts in a freshly started MATLAB session.

### Q9 (C) - A clearer figure than the one from `TW1_evaluate`?
- **Context:** the figure produced by `TW1_evaluate` has two readability problems: (a) the "Crash" and "Timeout" labels of the pie chart overlap (tiny slices); (b) episode times are multiples of 0.25 s (agent sample time), but the histogram uses automatic bins that do not match that grid, so some bars collect two time values and others one (e.g. the tall bar near 7.25 s is a binning artefact, not a real peak). `TW1_evaluate` must not be modified.
- **Question:** is it acceptable (or preferable) to add our own figure, built from the saved results without new simulations, for the report and presentation?
- **Working assumption:** use only the `TW1_evaluate` figure (team decision, 2026-11-20).
- **Answer:** Team decision (Roberto, 2026-11-20): not needed for now; use the tools the course provides. Maybe at the end, if time allows.
- **Update (Victor, 2026-12-10):** for the presentation (M6) we add our own native PowerPoint charts, built from the saved N = 1000 `TW1_evaluate` results without new simulations, next to the `TW1_evaluate` figures (PROJECT_LOG, M6).

### Q10 (A) - Which baseline value defines the "1 point below" limit?
- **Context:** one of the two ways to be "better" is *"a lower mean time to goal, with a success rate no more than 1 point below the baseline"*. Our measured baseline (N = 1000, seed 0) is 98.9 %; the professor's reference is 99.3 %. The limit is therefore 97.9 % (ours) or 98.3 % (professor's). The same question applies to the mean time used as the reference (7.235 s vs 7.24 s), although there the difference is negligible.
- **Impact:** defines when our final agent counts as better; an agent with, e.g., 98.0 % success would pass with one reading and fail with the other.
- **Working assumption (until 2026-11-20):** use the stricter limit, success >= 98.3 %.
- **Answer:** Team decision (Roberto, 2026-11-20), not an official answer from the professor: the baseline is our own measurement (trained15, `TW1_evaluate`, N = 1000, seed 0: 98.9 %, 7.235 s), because every comparison then uses the same protocol, seed and N. Success limit: >= 97.9 % (98.9 - 1). The report states this explicitly, noting that it is the less strict of the two readings.
- **Professor's confirmation (reported by Roberto, 2026-12-08; date and channel not recorded):** the comparison is with our own measured baseline; the professor's 99.3 % was only an example. Status: resolved. The M5x rule used 98.3 % in round 1 (stricter, fixed before the confirmation) and 97.9 % for adoption in round 2 (PROJECT_LOG, M5); the final agent (98.4 %) meets both limits.

### Q11 (B) - Does every reported variant need N = 1000?
- **Context:** the assignment says *"Use a small number of simulations while you explore, but N = 1000 for anything you claim"*. Milestone 3 (M3) asks for a hyperparameter sweep with *"results in a table"*: if every variant in that table is a claim, each needs N = 1000 (about 13-25 min of evaluation per variant on our machines). The same applies to any number we mention, e.g. the `robotmodel.mat` agent (measured only with N = 200).
- **Working assumption:** N = 1000 for everything shown in a table or figure of the report or presentation; smaller N only for exploration that is not reported.
- **Answer (team decision, Victor Gargallo, 2026-12-01):** N = 1000 for every variant in the M3 table (about 11 min per agent, negligible against training).

### Q12 (B) - Train on the lab's virtual desktop?
- **Context:** the professor offers remote access to lab machines (Terra VDI, ATENEA; not copied to `ASSIGNMENT.md` because it contains shared credentials). M1 measured about 70 episodes/min on Victor's laptop (16 GB, 15 W CPU, about 15 % speed drift between runs); a 15 000-episode training would take about 3.6 h there, and M3-M5 need several trainings.
- **Unknown:** the machines' CPU, memory, MATLAB version and toolboxes (Parallel Computing Toolbox), and whether sessions have a time limit or close when idle (a long training could be cut).
- **Action:** log in once and note those characteristics; if promising, run `M1_training_speed` there (short test). Speeds measured there are not comparable with the laptop's, so M1 would need its own before/after there.
- **Credentials:** never stored in the repository or given to Claude.
- **Parallel training (M1, 2026-11-26):** not feasible on Victor's laptop (cluster profile limited to 2 workers; memory at 98 % with 2 workers). To be tested on the lab machines if they have more memory and cores; it needs another way to switch the robot drawing off, because parallel training requires the model saved and unchanged.
- **Update (2026-11-30):** the 3.6 h estimate does not hold for long trainings: 15 000 episodes would take about 20-50 h on Victor's laptop (Q13). This makes faster machines more relevant.
- **Update (2026-12-01):** with the 11 December deadline a third machine would help: Victor logs in once today and notes CPU, memory, MATLAB version, toolboxes and session limits.
- **Working assumption:** train on Victor's laptop (Q7).
- **Needed by:** M3, before planning the training budget.
- **Answer (team decision, Victor Gargallo, 2026-12-07):** not used. M3-M5 ran on the two
  laptops within the deadline, so a third machine was no longer needed.

### Q13 (A) - Cost of learning per episode: change the agent's learning options?
- **Context:** M2 (PROJECT_LOG 2026-11-30): 5000 episodes took 17.3 h (training 1) and 7.0 h (training 2) with identical options. With the defaults (`LearningFrequency` = -1, `MaxMiniBatchPerEpoch` = 100) DDPG learns at the end of every episode with up to 100 mini-batches, whatever the episode length; in a diagnostic run the cost per episode grew from 1 s to about 14 s in the first 500 episodes. A 15 000-episode training would take about 20-50 h on Victor's laptop.
- **Options:** keep the defaults (same as the course; long trainings barely affordable); learn every N steps (`LearningFrequency`) or use fewer mini-batches per episode (`MaxMiniBatchPerEpoch`): faster, but it changes the learning (fewer updates per sample), so it is a training change (one at a time, with a prediction); train on faster machines (Q12).
- **Also open:** why the cost keeps growing once the buffer passes 12 800 samples, and why two runs with the same options differ by 2.5x (session state and laptop use are the hypothesis).
- **Working assumption:** keep the course defaults; run long trainings in a fresh MATLAB session with the laptop idle.
- **Needed by:** M3, before planning the training budget.
- **Answer (team decision, Victor Gargallo, 2026-12-01):** the budget stays at 5000 episodes (the M2 learning curve shows cutting it is unsafe, PROJECT_LOG M3). To make training affordable before the deadline, the first M3 variant limits `MaxMiniBatchPerEpoch` to 30 (about one gradient step per environment step, as in the original DDPG, Lillicrap et al. 2015; the default gives about three), everything else as the M2 original-reward agent. If it is not significantly worse than that agent (mean time and success, CI of the difference, Q3), it becomes the reference configuration for the rest of the work; otherwise plan B: M3 with 2 variants on the course settings, and M5 continues training the best agent. Trainings are split between Victor's and Roberto's laptops once Roberto checks that 100 episodes with `rng(0)` give 8647 agent steps on R2025b.
- **Update (Roberto Moullec with Claude, 2026-12-01):** Roberto's laptop (R2025b) gives 8853 steps,
  not 8647, reproducibly (two runs identical episode by episode); identical to Victor's up to
  episode 30, then the trainings diverge (PROJECT_LOG M3, 2026-12-01). The 8647 condition cannot be
  met across machines. Proposed replacement, to be decided by the team: same agent options
  (checked), reproducible on each machine (checked), and the speed gap on Roberto's laptop
  (about 27 vs 64-71 episodes/min) understood before long trainings are given to it.
- **Update (Victor Gargallo with Claude, 2026-12-03):** mb30 was significantly worse (19.6 %
  success), so plan B applied: both remaining variants were trained on Victor's laptop with the
  course settings (team decision on Roberto's update; PROJECT_LOG M3). The speed gap of
  Roberto's laptop is still not explained.
- **Update (Victor Gargallo with Claude, 2026-12-07):** speeds of the long trainings of M4-M5
  (fresh MATLAB session, laptop idle): Victor's laptop 17.7 (time028), 17.5 (time028crash10),
  12.1 and 11.8 (M5 chunks 1 and 2) episodes/min; Roberto's laptop 30.1 (crash10) and 20.3
  (time028crash5). The gap of the short M3 test (Roberto's laptop slower) did not show in long
  trainings, and the 2.5x variation of M2 was not seen again. On 2026-12-05 Roberto's MATLAB
  hung three times around an evaluation (PROJECT_LOG M4); cause not found, no result affected.
  Not investigated further: M5 is closed, so the question no longer blocks any work.

### Q14 (B) - Which reward do later milestones train with?
- **Context:** M2 (`M2_reward_analysis.md`, "Result"): fixing the sign of the effort term lowered the action effort by 26 % but made the agent 0.34 +/- 0.09 s slower (one training per reward). Our objective is a lower mean time to goal, and the original reward (with the bug) gave the faster agent, which matches trained15.
- **Options:** original `rewardfun` (same reward as the baseline trained15, faster agent in M2; keeps a known bug); sign-fixed `rewardfun` (the term does what it was presumably meant to do; slower agent in M2, and every later agent is evaluated with it, Q2).
- **Working assumption:** the M3 sweep trains with the original course `rewardfun`: the sweep studies hyperparameters, and keeping the baseline's reward lets us compare with trained15 directly. M4 (reward redesign) decides the final reward, and the sign of the effort term is part of that decision.
- **Needed by:** M3, before the first sweep training.
- **Answer (team decision, Victor Gargallo, 2026-12-01):** the original course `rewardfun` for M3 (the M2 original-reward agent is the reference); the final reward is decided in M4.
