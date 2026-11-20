# Open questions - SON Team Work 1

Questions that block or condition decisions. Update the status when something changes; never delete a question: resolved ones stay, with their answer.

**Severity:** A = blocking, or may affect the grade · B = important · C = minor.
**Status:** open · asked (waiting for an answer) · decided (team decision) · partially resolved · resolved (answered by the professor or verified).
**Working assumption:** what we assume while the question is open, so that work can go on. Every result that depends on an assumption must say so.

## Summary

| ID | Sev. | Question | Owner | Status | Working assumption for M0 |
|---|---|---|---|---|---|
| Q1 | A | Does "starting from trained15" require starting from its weights? | Team (ask professor) | open | Not relevant for M0: the baseline is trained15 by definition |
| Q4 | A | Format of the UPC AI-use declaration (Annex 2) | Team | open | Keep logging in our own format (`AI_use_log.md`) |
| Q10 | A | "Success rate no more than 1 point below the baseline": which baseline value, ours (98.9 %) or the professor's (99.3 %)? | Team (ask professor) | open | Use the stricter limit: success >= 98.3 % |
| Q11 | B | Does every variant in a results table (e.g. the M3 sweep) need N = 1000? | Team (ask professor) | open | N = 1000 for everything shown in a table or figure of the report |
| Q2 | B | Do we tell the professor that `TW1_evaluate` classifies success by the reward sign? | Team | open | Evaluate with the original `rewardfun` (unchanged in M0 anyway) |
| Q3 | B | Which 95 % CI defines "demonstrably better"? | Team | open (decision proposed) | Strict criterion: CI of the difference of means (used to compare with the professor's reference) |
| Q5 | B | Do we mention the `robotmodel.mat` agent, and can its architecture be our starting point? | Team (ask professor) | open | Not part of M0 |
| Q6 | B | Victor's OS and MATLAB version | Victor Gargallo | partially resolved | Results do not depend on the MATLAB version (supported by identical episodes, see Q6) |
| Q7 | B | Why is Victor's evaluation about 2 times slower than Roberto's? | Victor Gargallo | open | Does not affect M0 results (only wall-clock time) |
| Q8 | B | Why does the evaluation speed drop (with N, or with the MATLAB session state?), and how do we measure speed in M1? | Team | open (to resolve in M1) | Does not affect M0 results; wall-clock times are information only |
| Q9 | C | May we present results with a clearer figure than the one produced by `TW1_evaluate`? | Team (ask professor) | open | Use only the `TW1_evaluate` figure |

## Details

### Q1 (A) - What does "starting from trained15" mean?
- **Context:** the assignment says *"Starting from MATLAB's pre-trained agent trained15, develop an agent that is demonstrably better"*.
- **Options:** (a) the final agent must be initialised from trained15's weights (fine-tuning); (b) trained15 is only the baseline to beat, and we may train from scratch with any architecture or algorithm.
- **Impact:** decides the whole strategy for milestones 3-5 (M3-M5) and the training budget. (a) is cheap but fixes the 256-256 network; (b) gives freedom but trained15 needed 15 000 episodes.
- **Working assumption for M0:** not relevant; the baseline is trained15 by definition.
- **Answer:** -

### Q4 (A) - Format of the AI-use declaration (Annex 2)
- **Context:** mandatory; *"work submitted without it will not be evaluated"*. Our `AI_use_log.md` format is a guess until we see the form.
- **Action:** obtain Annex 2 (ATENEA / professor) and adapt `AI_use_log.md` to its fields.
- **Working assumption for M0:** keep logging in our own format.
- **Answer:** -

### Q2 (B) - Notify the professor about the success classification in `TW1_evaluate`?
- **Context:** `TW1_evaluate` counts an episode as a success if the terminal reward is > 0. That reward is computed by whatever `rewardfun` is on the MATLAB path. With a redesigned reward (milestone 4, M4), crashes could be counted as successes or vice versa, without modifying `TW1_evaluate`. Related edge case: madeit and collided in the same step gives about +3 and counts as a success.
- **Our mitigation (already a rule):** always evaluate with the original `rewardfun`.
- **Options:** notify (helps every team, shows rigour; can be combined with Q1 and Q5) or not.
- **Working assumption for M0:** evaluate with the original `rewardfun` (it is not modified in M0).
- **Answer:** -

### Q3 (B) - Which 95 % confidence interval?
- **Context:** "better" requires a difference *"larger than the 95 % confidence interval"*, without saying which one.
- **Options:** (a) CI of one mean (about +/-0.06 s at N = 1000); (b) CI of the difference of the two means (about +/-0.09 s), which is the statistically correct one.
- **Proposed decision:** (b), stated explicitly in the report. It only matters if the improvement is small.
- **Working assumption for M0:** (b), used to check whether our baseline is consistent with the professor's reference (whose standard deviation is unknown and is assumed equal to ours).
- **Answer:** - (pending team confirmation)

### Q5 (B) - The `robotmodel.mat` agent
- **Context:** the course files include a second trained DDPG agent (actor 6-100-100-100-2) that scores 99.0 % and 6.51 +/- 0.15 s (N = 200), about 10 % faster than trained15. It is not our work.
- **Questions:** do we mention it to the professor? May we use its architecture or weights as a starting point? Linked to Q1.
- **Working assumption for M0:** not part of M0.
- **Answer:** -

### Q6 (B) - Victor's setup
- **Context:** Roberto's results were obtained with MATLAB R2025b on Windows 11. A different MATLAB version could give slightly different numbers or fail to load agents.
- **Known so far:** Victor uses Windows (PCWIN64) and MATLAB R2024b (from the headers of his result files), and Claude as AI tool. The first 18 successful episodes of his trained15 run (N = 1000, seed 0) are identical to Roberto's N = 20, seed 0 run on R2025b.
- **Still to do:** Victor runs `F_familiarization_checks` once the repository exists.
- **Working assumption for M0:** results do not depend on the MATLAB version.
- **Answer:** partially resolved (see "Known so far").

### Q7 (B) - Why is Victor's evaluation about 2 times slower?
- **Context:** same evaluation (trained15, N = 1000, seed 0): Victor 1496 s (about 40 episodes/min, R2024b), Roberto 747 s (about 80 episodes/min, R2025b). An earlier "4-5 times" estimate compared against Roberto's N = 200 runs and was wrong (see Q8). Relevant to decide who runs the long training sessions.
- **Questions for Victor:** (a) how was the evaluation launched (command window, script, live script)? (b) were other programs or MATLAB windows open while it ran (e.g. the robot visualization)? (c) which CPU (and RAM) does his computer have?
- **Working assumption for M0:** does not affect the results, only the wall-clock time.
- **Answer:** -

### Q8 (B) - Why does the evaluation speed drop when N grows?
- **Context:** on Roberto's machine, evaluations with N = 200 ran at about 150-190 episodes/min, but the N = 1000 run (M0) ran at about 80 episodes/min. More episodes should not make each episode slower. Hypothesis (not verified): `sim` keeps the logged data of all episodes in memory.
- **New observation (2026-11-20):** the F re-run (N = 200, same seeds as on 2026-11-19) ran at about 83 episodes/min (172 on 2026-11-19), just after the N = 1000 M0 run in the same MATLAB session. So the slowdown may depend on the state of the MATLAB session (e.g. memory accumulated by earlier simulations), not on N itself. Second hypothesis, not verified.
- **Why it matters:** milestone 1 (M1) asks to measure episodes/min before and after optimising. If the number depends on how it is measured, we need a fixed, documented measurement protocol.
- **To do (M1):** measure episodes/min as a function of N on one machine, both in a fresh MATLAB session and after long runs, to separate the effect of N from that of the session state and find the cause.
- **Working assumption for M0:** does not affect the results; wall-clock times are information only.
- **Answer:** -

### Q9 (C) - A clearer figure than the one from `TW1_evaluate`?
- **Context:** the figure produced by `TW1_evaluate` has two readability problems: (a) the "Crash" and "Timeout" labels of the pie chart overlap (tiny slices); (b) episode times are multiples of 0.25 s (agent sample time), but the histogram uses automatic bins that do not match that grid, so some bars collect two time values and others one (e.g. the tall bar near 7.25 s is a binning artefact, not a real peak). `TW1_evaluate` must not be modified.
- **Question:** is it acceptable (or preferable) to add our own figure, built from the saved results without new simulations, for the report and presentation?
- **Working assumption:** use only the `TW1_evaluate` figure (team decision, 2026-11-20).
- **Answer:** -

### Q10 (A) - Which baseline value defines the "1 point below" limit?
- **Context:** one of the two ways to be "better" is *"a lower mean time to goal, with a success rate no more than 1 point below the baseline"*. Our measured baseline (N = 1000, seed 0) is 98.9 %; the professor's reference is 99.3 %. The limit is therefore 97.9 % (ours) or 98.3 % (professor's). The same question applies to the mean time used as the reference (7.235 s vs 7.24 s), although there the difference is negligible.
- **Impact:** defines when our final agent counts as better; an agent with, e.g., 98.0 % success would pass with one reading and fail with the other.
- **Working assumption:** use the stricter limit, success >= 98.3 %, until the professor answers. Compare times against our own measured baseline (same protocol, same seed).
- **Answer:** -

### Q11 (B) - Does every reported variant need N = 1000?
- **Context:** the assignment says *"Use a small number of simulations while you explore, but N = 1000 for anything you claim"*. Milestone 3 (M3) asks for a hyperparameter sweep with *"results in a table"*: if every variant in that table is a claim, each needs N = 1000 (about 13-25 min of evaluation per variant on our machines). The same applies to any number we mention, e.g. the `robotmodel.mat` agent (measured only with N = 200).
- **Working assumption:** N = 1000 for everything shown in a table or figure of the report or presentation; smaller N only for exploration that is not reported.
- **Answer:** -

