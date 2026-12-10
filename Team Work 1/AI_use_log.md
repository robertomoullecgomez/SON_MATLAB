# AI-use log - SON Team Work 1

Raw material for the mandatory UPC AI-use declaration (Annex 2). Both team members log here.

## Scope
Records AI contributions that shape the content of the work: explanations that changed our understanding, findings, code written, experiments run, documents drafted, strategy proposals. One row per contribution we would mention in the AI-use declaration or the presentation (typically 3-8 rows per session).

Not recorded: routine mechanics (copying or moving files, path fixes, folder listings, re-runs only to double-check, wording or typo edits) and infrastructure set-up, unless the AI made a substantive design choice.

## How this log is kept (per milestone)
**End of every work session:** Claude appends 2-3 plain draft notes to the current milestone's section, under "Session notes (draft)": date, team member, what the AI did. No table and no verification yet; the point is that nothing is lost between sessions or between team members.

**End of every milestone (closing routine):**
1. Claude turns the session notes into final rows, one per AI contribution, with all fields (Annex 2 scope, verification, decision), plus the AI errors/incidents and the team decisions of the milestone. The draft notes are then removed.
2. Claude proposes a concrete way to verify each row.
3. The team member verifies and tells Claude (in Spanish) what was checked, how, and what was decided, or "not verified".
4. Claude writes the final text in English and shows it; it is written to this file only after the team member validates or modifies it.
5. Claude adds the stage summary; the section is then closed.

## Organisation
One `##` section per stage (F = familiarization, then M0 ... M6 = the assignment milestones, numbered as on ATENEA), sessions as `###` inside it, in date order (F and M0 were logged per session, before the per-milestone rule). When a stage closes, add a short **stage summary** at the top of its section (the AI contributions worth mentioning in the declaration); after that the section is not edited. Reorganised and renumbered on 2026-11-20 (see `PROJECT_LOG.md`, M0).

**Status:** verified · partially verified · not verified.

## Annex 2 - UPC AI-use declaration (what this log must provide)
Source: Annex 2 of the UPC "Marc d'actuació per a la integritat acadèmica en l'avaluació dels estudis de grau i màster" (2026-07-21). It is accepted through Atenea with the final delivery; work submitted without it is not evaluated. Form fields and where each one comes from:

| Annex 2 field | Source in this log |
|---|---|
| Option A (no AI used) / Option B (AI used as allowed by the course) | Option B: the assignment allows AI ("The AI is part of the team") |
| Tools used | Tools table below |
| Scope of use (tick all that apply) | "Annex 2 scope" column: tick every value that appears in any row |
| Detailed description of the process (how the AI results were validated and integrated) | Stage summaries, plus the "Human verification" and "Decision" columns |
| Authorship commitment; responsibility; commitment to attend an authorship-verification interview | Accepted by each team member at submission (see the checklist below) |

**Annex 2 scope values** (the form's checkboxes; original Catalan in brackets). A row can have several values, e.g. `TEXT + TRANS`.
- `STRUCT`: structuring the work / brainstorming (Estructuració del treball / pluja d'idees).
- `TEXT`: writing or improving the text (Redacció o millora de l'estil del text).
- `CODE-GEN`: generating programming code (Generació del codi de programació).
- `CODE-REV`: reviewing or correcting programming code (Revisió o correcció de codi de programació).
- `TRANS`: translation or spelling and typography (Traducció o correcció ortogràfica i tipogràfica). Documents the AI writes in English from our Spanish instructions are `TEXT + TRANS`.
- `OTHER: <what>` (Altres, especifiqueu): `OTHER: analysis` (of course files, results or statistics), `OTHER: simulation runs` (MATLAB runs executed by the AI), `OTHER: explanations` (concepts or procedures explained to us).

**Before the final delivery**
1. No row left "not verified" or "partially verified" without a stated reason.
2. Both team members can explain every row (code, results and decisions): the professor may call either of us, together or separately, to an authorship-verification interview, and failing to explain the work means a 0.
3. Fill Annex 2 on Atenea from this log: Option B, the tools, every scope value that appears in the log, and a description built from the stage summaries.

## Tools

| Tool | Version / model | Used by | Period | Purpose |
|---|---|---|---|---|
| Claude (desktop app) | Claude Opus 5.5, app 2.37337.1 | Roberto Moullec | 2026-11-19 → | analysis, code, MATLAB execution, documentation |
| Claude (desktop app, Code tab) | Claude Opus 5.5 | Victor Gargallo | 2026-11-18 → | explanations (evaluation procedure, seed, interpretation of results), documentation |

---

## F - Familiarization (not an official milestone)

**Stage summary (closed 2026-11-20):** Claude described the environment from the course files, found two issues that shape the work (the sign of the effort term in `rewardfun`; success classified by the sign of the terminal reward in `TW1_evaluate`), found the second trained agent in `robotmodel.mat`, provided the statistical reasoning on confidence intervals, and wrote and ran the familiarization checks and the shared tooling. Every row verified by Roberto.

### 2026-11-19 - Session 1 (Roberto Moullec)
Tools: Claude (desktop app, Claude Opus 5.5). Milestone: F (familiarization).

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| S1-01 | OTHER: analysis | Described the environment from the course files: geometry, dynamics, observations, actions, random start | CLAUDE.md "Environment facts" | Opened `whrobot.slx` (robot subsystem) and `randomstart`; compared with the description | - | verified |
| S1-02 | CODE-REV | Found that the effort term of `rewardfun` has the wrong sign (`- ...` + `- 0.01*sum(a.^2)` = +0.01) | F log, section 2 | Read the two lines of `rewardfun`; ran the `1 - ... / - 2` test (result 3); checked F log section 2 | Document it in M2 with the test as evidence | verified |
| S1-03 | CODE-REV | Found that `TW1_evaluate` classifies success by the sign of the terminal reward, computed by whatever `rewardfun` is on the path; edge case madeit + collided counts as success | OPEN_QUESTIONS Q2; rule in CLAUDE.md | Read `succeeded(completed) = ...` in `TW1_evaluate` and the reward function block of `whrobot.slx` | Always evaluate with the original `rewardfun`; notifying the professor still open (Q2) | verified |
| S1-04 | OTHER: analysis | Statistical reasoning: success-rate CI ~ +/-0.5 pp at N = 1000 (so the realistic route is lower time), CI of the difference ~ +/-0.09 s, penalised baseline ~ 7.40 s | CLAUDE.md, OPEN_QUESTIONS Q3 | Recomputed by hand (1.96 sqrt(p(1-p)/N), etc.) | CI criterion still open (Q3) | verified |
| S1-05 | CODE-GEN | Wrote `F_familiarization_checks.m` (v1, v2), `tw1_setup.m`, `tw1_run_logged.m` | project root | Read the code; ran `tw1_setup("F")` in MATLAB | Adopted as project tooling | verified |
| S1-06 | OTHER: simulation runs | Ran the F checks: trained15 N = 200 seed 1: 99.0 %, 7.264 +/- 0.141 s; reruns with the same seeds identical | results/F/ | Read `F_checks_log.txt`; re-ran one evaluation (about 70 s) and compared it with the log | - | verified |
| S1-07 | OTHER: analysis | Found that `robotmodel.mat` holds a different trained agent (actor 6-100-100-100-2), about 10 % faster than trained15 (N = 200), and an env without ResetFcn | F log sections 4 and 6; OPEN_QUESTIONS Q5 | Read F log sections 4 and 6; ran `load robotmodel; env` in MATLAB (ResetFcn empty) | Use only as a clue; mentioning it still open (Q5) | verified |
| S1-08 | TEXT + TRANS | Drafted CLAUDE.md, PROJECT_LOG.md, OPEN_QUESTIONS.md, AI_use_log.md | project root | Read all four | Approved after requested changes (names, severity, scope, work rules) | verified |

**AI errors / incidents**
- Acted (folder access, file writes, simulations) without explaining first. Detected by Roberto; fixed with the "explain before acting / narrate while acting" rules.
- Assumed `diary` would work through the MATLAB connection; the F log was empty. Detected by Claude (0-byte file); fixed with `tw1_run_logged` (evalc).
- The file-copy tool wrote stale versions of 4 files. Detected by Claude (MATLAB kept running the old `tw1_setup`); all files re-copied and verified byte by byte; new verification rule.
- Deleted `C:\SON_cache` while Simulink still pointed to it (no data lost, regenerable files). Detected by Claude; fixed by re-running `tw1_setup`.

**Team decisions this session (human)**
- Work rules: explain before acting, narrate while acting, end-of-session AI-log routine.
- Cache inside the project (option B); project moved out of OneDrive and renamed `SON_MATLAB`.
- GitHub repository for both team works, to be created by Roberto (date to be decided by the team).
- Structure and scope of AI_use_log, PROJECT_LOG and OPEN_QUESTIONS.

---

## M0 - Reproduce the baseline

**Stage summary (closed 2026-11-20):** AI contributions in M0: explanation of the evaluation procedure (Victor); the M0 baseline script and run (identical to Victor's run); the evaluation-speed findings (Q7, Q8); the questions for the professor; the milestone renumbering and the log reorganisation; the adaptation of this log to Annex 2. Every row verified by Roberto, and V1-01 by Victor (2026-11-21).

### 2026-11-18 - Session V1 (Victor Gargallo)
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Milestone: M0 (baseline; called "Hito 0" in Victor's notes).
Source: Victor's `registro.docx`, migrated to this log on 2026-11-19 by Roberto Moullec with Claude. Validated by Victor Gargallo on 2026-11-21.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| V1-01 | OTHER: explanations | Explained the steps to evaluate the baseline with `TW1_evaluate`, the use of the random seed, how to interpret the results (including the confidence interval of the success rate) and how to save the figure | Baseline run trained15, N = 1000, seed 0 (`results/M0/*_victor_R2024b.*`) | Compared the result with the professor's reference (99.3 %, 7.24 s): consistent; looked at the figure and read the code of `TW1_evaluate` | Run accepted as the M0 baseline | verified |

**Team decisions this session (human)**
- Baseline evaluated by Victor: trained15, N = 1000, seed 0 -> 98.9 %, 7.235 +/- 0.063 s, penalised 7.486 s (1496 s wall clock).

---

### 2026-11-19/20 - Session 2 (Roberto Moullec)
Tools: Claude (desktop app, Claude Opus 5.5). Milestone: M0 (baseline).

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| S2-01 | CODE-GEN | Wrote `M0_baseline.m`: output split into [required by M0] and [added for rigour]; Wilson CIs of the outcome rates, normal and bootstrap CIs of the penalised mean, comparison with the professor's reference, exact reproduction check against Victor's run | `M0_baseline.m` | Read the script; checked the Wilson and bootstrap formulas | Adopted as the M0 script | verified |
| S2-02 | OTHER: simulation runs | Ran M0 (trained15, N = 1000, seed 0): 98.9 % success, 7.235 +/- 0.063 s, penalised 7.486 s; identical to Victor's run | `results/M0/` | Read `M0_baseline_log.txt`; opened the figure | These are the baseline numbers for later comparisons | verified |
| S2-03 | OTHER: analysis | Found that the evaluation speed depends on N (about 80 episodes/min at N = 1000 vs about 170 at N = 200), which corrected the comparison with Victor (about 2x slower, not 4-5x) | OPEN_QUESTIONS Q7, Q8 | Compared the wall-clock times in the M0 and F logs | Keep as open question Q8, to resolve in M1 | verified |
| S2-04 | OTHER: analysis | Identified readability problems in the `TW1_evaluate` figure (overlapping pie labels; histogram bins not aligned with the 0.25 s time grid) | OPEN_QUESTIONS Q9 | Opened `M0_baseline_figure.png` | Use only the `TW1_evaluate` figure for now (Q9) | verified |
| S2-05 | TEXT + TRANS | Updated OPEN_QUESTIONS (working assumptions for M0, Q6-Q9), migrated Victor's notes to this log, added the M0 entries to PROJECT_LOG and the M0 results to CLAUDE.md | project root | Read the files | Approved | verified |

**AI errors / incidents**
- Misread "confirmo todo" and left the S1-06 verification incomplete. Detected by Roberto; corrected.
- Claimed Victor's evaluation was 4-5x slower, comparing runs with different N. Detected by Claude after the M0 run; corrected to about 2x (Q7, Q8).
- Presented some inferred items (comparison with the reference, script, success-rate CI, evaluation time) as M0 requirements. Detected by Roberto; outputs now separate [required by M0] from [added for rigour].

**Team decisions this session (human)**
- Seed 0 for M0, so that Victor's run can be reproduced exactly.
- Victor's run integrated as M0; his `registro.docx` is not kept in the project.
- A single AI tool (Claude) for the whole project; GitHub Copilot is not used.
- Only the `TW1_evaluate` figure for now (Q9); evaluation speed left for M1 (Q8).

---

### 2026-11-20 - Session 3 (Roberto Moullec)
Tools: Claude (desktop app, Claude Opus 5.5). Milestone: M0 (baseline, closing work).

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| S3-01 | TEXT + OTHER: explanations | Drafted the questions for the professor, each with the source of the doubt; explained Q3 (which CI) and the two "better" criteria | Questions asked on 2026-11-20 | Used the questions with the professor; the explanations were enough to ask Q3 | Q1-Q5 and Q8-Q11 asked | verified |
| S3-02 | OTHER: analysis | Found that the assignment PDF numbers the milestones 1-7 and the ATENEA page 0-6; checked word by word that the rest of the text is identical | `ASSIGNMENT.md` note | Compared the milestone lists in the PDF and on ATENEA | Follow ATENEA (0-6); familiarization stage = F | verified |
| S3-03 | CODE-GEN + TEXT + TRANS | Renumbered the milestones in scripts, documents and logs (`git mv` of scripts and results) and reorganised `PROJECT_LOG` and this log by stage | Commit `6f2e454` | Opened `results/` and two logs; reviewed the diff of commit `6f2e454` | Adopted | verified |
| S3-04 | CODE-REV + CODE-GEN | Found that `F_familiarization_checks.m` could not be re-run and fixed it (v3); re-ran F and M0 with identical results | `F_familiarization_checks.m` v3; `results/F`, `results/M0` | Read section 7 of `F_checks_log.txt` (three "identical: 1") and the "IDENTICAL" line of `M0_baseline_log.txt` | Adopted | verified |
| S3-05 | OTHER: analysis | Observed that the evaluation speed halves at N = 200 right after a long run in the same MATLAB session (second hypothesis in Q8) | OPEN_QUESTIONS Q8 | Compared episodes/min in the new F log with the M0 log | Speed always measured from a fresh MATLAB session (Q8) | verified |
| S3-06 | OTHER: analysis + TEXT + TRANS | Read the UPC Annex 2 and adapted this log to it (scope column, field mapping, pre-delivery checklist) | Header of this log | Compared the header with Annex 2 in the UPC document | Adopted; Q4 resolved | verified |
| S3-07 | TEXT + TRANS | Updated `OPEN_QUESTIONS` (answers, "Needed by" column, next blocking points); wrote the git workflow section and the per-milestone log rule in `CLAUDE.md` | `OPEN_QUESTIONS.md`, `CLAUDE.md` | Read the `OPEN_QUESTIONS` table and the "Git workflow" section | Adopted | verified |

**AI errors / incidents**
- Claimed `ASSIGNMENT.md` was not verbatim (milestone numbering); wrong, the PDF itself numbers them 1-7. Detected by Claude when checking the PDF, before any change.
- Recorded team decisions (Q4, Q5, Q8, Q9) as professor answers and marked Q2 as resolved. Detected by Roberto; corrected.
- Applied "logs per milestone" as "write every session, tidy at the close". Detected by Roberto; replaced by the per-milestone rule (option B).
- The first re-run of the F script failed and overwrote its log. Detected by Claude; restored from a backup copy, byte-identical.
- Explained Q3 in terms of "our agent" without saying it does not exist yet. Clarified on Roberto's request.

**Team decisions this session (human)**
- Milestones numbered 0-6 as on ATENEA; familiarization stage = F.
- Logs organised by stage; AI-use log kept per milestone (session notes, final rows at the close).
- Keep it simple: use the tools the course provides.
- Train our agent from scratch (professor, Q1); Q2 kept open with a working assumption; Q5, Q8, Q9 decided by the team.

---

## M1 - Make training affordable

**Stage summary (closed 2026-11-26):** AI contributions in M1: the analysis of Victor's F run (Q6 resolved, Q7 decided); the M1 measurement protocol and the code of `scripts/M1_training_speed.m`, dictated step by step by Claude and typed and run by Victor; the proposal and analysis of four optimisations (A robot drawing off x1.6, B training-progress window off x1.37, C accelerator mode no gain, D parallel training not feasible on the laptop); the alternated final measurement (x2.28, 95 % CI x1.5-x3.0); help with the predictions; the PROJECT_LOG and OPEN_QUESTIONS entries. Mechanical checks (logs, recomputation, git) done by Claude and reviewed by Victor; Victor confirmed he can explain the script and the predictions.

### 2026-11-21 to 2026-11-26 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Milestone: M1 (training speed). Sessions on 2026-11-21, 2026-11-25 and 2026-11-26.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M1-01 | OTHER: analysis | Guided the run of `F_familiarization_checks` on Victor's machine (R2024b) and analysed its log: Q6 resolved (episodes identical to Roberto's R2025b run); Q7: about 1.5 times slower than Roberto in a fresh session, not 2 | `results/F/*_victor_R2024b.*`; OPEN_QUESTIONS Q6, Q7 | Checked by Claude (three "identical: 1" in section 7 of the log; 114.3 vs about 150-190 episodes/min); result reviewed by Victor | Q6 resolved; Q7 decided by the team | verified |
| M1-02 | TEXT + TRANS | Drafted and wrote the updates to OPEN_QUESTIONS (Q6, Q7, new Q12), the M1 entries of PROJECT_LOG (each decision with the options considered and their pros and cons) and the final text of V1-01 | `OPEN_QUESTIONS.md`, `PROJECT_LOG.md`, `AI_use_log.md` | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |
| M1-03 | STRUCT | Recommended not to use per-member git branches (conflicts already covered by the pull/commit routine and the binary-file rule) | PROJECT_LOG entry of 2026-11-25 | Discussed by Victor with Roberto | Both keep working on `main` | verified |
| M1-04 | OTHER: explanations | Explained `trainDDPGrobot.mlx` section by section; made a private Spanish page summarising every repository file for Victor (not in the repository) | Explanation in the session; private page | Checked by Claude against the code extracted from the `.mlx` (15 000 episodes, stop at average reward 2.5 over 50, buffer 1e6, minibatch 128, learning rate 5e-5, loads trained05, indexing bug); Victor had read the `.mlx` in MATLAB first | Used as the basis of the M1 script | verified |
| M1-05 | CODE-GEN + CODE-REV | Proposed the measurement protocol (100 episodes, `rng(0)`, fresh MATLAB session, episodes/min and agent steps/s, prediction before each run) and dictated the code of `scripts/M1_training_speed.m` step by step; Victor typed it; Claude reviewed each step on disk and found errors (section titles without a space, missing underscore in the result file name) | `scripts/M1_training_speed.m` | Victor typed every line and confirmed he can explain each block; every run ended "status OK" except the two documented D failures | Adopted as the M1 script | verified |
| M1-06 | OTHER: analysis | Found the visualization block in a copy of `whrobot.slx` and proposed optimisations A (comment it out in memory only), B (no training-progress window), C (accelerator mode) and D (parallel training, with A re-applied on every worker); analysed every log | `results/M1/`; PROJECT_LOG entries A-D | Checked by Claude: 17 logs "status OK" with 8647 agent steps and the episodes/min quoted in PROJECT_LOG, 2 D logs "FAILED" as documented; `whrobot.slx` never modified (only the initial commit touches it); reviewed by Victor | A and B kept; C not kept; D stopped (moved to Q12) | verified |
| M1-07 | OTHER: analysis | Designed the final measurement (before vs A + B alternated, 3 runs each) and computed the factor: mean x2.28, 95 % CI x1.5-x3.0 | PROJECT_LOG entry of 2026-11-26 | Recomputed by Claude (71.0/27.7, 58.9/30.1, 63.5/27.5; t with 2 degrees of freedom); reviewed by Victor | M1 factor reported as x2.3 | verified |
| M1-08 | OTHER: explanations | Helped Victor make his predictions with scenario tables (cost per step and the part each optimisation removes); wrote the wording of the reason for Victor's prediction for D | Predictions in the header of `scripts/M1_training_speed.m` | Victor chose every predicted number and confirmed he can explain the reasoning of each | Declared here: the wording of the D reason is Claude's | verified |

**AI errors / incidents**
- Predictions for A and B were wrong (overestimated A, underestimated B). Detected by the measurements.
- Estimated the run-to-run noise at about 7 % from two runs; it is up to about 15 %. Detected by Claude in the C runs.
- Proposed dropping C after two noisy runs; Victor's cooled-down, alternated repetition showed that the earlier gain was noise. Detected by Victor.
- Assumed MATLAB counted only 2 cores (hybrid CPU); MATLAB detects 10, and the limit of 2 is in the "Processes" cluster profile. Detected by Victor's checks (`feature('numcores')`, `parcluster`).
- Proposed `onCleanup` to close the model after a failure; it does not work in a script run in the base workspace. Detected by Claude before it was implemented.
- Did not foresee that parallel training requires the model saved and unchanged (incompatible with A in memory): one failed run, and MATLAB asked to save `whrobot` (Victor answered No; `whrobot.slx` checked unchanged).

**Team decisions this milestone (human)**
- Q7: Victor runs M1 and the long trainings; both keep working on `main` (Victor with Roberto).
- One change at a time, with a written prediction before every run (professor's rule).
- Victor writes the code himself, guided by Claude.
- Repeat C with the laptop cooled down and alternate configurations (Victor).
- Try D with a 30-45 min limit; stop it when not feasible.
- New open question Q12 (lab virtual desktop); parallel training moved there.
- Complete the 3 pairs of the final measurement; final M1 configuration A + B, factor x2.3.

## M2 - Understand the reward function

**Stage summary (closed 2026-11-30):** AI contributions in M2: the term-by-term explanation of `rewardfun` and the measurement of each term in real episodes (alignment with the logged reward 3e-17); the draft of `M2_reward_analysis.md` (conclusions, options, comparison design) and the prediction, proposed by Claude and accepted by Victor (the change and the training budget were Victor's choices); the code of the M2 scripts, guided step by step by Claude and typed and run by Victor; the Q2 check of the modified reward; the diagnosis of the slow trainings (end-of-episode learning with the default agent options, open in Q13); the analysis of the results (all three predictions met: effort -26 %, mean time +0.34 +/- 0.09 s, success unchanged); the PROJECT_LOG and OPEN_QUESTIONS entries (Q13, Q14). Victor verified the explanations and the source of the diagnosis himself; the numbers were recomputed by Claude and reviewed by Victor. Open: which reward later milestones use (Q14, with Roberto).

### 2026-11-26 to 2026-11-30 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Milestone: M2 (reward function). Sessions on 2026-11-26, 2026-11-27 and 2026-11-30.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M2-01 | OTHER: explanations + OTHER: analysis | Explained `rewardfun` term by term (what each term rewards or penalises, sign, order of magnitude, the sign bug of the effort term) and measured each term in 100 trained15 episodes | `M2_reward_analysis.md` ("Term by term", "Totals"); `results/M2/M2_reward_terms_log.txt` | Victor explained the terms from memory and then checked them against the table: all correct except term 2 (centring), reviewed with Claude. Recomputed reward equal to the logged one to 3e-17 | Basis of the M2 analysis | verified |
| M2-02 | STRUCT + TEXT + TRANS | Drafted `M2_reward_analysis.md`: conclusions 1-7, options for the change and comparison design; proposed the prediction as an example | `M2_reward_analysis.md` | Victor read conclusions 1-7, agrees with all of them and can explain them; conclusion 5 (the effort bonus) was explained again by Claude and is now understood | Change (fix the effort-term sign) and budget (5000 episodes) chosen by Victor; prediction proposed by Claude and accepted by Victor (declared here) | verified |
| M2-03 | CODE-GEN + CODE-REV | Guided step by step `rewards/sign_fixed/rewardfun.m`, `scripts/M2_train.m`, `scripts/M2_train_speed_check.m`, `scripts/M2_evaluate.m` and `scripts/M2_reward_terms.m` (adapted to any agent, action-effort metric, fix for 1-step episodes); Victor typed them; Claude reviewed each on disk | The five files | Victor explained the blocks of the five files and compared his explanation with a summary written by Claude from the code on disk: they matched. Claude checked that the nine M2 logs end with "status OK" (the failed run is documented in PROJECT_LOG) | Adopted as the M2 scripts | verified |
| M2-04 | OTHER: analysis | Checked the Q2 condition for the modified reward before its first evaluation: last-step reward positive at the goal and negative at a crash | PROJECT_LOG entry of 2026-11-26; "Q2 check" lines in `results/M2/M2_reward_terms_sign_fixed_log.txt` and `results/M2/M2_reward_terms_M2_agent_sign_fixed_log.txt` | Victor checked the Q2 lines of both logs (goal at least +4.994, crash at most -2.098) | The sign-fixed agent is evaluated with its own reward (Q2) | verified |
| M2-05 | OTHER: analysis | Diagnosed why the 5000-episode trainings took 17.3 h and 7.0 h instead of the estimated 1.3 h: chunked speed check, and end-of-episode learning with the default agent options (MathWorks documentation, read through a web-fetch subagent) | PROJECT_LOG entry of 2026-11-30 (incident); OPEN_QUESTIONS Q13; `CLAUDE.md` (M1 results) | Victor read the MathWorks `rlDDPGAgentOptions` page himself (LearningFrequency, MaxMiniBatchPerEpoch, NumEpoch): it matches the PROJECT_LOG description and the values printed from the agent. The diagnosis explains the cause only in part (Q13) | Long trainings in a fresh MATLAB session with the laptop idle; learning options left open (Q13) | verified |
| M2-06 | OTHER: analysis | Analysed the evaluation and the effort measurement: differences with their 95 % CI, prediction check, interpretation and limitations | `M2_reward_analysis.md` ("Result") | Recomputed by Claude with a script from the numbers in the logs (time +0.342 +/- 0.091 s; effort -0.225 +/- 0.014; original vs trained15 +0.069 +/- 0.088 s); reviewed by Victor; Victor computed the effort CIs himself in MATLAB | All three predictions met; reported as the M2 result | verified |
| M2-07 | TEXT + TRANS | Drafted and wrote the M2 entries of PROJECT_LOG (3), OPEN_QUESTIONS Q13 and Q14, the M1 line of `CLAUDE.md`, the session notes and the "Result" section of `M2_reward_analysis.md` | `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`, `CLAUDE.md`, `AI_use_log.md`, `M2_reward_analysis.md` | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |
| M2-08 | STRUCT | Proposed the working assumption of Q14: the M3 sweep trains with the original course `rewardfun`; the final reward is decided in M4 | OPEN_QUESTIONS Q14 | Not applicable: a proposal, not a result | Pending: team decision with Roberto (Q14) | not verified (proposal; decision pending) |

**AI errors / incidents**
- Estimated 1.3 h per 5000-episode training from M1's first 100 episodes; the trainings took 17.3 h and 7.0 h. Detected by the training itself.
- Estimated "15 000 episodes in about 50 h"; withdrawn after training 2 took 7.0 h (now 20-50 h). Detected by Claude.
- Predicted 20-30 steps/s in the second chunk of the speed check; it was 11.3. Detected by the measurement.
- Misreported the end time of a background watcher (said 21:30, it was 19:10). Detected by Claude.
- Treated a training as finished while it was still running. Detected by checking the process CPU and the missing log.
- The first diagnostic proposed (timing from `SimulationInfo`) failed: it has one element only. Replaced by the chunked speed check.
- `scripts/M2_reward_terms.m` (dictated by Claude) did not handle 1-step episodes: the first N = 1000 run failed and left `whrobot` open with the visualization commented out (MATLAB asked to save it; Victor answered No; `whrobot.slx` checked unchanged).

**Team decisions this milestone (human)**
- The change to test: fix the sign of the effort term (Victor).
- Training budget: 5000 episodes per training, from evaluating trained02 and trained05 (Victor).
- Accept the prediction proposed by Claude as the team's prediction (Victor).
- Diagnose the slow training before training further (Victor).
- Long trainings in a fresh MATLAB session with the laptop idle (Victor; Q13 to be discussed with Roberto).
- Action effort reported as the per-episode mean with its 95 % CI (Victor).
- Open Q14 (which reward from M3) and decide it with Roberto (Victor).

## M3 - Hyperparameter sweep

**Stage summary (closed 2026-12-07):** AI contributions in M3: the plan under the deadline (mb30 first, plan B) and the explanations for the team decisions on Q3, Q11, Q13 and Q14 (Victor); the scripts `M3_train.m` and `M3_evaluate.m`, written by Claude at Victor's request and explained back by Victor; the predictions, committed before each training; the analysis of the three variants (none adopted: the course settings are kept); the professor's answer to Q2 turned into a rule (Roberto); the reproducibility check on Roberto's laptop (8853 steps instead of 8647: reproducible on each machine, not across machines, episodes identical up to 30), which led to plan B (Roberto, Victor); the PROJECT_LOG, OPEN_QUESTIONS and `CLAUDE.md` texts. Rows verified by the member who worked with Claude; M3-01 partially verified (source of the DDPG argument not checked). All of Claude's predictions in M3 failed.

### 2026-12-01 to 2026-12-03 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Milestone: M3 (hyperparameter sweep). Sessions on 2026-12-01, 2026-12-02 and 2026-12-03. No session notes were written during M3; the rows were built at the closing routine from the session itself.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M3-01 | STRUCT + OTHER: explanations | Proposed the M3 plan under the 11 December deadline: keep 5000 episodes (M2 learning curve), test `MaxMiniBatchPerEpoch` = 30 first (about one gradient step per environment step, as in the original DDPG, Lillicrap et al. 2015), with an adoption rule and a plan B; explained Q3, Q11, Q13 and Q14 for the team decision and what the mini-batches per episode are | OPEN_QUESTIONS answers to Q3, Q11, Q13, Q14; PROJECT_LOG M3 (plan of 2026-12-01); decision page for Roberto (private artifact) | Victor explained the mini-batches correctly; why the episodes cannot be cut and the plan-B rule were incomplete, explained again by Claude and now understood. The source (Lillicrap et al. 2015, Algorithm 1) was not checked | Strategy (mb30 first, plan B), factors of the sweep (learning rate, exploration noise) and Q3, Q11, Q13, Q14 decided by Victor | partially verified (source not checked) |
| M3-02 | CODE-GEN + CODE-REV | Wrote `scripts/M3_train.m` (variant chosen with `m3Variant`, one factor per variant in a `switch`) and `scripts/M3_evaluate.m` (comparison with the reference: 95 % CI of the difference of mean times and of success rates, "significantly worse" rule) as paste-ready code at Victor's request; reviewed both on disk | The two scripts | Victor explained the blocks of both scripts: `rng(0)` and the printed options correct; the `m3Variant` input, what `save` stores and the CI rule were completed or corrected by Claude and are now understood. Claude checked both files on disk and that all M3 logs end with status OK | Adopted as the M3 scripts | verified |
| M3-03 | STRUCT + TEXT | Wrote the predictions for mb30, lr1e4 and noise01 in the header of `M3_train.m` | `scripts/M3_train.m` (header) | Checked with git: each prediction was committed before its training started (d4abeb0, 2026-12-01 11:21, before mb30 at 14:37; 218127a, 17:32, before lr1e4 at 17:34 and noise01) | Accepted by Victor as the team's predictions | verified |
| M3-04 | OTHER: analysis | Analysed the three variants against the reference (differences with their 95 % CI), read the three learning curves (mb30 progress follows gradient steps; lr1e4 collapses and does not recover; noise01 safe but slow) and concluded that the course settings are kept | PROJECT_LOG M3 (results of 2026-12-01 and 2026-12-03) | Victor recomputed the noise01 time difference in MATLAB from the saved evaluation (2.154 +/- 0.130 s, as reported) and compared the three curves with the reference: agrees with all readings and the conclusion | Course settings kept for M4 and M5; `M2_agent_original` stays the best agent | verified |
| M3-05 | OTHER: analysis | Read Roberto's reproducibility check (8853 steps instead of 8647, about 2.5 times slower) and proposed training both variants on Victor's laptop | PROJECT_LOG M3 (decision of 2026-12-01) | Victor checked Roberto's log: 8853 steps, 26.3 episodes/min, R2025b | Both variants on Victor's laptop (Victor) | verified |
| M3-06 | TEXT + TRANS | Drafted and wrote the M3 entries of PROJECT_LOG (5), the OPEN_QUESTIONS answers (Q3, Q11, Q13, Q14) and updates (Q12, Q13), and this section | `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`, `AI_use_log.md` | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents**
- Claude's predictions failed: mb30 "not significantly worse" (19.6 % success), lr1e4 "faster" (0 % success), noise01 mean time "no significant change" (+2.15 s), lr1e4 wall-clock "about 7 h" (11.3 h). Detected by the evaluations.
- The header of `M3_train.m` gives "reference: 7.0 h", but that time is from `M2_agent_sign_fixed` (same options, fresh session); `M2_agent_original` took 17.3 h. Corrected in the PROJECT_LOG table.
- Claude planned both variants in sequence without asking whether the laptop was needed in the morning: noise01 was stopped after about 5 h and rerun. Detected by Victor.
- `M3_evaluate.m` prints "significantly worse in mean time: 0" when there are no successes (mean time NaN). Detected by Claude; noted in PROJECT_LOG.
- Claude told Victor to type `:wq` after vim had already closed (no consequence).

**Team decisions this milestone (human)**
- Find a faster training strategy that can be justified, because of the deadline; accept mb30 first with plan B (Victor).
- Q3 (CI of the difference), Q11 (N = 1000 per variant), Q13 (5000 episodes), Q14 (original reward in M3) (Victor, 2026-12-01).
- Factors of the sweep: learning rate and exploration noise (Victor).
- Train both plan-B variants on Victor's laptop (Victor).
- Stop the first noise01 run and rerun it at night (Victor).
- Keep the course settings for M4 and M5 (Victor).

### 2026-11-23 to 2026-12-01 - Sessions of Roberto Moullec
Tools: Claude (desktop app), Claude Opus 5.5. Sessions on 2026-11-23 (logged here: M1 was closed without Roberto's rows) and 2026-12-01. No session notes were written; the rows were built at the closing routine from the session and the git history.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M3-07 | TEXT + TRANS | Recorded the professor's answer to Q2 (email to Roberto): the modified `rewardfun` is used to train and to evaluate, and the team answers for the sign of the terminal step; turned it into a rule in the Team Work 1 `CLAUDE.md` (check the terminal-step sign before the first evaluation, including goal and crash in the same step) | OPEN_QUESTIONS Q2; `CLAUDE.md` (Team Work 1 rules); PROJECT_LOG entry of 2026-11-23 (commit f095bfb) | Roberto compared the Q2 text in OPEN_QUESTIONS and the rule in `CLAUDE.md` with the professor's email: they match; the goal-and-crash case is the team's own addition, not the professor's | Q2 resolved; rule adopted | verified |
| M3-08 | OTHER: simulation runs + OTHER: analysis | Ran the 100-episode training check (A + B, `rng(0)`) twice on Roberto's laptop (R2025b) in the MATLAB session it drives: 8853 agent steps both times instead of Victor's 8647, 26.3 and 27.9 episodes/min; checked that the agent options match Victor's; compared the steps per episode: identical for episodes 1-30, different from episode 31 (hypothesis: numerical differences between machines or versions, not checked) | `results/M1/M1_training_speed_final_AB_roberto_R2025b{,_run2}.*`; PROJECT_LOG M3 entry of 2026-12-01; OPEN_QUESTIONS Q13 update (commit 64ad58e) | Roberto read both logs (8853 steps; 26.3 and 27.9 episodes/min) and found in MATLAB the first episode that differs from Victor's run 1: episode 31 | Training reproducible on each machine, not across machines | verified |
| M3-09 | STRUCT | Proposed a replacement for the "8647 steps" check: same agent options, reproducible on each machine, and the speed gap of Roberto's laptop understood before long trainings were given to it | OPEN_QUESTIONS Q13 update of 2026-12-01 | Roberto confirmed that the Q13 update of 2026-12-01 states this proposal | Victor chose plan B: both M3 variants on his laptop (M3-05) | verified |
| M3-10 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG entries (Q2 answered; reproducibility check; Claude can pull and push), the Q13 update and the "Who does what" section of the root `CLAUDE.md` | `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`, `CLAUDE.md` (commits f095bfb, 64ad58e, 8c9c26d) | Roberto validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Roberto's sessions)**
- The M1 rule "same 8647 steps with `rng(0)`" was taken to hold on any machine; on Roberto's laptop it gave 8853. Detected by the check itself; documented in PROJECT_LOG M3 and Q13 (the M1 line of `CLAUDE.md` still gives 8647 without naming the machine).
- Claude gave battery power and CPU throttling as possible causes of the speed gap (about 27 vs 64-71 episodes/min); not checked, and in the long M4 trainings Roberto's laptop was not slower (Q13 update of 2026-12-07).

**Team decisions (Roberto)**
- Record Q2 as answered, from the professor's email (Roberto).
- Accept that Claude runs `git pull` and `git push` on Roberto's setup, only with approval (Roberto).

## M4 - Redesign the reward function

**Stage summary (closed 2026-12-10):** AI contributions in M4: the design of the reward variants, one change each, with the terminal-step sign bounds in every `rewardfun.m` header (Q2), and the scripts `M4_train.m` and `M4_evaluate.m` (Victor); the predictions, committed before each training; the reading of each result (early crashes with time028, wandering with crash10, excessive caution with time028crash10) and the M4 table with the lesson "the agent always finds the cheapest failure the reward leaves" (Victor, Roberto); the hedge time028crash5 on Roberto's laptop, the only variant that met the objective (98.2 %, -0.59 s vs trained15), which became the M4 reward; the machine check showing that the evaluation does not depend on the laptop (Roberto); the guidance during the MATLAB hangs on Roberto's laptop; the PROJECT_LOG texts. Rows verified by the member who worked with Claude; M4-01 and M4-06 partially verified. Claude's predictions failed for time028, crash10 and time028crash10; for time028crash5 the time held and the success was better than predicted.

### 2026-12-03 to 2026-12-05 - Sessions of Roberto Moullec
Tools: Claude (desktop app), Claude Opus 5.5; one session also used a claude.ai chat (Claude Opus 5.5). Sessions on 2026-12-03, 2026-12-04 and 2026-12-05.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M4-01 | OTHER: analysis | Read the crash10 training and evaluation logs (106 steps per episode; 0.0 % success, 5.9 % crashes, 94.1 % timeouts) and read them as an agent that avoids the goal and wanders until the timeout; compared them with the prediction (success >= 98 %: refuted) | PROJECT_LOG M4 entry of 2026-12-04 | Roberto compared the crash10 evaluation log with the PROJECT_LOG entry of 2026-12-04: the numbers match. The reading "wanders until the timeout" was not checked on the learning curve | crash10 not adopted | partially verified (interpretation not checked on the learning curve) |
| M4-02 | OTHER: analysis | Compared the machine check (`M2_agent_original` evaluated by Roberto on his laptop, N = 1000, seed 0) line by line with Victor's M2 log: identical, so the evaluation does not depend on the machine | PROJECT_LOG M4 entry of 2026-12-04 | Roberto compared the machine-check numbers with lines 8-15 of `results/M2/M2_evaluate_log.txt`: identical | Evaluation machine-independent; laptop differences are in training only (Q13) | verified |
| M4-03 | OTHER: explanations | Guided the time028crash5 training and evaluation in Roberto's own MATLAB (commands, Windows sleep setting, how to tell a finished run); during two evaluation hangs, measured the MATLAB CPU use and the Simulink cache timestamps (both stopped after about 5-6 min) and advised ending MATLAB and freeing memory | PROJECT_LOG M4 entry of 2026-12-05 (incident) | Roberto confirmed the guidance and the incident as he saw them, and that the PROJECT_LOG entry of 2026-12-05 describes the hangs correctly | Long runs in the member's own MATLAB; the hang recorded without a cause | verified |
| M4-04 | OTHER: analysis | Read the time028crash5 logs (98.2 %, 6.645 +/- 0.056 s; vs trained15 -0.590 +/- 0.084 s, objective met), checked the prediction, converted the learning curve printed by Roberto (scaled by 1e3) and read it (early crashes in episodes 1000-2500, goal from 3000, no plateau); stated the limits (0.3 points above the success threshold, one training, one laptop) | PROJECT_LOG M4 entry of 2026-12-05 | Roberto compared the time028crash5 evaluation log with the PROJECT_LOG entry of 2026-12-05, and the curve table with his MATLAB output | time028crash5 became the M4 reward (Victor's entry of 2026-12-06) | verified |
| M4-05 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG M4 entries of 2026-12-04 and 2026-12-05 and the session notes; after `git pull` changed one sentence of the first entry so as not to contradict Victor's decision to train time028crash10 | `PROJECT_LOG.md`, `AI_use_log.md` | Roberto validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Roberto's sessions)**
- Claude launched the crash10 training (17-28 h expected) in the MATLAB session it drives (MCP); the run stopped without leaving any file and one night was lost. Cause not found (hypotheses: MCP restart, Windows sleep after 3-5 min). Detected by Claude (no process, empty `results/M4`).
- The machine-check command lacked `tw1_setup` (MATLAB error "Unable to find system whrobot"; no effect). Detected by Roberto's MATLAB.
- The claude.ai chat gave a wrong end time for the crash10 training (02:13 instead of 03:13). Detected by Claude reading the log.
- First draft of the 2026-12-04 PROJECT_LOG entry said crash10 "is not combined with time028", contradicting Victor's decision already taken; corrected after `git pull`, before writing.

**Team decisions (Roberto)**
- Run long trainings in Roberto's own MATLAB, plugged in, with sleep set to Never (Roberto).
- Evaluate crash10 although the training looked bad, to test the prediction (Roberto).
- Report results to Victor through the repository, not by message (Roberto).

### 2026-12-03 to 2026-12-06 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Sessions on 2026-12-03, 2026-12-04 and 2026-12-06. Rows built at the closing routine (2026-12-10) from the session notes.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M4-06 | STRUCT + CODE-GEN | Designed the reward variants time028 (time term -0.14 -> -0.28) and crash10 (crash term -2 -> -10), one change each, with the bounds of the terminal-step sign (Q2) in each `rewardfun.m` header; wrote `scripts/M4_train.m` and `scripts/M4_evaluate.m` (comparison with `M2_agent_original` and trained15, objective check) and the task for Roberto | `rewards/time028/`, `rewards/crash10/`, the two scripts; PROJECT_LOG M4 (2026-12-03) | Victor read the header of `rewards/time028/rewardfun.m` and explained that the goal step is always positive because the goal term (+5) outweighs the worst path terms of one step; the exact bound (+4.68) and the crash side were completed by Claude and are now understood. In `M4_evaluate.m` he identified the objective (mean time lower than trained15 and success >= 97.9 %); "significantly" (95 % CI of the difference) was added by Claude | Adopted as the M4 variants and scripts | partially verified (bound and "significantly" completed by Claude) |
| M4-07 | STRUCT + TEXT | Wrote the predictions of time028, time028crash10 and time028crash5 in the header of `M4_train.m` | `scripts/M4_train.m` (header) | Checked by Victor with `git log`: each prediction was committed before its training (2d5dca1, 2026-12-03 13:54, before time028 at 23:24; 8816a5a, 2026-12-04 07:58, before time028crash10 on 2026-12-05 00:30; 34de42d, 2026-12-04 13:59, before time028crash5 on 2026-12-05 12:09) | Accepted by Victor as the team's predictions | verified |
| M4-08 | OTHER: analysis | Read the time028 logs (80.0 %, 6.199 +/- 0.059 s) and its learning curve (episodes 1000-3000 end after about 14 steps, 3.5 s: early crashes) and proposed time028crash10 (time -0.28, crash -10), one change with respect to time028 | PROJECT_LOG M4 (2026-12-04) | Victor checked `M4_evaluate_time028_log.txt`: 80.0 %, 6.199 s, fastest success 4.00 s; he explained that episodes of about 3.5 s, shorter than any success and far from the 30 s timeout, can only be early crashes | time028 not adopted; time028crash10 trained next (Victor) | verified |
| M4-09 | STRUCT | Proposed time028crash5 (time -0.28, crash -5) as a hedge trained in parallel on Roberto's laptop, with its prediction, and wrote the task for Roberto | `rewards/time028crash5/`; PROJECT_LOG M4 (2026-12-04) | Victor checked the first line of `M4_train_time028crash5_log.txt`: MATLAB R2025b, i.e. Roberto's laptop, as decided | Hedge on Roberto's laptop (Victor) | verified |
| M4-10 | OTHER: analysis | Read the time028crash10 logs and learning curve (92.7 %, 9.231 s: a cautious agent that drifts to longer episodes), built the M4 table of the five variants and the reading "the agent always finds the cheapest failure the reward leaves" | PROJECT_LOG M4 (2026-12-06) | Victor compared two rows of the table with their logs (time028crash10 92.7 %, 9.231 s; time028crash5 98.2 %, 6.645 s): as reported; he agrees with the reading | time028crash5 is the M4 reward (Victor) | verified |
| M4-11 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG M4 entries of Victor's sessions (2026-12-03, 2026-12-04 x2, 2026-12-06) and the session notes | `PROJECT_LOG.md`, `AI_use_log.md` | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Victor's sessions)**
- Claude's predictions failed for time028 (success >= 97 % predicted, 80.0 %; mean time 6.5-7.0 s predicted, 6.199 s) and time028crash10 (success >= 97 % and 6.2-7.0 s predicted; 92.7 % and 9.231 s). For time028crash5 the mean time held (6.2-6.8 s predicted, 6.645 s) and the success was higher than predicted (90-97 %, 98.2 %). Detected by the evaluations.

**Team decisions (Victor)**
- Two variants in parallel, one per laptop (Victor, 2026-12-03).
- time028 not adopted; train time028crash10 next without waiting for crash10 (Victor, 2026-12-04).
- Train the hedge time028crash5 on Roberto's laptop (Victor, 2026-12-04).
- time028crash5 is the M4 reward; close M4 without another round of variants (Victor, 2026-12-06).

## M5 - Final long training

**Stage summary (closed 2026-12-10):** AI contributions in M5: the M5 plan (continue the M4 agent in chunks of 5000 episodes, buffer saved, warm-up when it is empty) and the scripts `M5_train.m`, `M5_evaluate.m` (Victor); the -20 % improvement plan, its rules (one change per run, empty buffer when the reward changes, selection on seed 1 and report on seed 0, adoption by the 95 % CI of the difference) and the rough physical bound of 5.61 s (Roberto); the scripts `M5x_train.m`, `M5x_evaluate.m` and the reward time035crash625 with its sign bounds (Victor); the checks that noise and learning-rate changes take effect on a loaded agent (Roberto); the reading of every run (chunks 1-2, time035crash625, noise01, noise01lr, time035noise01) against rules fixed before training; the proposal after the professor's clarification of the success limit (Roberto); the diagnosis of the training lost to a Windows Update restart (Victor); the PROJECT_LOG, OPEN_QUESTIONS and proposal texts. Final agent: time035noise01 snap5, 98.4 %, 6.006 s, -17.0 % vs trained15. Rows verified by the member who worked with Claude; M5-01 partially verified (bound script not re-run). Claude's predictions were conservative for chunks 1-2 and too optimistic for the time-pressure reward.

### 2026-12-07 to 2026-12-10 - Sessions of Roberto Moullec
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Sessions on 2026-12-07, 2026-12-08, 2026-12-09 and 2026-12-10. Rows built at the closing routine from the session notes and the session itself.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M5-01 | OTHER: analysis + OTHER: simulation runs | Checked the M5 result against the assignment (chunk 2, -14.0 %: "good" met; "excellent" = 5.79 s not met); estimated a rough physical lower bound of the mean time to goal with a Monte Carlo of the start positions, in a Python script it wrote and ran (5.61 s with no time lost turning, 6.35 s with the turn half overlapped, 7.09 s turning first), so "excellent" is unlikely; argued for continuing the trained agent rather than restarting from zero in the time left | `propuestas_mejora_roberto.md`, sections 1-2 and appendix (commit 7cc97b2) | Roberto recomputed 7.235 x 0.8 = 5.79 s and (6.221 - 7.235) / 7.235 = -14.0 %, and compared the assumptions of section 2 with the environment facts in the Team Work 1 `CLAUDE.md` (maximum acceleration 0.5 m/s^2, maximum speed 5 m/s, start region). The bound script was not re-run | Team aims at -20 % by continuing the trained agent | partially verified (bound script not re-run) |
| M5-02 | STRUCT + OTHER: explanations | Wrote Roberto's improvement proposals: seven strategies ranked best to worst with the likely gain, an optimistic case, the probability of meeting the rule, risk and cost; a two-round plan split between the two laptops; the rules fixed before training (one change per run; empty buffer and 10 000 warm-up steps when the reward changes, buffer kept otherwise; snapshots every 1000 episodes, selection on seed 1, report on seed 0; adoption by the 95 % CI of the difference) | `propuestas_mejora_roberto.md`, sections 3-7 (commit 7cc97b2) | Roberto compared section 6 with Victor's plan entry ("M5 reopened", 2026-12-08) and the header of `scripts/M5x_train.m`, and the predictions with the results: noise 0.1, -0.05 to -0.15 s predicted, -0.131 s measured (met); time pressure, -0.15 to -0.25 s, -0.090 s (missed); half learning rate, -0.03 to -0.10 s, -0.034 s not significant (inside the range, at its edge); combination, -0.25 to -0.35 s, -0.215 s (missed, close); whole plan "most likely -16 % / -17 %", -17.0 % (met) | Plan and rules adopted by Victor, round 1 = strategies 1 and 2 (PROJECT_LOG, 2026-12-08) | verified |
| M5-03 | CODE-GEN + OTHER: analysis | Before round 1, wrote a MATLAB check that Roberto ran in his own MATLAB: R2025b loads the R2024b agent with its buffer (350 816 experiences), and setting `NoiseOptions.StandardDeviation` on a loaded agent changes its exploration (std of the exploration actions around the greedy action [0.090 0.150] -> [0.029 0.048], x 0.32); guided the chunk 2 reference evaluation on seed 1 (99.3 %, 6.196 +/- 0.044 s) | PROJECT_LOG noise01 entry; `results/M5/M5x_chunk2_seed1.*` (commit ace5b6e) | Roberto computed 0.029 / 0.090 = 0.048 / 0.150 = 0.32 (expected 0.1 / 0.3 = 0.33) from the output he pasted, and compared `M5x_chunk2_seed1_log.txt` with the PROJECT_LOG numbers | Noise change trusted; chunk 2 on seed 1 as the round 1 reference | verified |
| M5-04 | OTHER: explanations | Guided Roberto's long runs in his own MATLAB (noise01 and noise01lr: training, seed 1 and seed 0 evaluations): commands, laptop plugged in and awake, progress read from the snapshot files; found that the first seed 1 evaluation of noise01lr had hung (MATLAB at 0 % CPU for hours, no result files; cause not known, Claude's hypothesis that the robot drawing stalls with the screen off not verified) and that the slower training block 2 of noise01lr coincided with a Windows update task, with no standby (Windows event log) | PROJECT_LOG noise01lr entry (block 2) | Roberto confirmed the hang as he saw it (relaunched, finished in 52 min) and checked the snapshot times of noise01lr (01:28, 02:05, 02:35, 03:05, 03:34: the 37-min gap is between snapshots 1 and 2) | Long runs in Roberto's own MATLAB; the hang recorded without a cause | verified |
| M5-05 | OTHER: analysis | Read the noise01 training and evaluations: selection on seed 1 (snap5, 99.0 %, 6.066 s); report on seed 0 (98.5 %, 6.090 +/- 0.041 s; -0.131 +/- 0.058 s vs chunk 2, significant; -15.8 % vs trained15); checked that the seed 0 gain equals the seed 1 gain (-0.131 vs -0.129 s: the selection did not inflate it) and the prediction (met) | PROJECT_LOG noise01 entry (commit aae6731) | Roberto compared `M5x_noise01_seed1_log.txt` and `M5x_noise01_seed0_log.txt` with the entry: the numbers match | noise01 snap5 adopted (rule fixed before training) | verified |
| M5-06 | OTHER: explanations + STRUCT | After the professor's clarification that the success limit comes from our own baseline (>= 97.9 %, not 98.3 %), showed the four agents under both limits, explained what it changes (only the round 2 branch: time035crash625 now passes; no result is wrong) and wrote a proposal for Victor without changing the scripts or Q10: adoption at >= 97.9 %, selection kept at >= 98.3 %, branch "both improve" with its two runs, and the script changes | `propuestas_mejora_roberto.md`, section 8 (commit e66884d) | Roberto checked the table of section 8 against the seed 0 logs of the four agents, and that Victor's commit 9802c31 applies the proposal (adoption >= 97.9 %, selection >= 98.3 %, the two runs) | Adopted by Victor (PROJECT_LOG "M5x round 2 decided", 2026-12-08) | verified |
| M5-07 | OTHER: simulation runs + OTHER: analysis | Checked in the MATLAB session it drives that the noise01lr learning-rate change takes effect on a loaded agent: two copies of noise01 snap5, same seed, learning rate 5e-5 vs 2.5e-5; after 2 episodes the parameter step ratio was 0.63-0.67 (up to 100 sequential updates per episode), and with a single update on the same minibatch 0.5001 (actor) and 0.5000 (critic); nothing saved | PROJECT_LOG noise01lr entry (commit c449529) | Roberto saw the outputs during the session (2026-12-08) and checked line 5 of `M5x_noise01lr_train_log.txt` (LearnRate 2.5e-05 for actor and critic) | noise01lr launched with the change | verified |
| M5-08 | OTHER: analysis | Read the noise01lr training and evaluations: selection on seed 1 (snap3; the five snapshots within 0.03 s); report on seed 0 (98.3 %, 6.056 +/- 0.041 s; -0.034 +/- 0.058 s vs noise01 snap5, not significant; -16.3 % vs trained15); explained why a gain that is not significant, with lower success and more training, is not adopted under the rule fixed before training; checked the prediction (time inside the range, at its weak end) | PROJECT_LOG noise01lr entry (commit c449529) | Roberto recomputed 6.056 - 6.090 = -0.034 s and sqrt(0.041^2 + 0.041^2) = 0.058 s: the interval crosses 0 | noise01lr not adopted (Roberto) | verified |
| M5-09 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG entries (noise01, noise01lr), the proposals file, the M5 session notes, the Q10 update and this section | `PROJECT_LOG.md`, `propuestas_mejora_roberto.md`, `AI_use_log.md`, `OPEN_QUESTIONS.md` (commits 7cc97b2, aae6731, e66884d, c449529, c9ccb9c) | Roberto validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Roberto's sessions)**
- The proposal over-estimated the time-pressure reward (-0.090 s measured vs -0.15 to -0.25 s predicted, with 98.0 % success) and the combination (-0.215 s vs -0.25 to -0.35 s, after 10 000 episodes instead of one night). Detected by the evaluations.
- The first learning-rate test (2 episodes) gave a ratio of 0.63-0.67 instead of the 0.5 Claude expected, because the agent learns between episodes in batches of up to 100 minibatches; two more runs (1 step, 1 episode) did not learn at all before a 2-episode run with one minibatch isolated a single update. Detected by Claude.
- A line-ending check with Git Bash tools falsely reported that PROJECT_LOG had lost its CRLF; rechecked by counting bytes. Detected by Claude.
- The first seed 1 evaluation of noise01lr hung (MATLAB at 0 % CPU, no files), as in M4; cause not known. Detected by Claude (CPU use and missing files).

**Team decisions (Roberto)**
- Aim at -20 % by continuing the trained agent, not restarting from zero (Roberto and Victor).
- Write the improvement proposals for Victor to decide (Roberto).
- Propose the change of limit after the professor's clarification instead of applying it; Victor decides (Roberto).
- Check that the learning-rate change takes effect before launching noise01lr (Roberto).
- Keep the rule fixed before training: noise01lr not adopted although -16.3 % (Roberto, 2026-12-10).

### 2026-12-06 to 2026-12-10 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Sessions on 2026-12-06, 2026-12-07, 2026-12-08, 2026-12-09 and 2026-12-10. Rows built at the closing routine (2026-12-10) from the session notes.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M5-10 | STRUCT + CODE-GEN | Proposed the M5 plan (continue the M4 agent time028crash5 in chunks of 5000 episodes on Victor's laptop; only the end-of-chunk agent evaluated; NumWarmStartSteps = 10000 because the saved M4 agent had an empty buffer; buffer saved with the agent) and wrote `scripts/M5_train.m` and `scripts/M5_evaluate.m` with the predictions in the header | The two scripts; PROJECT_LOG M5 (2026-12-06) | Victor checked both training logs: buffer at start 0 in chunk 1 and 178 887 in chunk 2; he explained that the warm-up is needed because an empty buffer gives nothing to learn from (small, correlated minibatches completed by Claude). Predictions committed before training (633e8de, 2026-12-06 09:55, before chunk 1 at 11:41; a54f43f, 23:44, before chunk 2 at 23:50) | M5 plan and scripts adopted (Victor) | verified |
| M5-11 | OTHER: analysis + TEXT | Read chunk 1 (98.5 %, 6.359 s) and chunk 2 (98.6 %, 6.221 +/- 0.042 s, -14.0 % vs trained15, 15 000 episodes, 18.08 h) and closed M5; updated OPEN_QUESTIONS (Q2 summary row, Q12 decided: lab VDI not used, Q13 with the M4-M5 speeds, next blocking points) | PROJECT_LOG M5 (2026-12-06, 2026-12-07); `OPEN_QUESTIONS.md` (commit 939e43f) | Victor checked `M5_evaluate_chunk2_log.txt`: 98.6 %, 6.221 s, -14.0 %, objective met (1) | chunk 2 is the M5 agent; M5 closed, later reopened (Victor) | verified |
| M5-12 | STRUCT + CODE-GEN | Proposed an improvement plan towards -20 % (its first version reused the chunk 2 buffer with a changed reward; Roberto's plan was adopted instead); wrote `scripts/M5x_train.m` and `scripts/M5x_evaluate.m` (one change per run, snapshots every 1000 episodes, selection on seed 1 and report on seed 0, predictions and adoption rule in the header) and the reward `rewards/time035crash625/rewardfun.m` with its terminal-step bounds (Q2) | The two scripts and the reward; PROJECT_LOG M5 (2026-12-08) | Victor read the header of `rewards/time035crash625/rewardfun.m` and explained the same-step case: +5 - 6.25 = -1.25 (at most -1.44 with the path terms), negative, so `TW1_evaluate` counts it as a crash. Prediction committed before training (76170a2, 2026-12-08 00:10, before time035crash625 at 00:30) | Roberto's plan adopted; scripts and reward used in round 1 (Victor) | verified |
| M5-13 | OTHER: analysis | Read round 1: time035crash625 (98.0 %, 6.131 s, -15.3 %; faster but not adopted under the 98.3 % rule; snapshots 3 and 4 checked to be different agents) and Roberto's noise01 (98.5 %, 6.090 s, -15.8 %; adopted); proposed round 2 (time035noise01 and noise01lr, one change each, predictions and rule written before training) | PROJECT_LOG M5 (2026-12-08, two entries); `scripts/M5x_train.m` (round 2 header) | Victor checked `M5x_time035crash625_seed0_log.txt`: 98.0 %, 6.131 s, -15.3 %, adoption 0 (rule then >= 98.3 %); he ran the `isequal` check himself (0: different agents) | time035crash625 not adopted; noise01 adopted; round 2 runs decided (Victor) | verified |
| M5-14 | OTHER: analysis + OTHER: explanations | Found in the Windows System log that a Windows Update restart at 03:08 had killed the first time035noise01 training (nothing saved) and gave the steps to relaunch it safely (updates paused, sleep never); read the training and both evaluations (98.4 %, 6.006 +/- 0.040 s, -0.084 +/- 0.057 s vs noise01 snap5, -17.0 % vs trained15) | PROJECT_LOG M5 (2026-12-10) | Victor checked `M5x_time035noise01_seed0_log.txt`: 98.4 %, 6.006 s, -17.0 %, adoption 1; he saw that the laptop had restarted (MATLAB closed, no files); the System log itself was not checked by him. Prediction committed before training (9802c31, 2026-12-08 18:04, before the relaunch on 2026-12-09 16:57) | Relaunched; time035noise01 snap5 is the final agent (Victor) | verified |
| M5-15 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG entries of Victor's sessions (2026-12-06 to 2026-12-10), the OPEN_QUESTIONS updates and the session notes | `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`, `AI_use_log.md` | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Victor's sessions)**
- The first improvement plan reused the chunk 2 buffer, collected with another reward; corrected by Roberto's plan (empty buffer when the reward changes). Detected by Roberto.
- Claude said the training progress would appear on screen; `tw1_run_logged` (evalc) shows it only at the end, so progress was read from the snapshot files. Detected by Victor.
- Claude referred to "the commands above" and Victor could not find them; since then every command is repeated in full in the closing message. Detected by Victor.
- Predictions: chunks 1 and 2 were conservative (a significant gain happened although "no significant change" was the most likely outcome) and chunk 1's wall-clock was underestimated (6.9 h vs 4.5-6 h); time035crash625 gained -0.090 s vs -0.15 to -0.25 s predicted and took 9.06 h vs 6-7 h. time035noise01's prediction held. Detected by the evaluations.
- Incident (not an AI error): the first time035noise01 launch was lost to a Windows Update restart at 03:08 on 2026-12-09.

**Team decisions (Victor)**
- Continue the M4 agent in chunks of 5000 episodes on Victor's laptop; chunk 2 after chunk 1 (Victor, 2026-12-06).
- Close M5 at -14.0 %, then reopen it with Roberto to aim at -20 % (Victor and Roberto, 2026-12-08).
- Adopt Roberto's plan instead of Claude's first one (Victor, 2026-12-08).
- Apply the professor's success limit (>= 97.9 %) to adoption in round 2, keeping >= 98.3 % for selection; branch "both improve" (Victor, 2026-12-08).
- Relaunch time035noise01 by day with Windows Update paused; adopt it as the final agent (Victor, 2026-12-09/10).

## M6 - Presentation

**Stage summary (closed 2026-12-10):** AI contributions in M6: the outline, slide texts, timed speaker notes and the generation of the deck with own charts from the N = 1000 logs, and the derived differences vs trained15 (-1.229 +/- 0.075 s; -0.5 +/- 1.0 points) (Victor); the review of the deck against the logs (Roberto); the changes from that review and the charts redrawn with shapes for Google Slides (Victor); the explanations used to prepare the talk; the PROJECT_LOG and Q9 texts. M6-01 to M6-04 verified by Victor; M6-05 partially verified. AI errors: a first build that PowerPoint could not open, charts that broke in Google Slides, a slide title that overstated the result.

### 2026-12-10 - Sessions of Victor Gargallo
Tools: Claude (desktop app, Code tab), Claude Opus 5.5. Session on 2026-12-10. Rows built at the closing routine (2026-12-10) from the session itself.

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M6-01 | STRUCT + TEXT + CODE-GEN | Proposed the outline (10 slides, about 8 min, half each), wrote the slide texts and timed speaker notes, and generated the deck with a pptxgenjs script kept outside the repository (own charts from the N = 1000 logs, the two `TW1_evaluate` figures); computed the differences vs trained15 not printed by any log (-1.229 +/- 0.075 s, -0.5 +/- 1.0 points) with the Q3 method; checked the rendered slides in PowerPoint | `presentation/TW1_presentation.pptx` (commit 3e2187a) | Victor recomputed sqrt(0.040^2 + 0.063^2) = 0.0746, i.e. +/- 0.075 s as on slides 2 and 8, and reviewed every slide before accepting the deck | Adopted as the team's presentation (Victor) | verified |
| M6-02 | TEXT + OTHER: design | Applied Roberto's review (trained from scratch, lesson 2, round 2 run not adopted, total cost and same-budget comparison, scaling line, axis from 0, CI values, cropped histograms); after Victor saw the native charts break in Google Slides, redrew the three charts with shapes (decimal point, same values) | `presentation/TW1_presentation.pptx` (commits 77eb72b, 3e38283) | Victor checked the last upload in Google Drive: slides 4, 5 and 7 show the labels and decimal points; the review points were applied as Roberto proposed, except the decimal comma, accepted and then solved by the shape charts | Review applied; the team presents from Google Drive (Victor) | verified |
| M6-03 | OTHER: explanations | Explained the slides Victor presents: the evaluation rules (N = 1000, same seed; 95 % CI of the difference), the course reward term by term (M2) and the three learning settings (M3) | Session only | Victor explained rule 4 in his own words and applied it: the success difference (-0.5 +/- 1.0 points) includes 0, so it can be chance; the time difference (-1.229 +/- 0.075 s) excludes 0 | Used to prepare the talk (Victor) | verified |
| M6-04 | TEXT + TRANS | Drafted and wrote the PROJECT_LOG M6 entries (presentation; correction: charts redrawn with shapes) and the Q9 update | `PROJECT_LOG.md`, `OPEN_QUESTIONS.md` (commits b0b3247, d7cef7e) | Victor validated every text before it was written; Claude read each file back on disk | Adopted | verified |

**AI errors / incidents (Victor's session)**
- The first build of the deck did not open in PowerPoint (data labels on a combined bar and line chart). Detected by Claude when rendering it; fixed before delivery.
- Claude did not foresee that native PowerPoint charts lose their labels in Google Slides, where the team presents. Detected by Victor; charts redrawn with shapes.
- The first title of slide 2 ("same reliability") claimed more than the data show. Detected by Claude during the visual check; changed to "success not significantly lower".
- Roberto's review found four content problems (wording suggesting we started from trained15, lesson 2 overstated, round 2 shown without the run not adopted, training cost of the final chain only). Detected by Roberto; all corrected.
- Claude created an empty folder `C:\Temp_tw1` outside the project by mistake and could not delete it (blocked); Victor was told to remove it.

**Team decisions (Victor)**
- PowerPoint, in English, about 8 minutes, half each; timed speaker notes (Victor, 2026-12-10).
- Own charts from the saved N = 1000 results (closes Q9) (Victor).
- Apply Roberto's review; accept the decimal comma (later solved) (Victor).
- Present from Google Drive; charts redrawn with shapes (Victor).

### 2026-12-10 - Session of Roberto Moullec (row added by Victor at the closing routine)

| ID | Annex 2 scope | What the AI did | Output | Human verification | Decision | Status |
|---|---|---|---|---|---|---|
| M6-05 | OTHER: analysis + TEXT | Reviewed the first version of the deck (commit 3e2187a): checked every number against the logs and proposed four content changes (trained from scratch, lesson 2, round 2 run not adopted, total cost) and five minor ones | `presentation/review_roberto.md` (commit 2326188) | Victor checked that each point was applied in commit 77eb72b (see M6-02); Roberto's own check of the review was not recorded before the submission deadline | Applied by Victor, except the decimal comma (accepted, then solved by the shape charts) | partially verified (Roberto's check not recorded) |
