# Project log - SON Team Work 1

## Scope
Records why the project is set up and run the way it is: folder structure and locations, repository and git conventions, shared helper code (`tw1_setup`, `tw1_run_logged`), ANY modification of an original course file, team decisions and conventions, and incidents that could affect files or results.

Not recorded: experiment results (`results/` and the future experiments log), AI contributions as such (`AI_use_log.md`), open questions (`OPEN_QUESTIONS.md`), and small changes that the git history already explains.

Rule of thumb: would the other team member need this to work correctly, or to understand why something is the way it is?

## Rules
- Organised by stage: one `##` section per stage (F = familiarization, then M0 ... M6 = the assignment milestones, numbered as on ATENEA), entries as `###` inside it.
- During a stage: append entries to its section, newest at the bottom. Never rewrite history: a correction is a new entry.
- When a stage closes: review and tidy its section once, and add a short **stage summary** at the top (what was done, key decisions, open questions carried over). After that, the section is not edited.
- One-off exception (2026-11-20): the whole log was reorganised by stage and renumbered; see the last entry of M0.
- Every entry names its author (team member, and whether with Claude or by hand).

## Entry template
```
### YYYY-MM-DD - Title
- Type: infrastructure | decision | convention | incident
- Author: <member> (with Claude / by hand)
- Why:
- What:
- Files affected:
- Verification:
- Links: (OPEN_QUESTIONS IDs, results files, AI_use_log IDs)
```

---

## F - Familiarization (not an official milestone)

**Stage summary (closed 2026-11-20):** familiarization with the course files and set-up of the shared tooling, before the first official milestone. Environment, `rewardfun` and `trained15` documented in `CLAUDE.md` (stage F results); `F_familiarization_checks.m` written and run. Tooling: `tw1_setup` (paths, Simulink cache inside the project), `tw1_run_logged` (evalc-based logs). Project moved out of OneDrive to `C:\Users\rober\SON_MATLAB` (future repository root). Conventions: rules on original course files, verification of every file write, scope of the three logs. Open questions carried over: Q1-Q6 (`OPEN_QUESTIONS.md`).

### 2026-11-19 - Simulink cache moved out of OneDrive
- Type: infrastructure
- Author: Roberto Moullec with Claude (desktop app + MATLAB MCP).
- Why: the project folder is synced by OneDrive; Simulink build artefacts change on every
  compilation and would be uploaded continuously during long training runs.
- What: new helper `tw1_setup.m` sets Simulink CacheFolder and CodeGenFolder to
  `C:\SON_cache` (outside OneDrive) and adds the project paths; every script calls it first.
  The old `Team Work 1\cache\` (28 files, 381.5 KB, regenerable) was deleted with `rmdir`.
- Files affected: `tw1_setup.m` (new), `cache/` (deleted).
- Verification: `Simulink.fileGenControl('getConfig')` reports C:\SON_cache; the old folder
  no longer exists; the F rerun compiled the model into the new cache without errors.
- Links: superseded by "Cache moved back inside the project (option B)".

### 2026-11-19 - Output logging without diary
- Type: infrastructure
- Author: Roberto Moullec with Claude.
- Why: `diary` writes nothing when MATLAB is driven through the MCP server (F log: 0 bytes).
- What: `tw1_run_logged.m` runs a script inside `evalc` and writes its full output, with a
  header and footer, to the log file. Test: 96 characters captured, 96 bytes written.
- Files affected: `tw1_run_logged.m` (new).
- Verification: the F v2 log (10 KB) contains every section.
- Links: AI_use_log S1-05.

### 2026-11-19 - F rerun (v2) and reproducibility
- Type: infrastructure
- Author: Roberto Moullec with Claude.
- Why: the first F log was empty and some checks had been run ad hoc, outside the script.
- What: F extended with the ad-hoc checks of the first session and rerun with the logger (213 s).
- Files affected: `F_familiarization_checks.m` (v2), `results/F/F_checks_log.txt`,
  `results/F/F_checks_results.mat`.
- Verification: same seed gives episode-by-episode identical results to the first session
  (trained15 N=20 seed 0 and N=200 seed 1; robotmodel agent N=200 seed 1).
- Links: AI_use_log S1-06.

### 2026-11-19 - Pair-work adjustments
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: the project is done by two team members on two computers, each with Claude Code.
- What:
  - `tw1_setup.m`: cache folder is machine-specific: environment variable `SON_CACHE` if set,
    otherwise `C:\SON_cache` (Windows) or `~/SON_cache` (macOS/Linux).
  - `tw1_run_logged.m`: hyperlink filter fixed (`<a [^>]*>(.*?)</a>`), so logs are plain text.
  - Test file `results\F\evalc_test.txt` deleted.
  - `AI_use_log.md` gained a "Team member" column; `CLAUDE.md` gained a pair-work section and
    no longer contains machine-specific absolute paths.
- Files affected: `tw1_setup.m`, `tw1_run_logged.m`, `AI_use_log.md`, `CLAUDE.md`,
  `results/F/evalc_test.txt` (deleted).
- Verification: filter tested on both hyperlink formats found in the F log; `tw1_setup("F")`
  returns C:\SON_cache on Roberto's machine; Code Analyzer reports no issues.

### 2026-11-19 - Cache moved back inside the project (option B)
- Type: decision
- Author: Roberto Moullec with Claude.
- Why: team decision. With the project leaving OneDrive and going to git, the cache only needs
  to stay out of the repository, which `.gitignore` does. Keeping it inside the project means
  nothing is created outside the project folder on either computer.
- What: `tw1_setup.m` now uses `<project>/cache/` (no `SON_CACHE` variable, no `C:\SON_cache`).
  `C:\SON_cache` (28 regenerable files, 381 KB) deleted with `rmdir`. `cache/` must be listed
  in `.gitignore` when the repository is created.
  Incident: the first call ran the OLD `tw1_setup.m` (see next entry), so Simulink was briefly
  pointed at the deleted folder and `C:\SON_cache` was re-created. Fixed by writing the correct
  file and re-running `tw1_setup`; `C:\SON_cache` deleted again.
- Files affected: `tw1_setup.m`, `C:\SON_cache` (deleted).
- Verification: see "End-of-session verification" below.

### 2026-11-19 - Incident: stale files written to the project folder
- Type: incident
- Author: Roberto Moullec with Claude.
- Why (what happened): Claude's file-copy tool, when the same file was copied a second time,
  wrote the FIRST version again. Found because MATLAB kept running the old `tw1_setup.m`.
- What: all files re-copied under fresh names and compared byte by byte with the intended
  version on disk. New rule (in `CLAUDE.md`): after writing any file, verify the on-disk
  content; after changing a `.m` file, run `clear <name>; rehash` before calling it from MATLAB.
- Files affected (device copy older than intended): `tw1_setup.m`, `tw1_run_logged.m`
  (hyperlink fix missing), `CLAUDE.md` and `AI_use_log.md` (pre pair-work versions).
  Not affected: `F_familiarization_checks.m` (so the F v2 run used the correct script) and
  `PROJECT_LOG.md`. The claude.ai project copy of `CLAUDE.md` was correct.
- Verification: byte-by-byte comparison, see "End-of-session verification" below.

### 2026-11-19 - Rule on original files clarified; open-questions file created
- Type: convention
- Author: Roberto Moullec with Claude.
- What:
  - Original course files MAY be modified if the work requires it, but only with explicit team
    approval, preferably on a renamed copy (the headline result must be measured on the
    unmodified model), and every change is recorded here (file, block, parameter, old/new value).
    `TW1_evaluate.m` is never modified (assignment rule).
  - `OPEN_QUESTIONS.md` created: open questions with severity A (blocking / may affect the
    grade), B (important), C (minor), owner and status.
- Files affected: `CLAUDE.md`, `OPEN_QUESTIONS.md` (new).

### 2026-11-19 - End-of-session verification
- Type: infrastructure
- Author: Roberto Moullec with Claude.
- Verification: all 7 project files written this session (`CLAUDE.md`, `AI_use_log.md`,
  `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`, `tw1_setup.m`, `tw1_run_logged.m`,
  `F_familiarization_checks.m`) compared byte by byte with the intended versions: identical.
  MATLAB: `tw1_setup("F")` returns `<project>/cache`; Simulink CacheFolder points there;
  `C:\SON_cache` no longer exists.

### 2026-11-19 - Project moved out of OneDrive and renamed
- Type: infrastructure
- Author: Roberto Moullec (move and rename done by hand in Windows Explorer); verification by Claude.
- Why: OneDrive and git must not manage the same folder (both sync and can overwrite each other);
  GitHub will be the backup. The course PDFs and zip files are not project code, so they were left out.
- What: `OneDrive\Escritorio\SON` moved to `C:\Users\rober\SON`, then renamed to
  `C:\Users\rober\SON_MATLAB`, keeping only `Team Work 1/` (the course PDFs and zips stay elsewhere).
  This folder will be the root of the GitHub repository (Team Work 1 and Team Work 2).
  Machine-specific follow-up (Roberto): Claude desktop > Extensions > MATLAB > Initial Working
  Folder set to the new path.
- Files affected: whole project folder (location and name).
- Verification: every file present with the same size and modification time as before the move;
  the 7 project files identical byte by byte to the intended versions (checked after the move);
  in MATLAB, `tw1_setup` and `rewardfun` resolve to the new location and Simulink's cache folder
  is `<project>/cache`.

### 2026-11-19 - Log conventions defined
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: decide what each log records, so the logs stay useful and short.
- What: scope, rules and entry template of this file; structure and scope of `AI_use_log.md`
  (tools table, one section per session, contributions table, AI errors/incidents, team
  decisions). Claude drafts every AI-log field, including the verification, from what the team
  member states; the team member validates or modifies it before it is written.
- Files affected: `PROJECT_LOG.md`, `AI_use_log.md`, `CLAUDE.md`.

---

## M0 - Reproduce the baseline

**Stage summary (closed 2026-11-20):** baseline reproduced (trained15, N = 1000, seed 0: 98.9 %, 7.235 +/- 0.063 s, penalised 7.486 s), identical on R2024b (Victor) and R2025b (Roberto). GitHub repository created. Milestones renumbered 0-6 (F = familiarization). Logs organised by stage; AI-use log kept per milestone and adapted to Annex 2; git workflow documented. Professor: train from scratch (Q1). Open questions carried over: Q6, Q7 (needed by M1), Q2 (M2), Q3, Q11 (M3), Q10 (M5).

### 2026-11-20 - Victor's M0 baseline integrated and reproduced
- Type: decision
- Author: Roberto Moullec with Claude (Victor's files reviewed and integrated; Victor not present).
- Why: Victor had already run the baseline (his "Hito 0" = official milestone 0, M0) on his own
  machine; we keep his result, make it reproducible with a script, and check it.
- What:
  - Victor's result files copied unchanged (renamed only) to `results/M0/`:
    `baseline_R.mat` -> `M0_baseline_trained15_N1000_seed0_victor_R2024b.mat` (variable `Rbase`),
    `hito0_baseline_N1000.fig` -> `M0_baseline_trained15_N1000_seed0_victor_R2024b.fig`.
  - Victor's `originales/` folder not copied: identical to the course files already in the project
    (`TW1_evaluate.m` differs only in line endings; `trainDDPGrobot.mlx` only in saved outputs).
  - Victor's `registro.docx` migrated to `AI_use_log.md` (session V1, pending Victor's validation);
    the .docx itself is not kept in the project.
  - New script `M0_baseline.m` (run through `tw1_run_logged`): output split into
    [required by M0] and [added for rigour].
  - `OPEN_QUESTIONS.md`: "working assumption for M0" added to every question; Q6 partially
    resolved (Victor: Windows, MATLAB R2024b, Claude); Q7 added and corrected (evaluation speed).
- Files affected: `M0_baseline.m` (new), `results/M0/` (new: Victor's two files,
  `M0_baseline_log.txt`, `M0_baseline_results.mat`, `M0_baseline_figure.fig/.png`),
  `OPEN_QUESTIONS.md`, `AI_use_log.md`.
- Verification: copied files byte-identical to Victor's originals; Roberto's run (R2025b,
  N = 1000, seed 0) gives the SAME counts and the same 989 episode times as Victor's (R2024b).
- Links: results/M0/M0_baseline_log.txt; OPEN_QUESTIONS Q3, Q6, Q7; AI_use_log V1-01.

### 2026-11-20 - Open questions Q8 and Q9 added
- Type: decision
- Author: Roberto Moullec with Claude.
- What: Q7 split: Q7 keeps only Victor's slower evaluation; new Q8 (B) on why the evaluation
  speed drops with N (to resolve in M1 with a fixed measurement protocol). New Q9 (C): whether a
  clearer figure than the one from `TW1_evaluate` may be used. Team decision: for now, use only
  the `TW1_evaluate` figure (no extra figure script).
- Files affected: `OPEN_QUESTIONS.md`.

### 2026-11-20 - Open question Q10 added
- Type: decision
- Author: Roberto Moullec with Claude.
- What: new Q10 (A): which baseline value (ours 98.9 % or the professor's 99.3 %) defines the
  "success rate no more than 1 point below the baseline" limit. Working assumption: the stricter
  limit, success >= 98.3 %.
- Files affected: `OPEN_QUESTIONS.md`.

### 2026-11-20 - Repository files, CLAUDE.md split, verbatim assignment, Q11
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: prepare the GitHub repository (root = `SON_MATLAB/`, for both team works); keep general
  rules in one place for both works; avoid relying on a summary of the assignment (a summary had
  already blurred the "N = 1000 only for claims" rule).
- What:
  - Repository root files: `.gitignore` (Simulink cache and build artefacts, editor backups, OS
    and Office temporary files), `.gitattributes` (`text=auto`; `.slx`, `.mlx`, `.mat`, `.fig`
    and other binaries marked binary), `README.md` (contents, requirements, set-up on a new
    computer, layout, working rules, course-material notice).
  - `CLAUDE.md` split: general rules (working conventions, pair work, repository, tooling) in the
    root `CLAUDE.md`; Team Work 1 specifics stay in `Team Work 1/CLAUDE.md`. Logs stay inside each
    team work. All 62 lines of the old file checked: 48 kept verbatim, 14 intentionally reworded
    or moved; the assignment summary was replaced by `ASSIGNMENT.md`.
  - Rules made precise: `TW1_evaluate.m` itself is never modified, a renamed copy may be used
    for exploration only (never for reported numbers); small N for exploration, N = 1000 for
    anything claimed.
  - `ASSIGNMENT.md`: the assignment PDF copied verbatim (checked word by word: 879/879 words).
  - `OPEN_QUESTIONS.md`: Q11 (B) on whether every reported variant (e.g. the M3 sweep table)
    needs N = 1000.
- Files affected: `.gitignore`, `.gitattributes`, `README.md`, `CLAUDE.md` (root, new),
  `Team Work 1/CLAUDE.md`, `Team Work 1/ASSIGNMENT.md` (new), `Team Work 1/OPEN_QUESTIONS.md`.
- Verification: every written file compared byte by byte on disk.

### 2026-11-20 - Milestones renumbered 0-6; logs organised by stage
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: the assignment page on ATENEA numbers the milestones 0-6 (the PDF numbers them 1-7), and that is the numbering used in class (Victor's "Hito 0" = baseline). Our files used 1-7, plus "M0" for our familiarization stage, so every milestone reference was off by one.
- What:
  - Familiarization stage renamed F; our former M1 ... M7 are now M0 ... M6. Renamed with `git mv`: `M0_familiarization_checks.m` -> `F_familiarization_checks.m`; `results/M0/` -> `results/F/` (files `M0_*` -> `F_*`); `M1_baseline.m` -> `M0_baseline.m`; `results/M1/` -> `results/M0/` (files `M1_*` -> `M0_*`, Victor's two files included).
  - Milestone references updated in both scripts, the comments of `tw1_setup.m` and `tw1_run_logged.m`, `README.md`, both `CLAUDE.md`, `OPEN_QUESTIONS.md`, and in the earlier entries of this log and of `AI_use_log.md` (so file names in old entries match the current files).
  - `ASSIGNMENT.md`: milestone list numbered 0-6, plus a note on the sources (PDF and ATENEA have the same wording, checked word by word; the Terra VDI lab-access block on ATENEA is not copied: lab logistics with shared credentials).
  - `F_familiarization_checks.m` v3: it could not be re-run (it expected the field `results.quick`, present only in the first-session file, so it failed on the file saved by v2; found when re-running it for this change). The loading of the previous results now accepts both formats; nothing else changed.
  - This log and `AI_use_log.md` reorganised by stage (one section per stage); new rules in the header of both. Stage F closed with a summary. One-off exception to "never rewrite history", decided by Roberto.
- Files affected: the renamed files above, `tw1_setup.m`, `tw1_run_logged.m`, `README.md`, `CLAUDE.md` (root and Team Work 1), `ASSIGNMENT.md`, `OPEN_QUESTIONS.md`, `PROJECT_LOG.md`, `AI_use_log.md`.
- Verification: no stale milestone reference left (search over all `.md` and `.m` files); both scripts re-run on Roberto's machine (R2025b) after the change, through `tw1_run_logged`. M0: log identical to the previous one except names, date and wall-clock time (732 s vs 747 s); `M0_baseline_results.mat` identical except `meta.date`; still identical episode by episode to Victor's run. F: the three reproducibility checks identical (trained15 N=20 seed 0 and N=200 seed 1; robotmodel agent N=200 seed 1); the other two `.mat` files and Victor's files unchanged. Observation: in this F run the evaluation speed at N = 200 was about 83 episodes/min, half the 172 measured on 2026-11-19, just after the N = 1000 M0 run in the same MATLAB session; added to Q8 as a second hypothesis.
- Links: OPEN_QUESTIONS (milestone references in Q1, Q2, Q8, Q11; new observation in Q8).

### 2026-11-20 - Answers to the open questions; AI-use log adapted to Annex 2
- Type: decision
- Author: Roberto Moullec with Claude.
- Why: Roberto asked the professor the open questions on 2026-11-20.
- What:
  - Answered by the professor: Q1 (train our agent from scratch and compare it with trained15). Q2: the professor gave no specific rule ("do things that make sense"); it stays open, with the working assumption "train with any reward, evaluate with the original `rewardfun`", to be settled by M2.
  - Team decisions (Roberto): Q5 (the `robotmodel.mat` agent is not used unless asked), Q8 (speed always measured from the same MATLAB session state: a freshly started session), Q9 (no extra figure for now). Q4 resolved: Annex 2 is in the UPC "Marc d'actuació per a la integritat acadèmica en l'avaluació" (2026-07-21), found by Roberto.
  - Still waiting for the professor: Q3, Q10, Q11.
  - `AI_use_log.md` adapted to Annex 2: the "Category" column replaced by "Annex 2 scope" (the form's checkboxes) and the 14 existing rows reclassified; new header section mapping each form field to the log, and a pre-delivery checklist (every row verified; both members able to explain every row, since the professor may call an authorship-verification interview).
  - `OPEN_QUESTIONS.md`: new "Needed by" column (the point in the work where each question must be answered before going on) and a "Next blocking points" list, checked at the start of every milestone.
  - New rules: `Team Work 1/CLAUDE.md` (train from scratch, Q1; working assumption on evaluation with the original reward, Q2; speed measured from a fresh MATLAB session, Q8); root `CLAUDE.md` ("keep it simple"; check blocking questions at the start of every milestone; full git workflow section, team decisions).
- Files affected: `OPEN_QUESTIONS.md`, `AI_use_log.md`, `CLAUDE.md` (root and Team Work 1), `PROJECT_LOG.md`.
- Verification: files read back after writing; no row of `AI_use_log.md` left with an old category.
- Links: OPEN_QUESTIONS Q1-Q11.

### 2026-11-20 - AI-use log kept per milestone
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: Roberto wants the logs updated per milestone, not per session (Claude had applied the earlier rule as "write every session, tidy at the close").
- What: team decision (option B): at the end of every session Claude only appends 2-3 plain draft notes to the current milestone's section of `AI_use_log.md`; at the end of every milestone the notes become the final rows, which are verified and validated in one go, and the stage summary is added. Rules updated in the root `CLAUDE.md` and in the header of `AI_use_log.md`.
- Files affected: `CLAUDE.md`, `AI_use_log.md`, `PROJECT_LOG.md`.

---

## M1 - Make training affordable

**Stage summary (closed 2026-11-26):** training speed measured on Victor's laptop with a new script (`scripts/M1_training_speed.m`: 100 episodes, `rng(0)`, fresh MATLAB session). Course settings: about 28 episodes/min. Optimisations, one at a time: A (robot drawing off, in memory only) x1.6; B (training-progress window off) x1.37; C (accelerator mode) no measurable gain, not kept; D (parallel training) not feasible on the laptop (profile limit of 2 workers, memory full, model must be saved). Final measurement (alternated, 3 pairs): x2.28 (95 % CI x1.5-x3.0); a 15 000-episode training drops from about 8.8 h to about 3.9 h. Lessons: measure before optimising; on this laptop the speed drifts by up to about 15 %, so configurations are compared by alternating them. Decisions: Victor runs M1 and the long trainings; work stays on `main`. Open questions carried over: Q3, Q11, Q12 (M3).

### 2026-11-20 - Milestone scripts moved to scripts/
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: one script per milestone (plus F) would fill the project root; Roberto proposed a scripts folder, like `results/`.
- What: `F_familiarization_checks.m` and `M0_baseline.m` moved to `scripts/` with `git mv` (history follows the files). `tw1_setup.m` adds `scripts/` to the path; `tw1_run_logged.m` adds the project root and `scripts/` before looking for the script (a script run from `scripts/` must still find `tw1_setup`). The helpers and `TW1_evaluate.m` stay in the root. `README.md` and `Team Work 1/CLAUDE.md` updated. The commands to run the scripts do not change.
- Files affected: `scripts/F_familiarization_checks.m`, `scripts/M0_baseline.m` (moved), `tw1_setup.m`, `tw1_run_logged.m`, `README.md`, `CLAUDE.md`, `PROJECT_LOG.md`.
- Verification: in a fresh MATLAB session (no project folder on the path, current folder `Team Work 1/`), a temporary script in `scripts/` run through `tw1_run_logged` found `tw1_setup`, `TW1_evaluate`, `M0_baseline` and `F_familiarization_checks` while MATLAB was inside `scripts/`; temporary script and log deleted afterwards. Code Analyzer: no issues in `tw1_setup.m` and `tw1_run_logged.m`. No milestone script was re-run (their content did not change).

### 2026-11-21 - Victor's setup checked (Q6); his F results kept under his name
- Type: infrastructure
- Author: Victor Gargallo with Claude (desktop app)
- Why: Q6 and Q7 are needed by M1 (who runs the long trainings).
- What: `F_familiarization_checks` run on Victor's machine (R2024b, fresh session). The script
  overwrites `results/F/F_checks_results.mat`; Victor's version was saved as
  `F_checks_results_victor_R2024b.mat` and Roberto's restored with `git restore`. Log written
  to `F_checks_log_victor_R2024b.txt` (Roberto's log untouched).
- Files affected: `results/F/F_checks_log_victor_R2024b.txt` (new),
  `results/F/F_checks_results_victor_R2024b.mat` (new), `OPEN_QUESTIONS.md`.
- Verification: `git status` shows only the two new files; Roberto's `.mat` unchanged.
- Links: OPEN_QUESTIONS Q6, Q7.

### 2026-11-23 - Q2 answered: modified reward used to train and to evaluate
- Type: decision
- Author: Roberto Moullec with Claude.
- Why: the professor answered Q2 by email (reply to the email of 2026-11-20).
- What: an agent trained with a modified `rewardfun` is evaluated with that same `rewardfun`. It is
  our responsibility that the terminal-step reward is positive at the goal and negative at a crash;
  this is checked before the first evaluation of every modified reward (including madeit and
  collided in the same step). The earlier working assumption (evaluate with the original
  `rewardfun`) is dropped; the baseline keeps its M0 numbers. Q2 no longer blocks M2.
  Still to decide in M2: how the modified `rewardfun` is loaded (`whrobot.slx` calls `rewardfun`
  by name, so a renamed copy is not used unless the model or the path is changed).
- Files affected: `OPEN_QUESTIONS.md` (Q2 resolved, next blocking points), `CLAUDE.md` (rule on
  the modified reward), `PROJECT_LOG.md`.
- Verification: `git diff` of the three files read back.
- Links: OPEN_QUESTIONS Q2.

### 2026-11-25 - M1 and the long trainings on Victor's machine; work stays on main
- Type: decision
- Author: Victor Gargallo with Claude (decided with Roberto Moullec)
- Why: Q7 was needed by M1; M1 had not been started by either member.
- What:
  - M1 is done by Victor; its speed is measured on his machine both before and after
    optimising (fresh MATLAB session, Q8), so the reported factor does not mix in the
    difference between the two machines.
  - Victor runs the long trainings (Q7 decided).
  - Both members keep working on `main` (no per-member branches): conflicts are avoided
    with the pull/commit routine and the binary-file rule; per-member results use
    per-member file names.
- Files affected: `OPEN_QUESTIONS.md` (Q7, next blocking points), `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q7, Q8.

### 2026-11-25 - M1 speed measurement: new script and protocol
- Type: decision
- Author: Victor Gargallo with Claude (script written by Victor, guided by Claude)
- Why: M1 asks for the episodes/min before and after optimising; the course training
  (`trainDDPGrobot.mlx`) cannot be timed as it is (15 000 episodes, no timer).
- Options considered:
  - Edit `trainDDPGrobot.mlx` (tick `dotraining`, MaxEpisodes = 100): no new file; but it is
    a course file, it is binary (git cannot show or merge the changes), and running it also
    runs its evaluation section (known indexing bug).
  - New `scripts/M1_training_speed.m` (chosen): course files untouched; plain text, so every
    change is visible in git; run through `tw1_run_logged` (log and results in
    `results/M1/`); one more file to maintain.
- What (measurement protocol):
  - Same environment, agent and training options as `trainDDPGrobot.mlx`; only change:
    MaxEpisodes = 100 (speed only; the trained agent is discarded).
  - "Before" = course settings: normal simulation mode, robot visualization on,
    training-progress window on, no parallel training.
  - `rng(0)` before creating the agent: same initial weights, start positions and
    exploration noise in every measured configuration.
  - Fresh MATLAB session (Q8), on Victor's laptop.
  - Measured: episodes/min (asked by the assignment) and agent steps/s (does not depend on
    the episode length, which changes as the agent learns). The wall-clock time includes
    the initial model compilation.
  - Each optimisation is measured separately, one change at a time; results saved as
    `results/M1/M1_training_speed_<config>.mat`.
  - Prediction written in the script header before the first run (Claude: 10-30,
    Victor: 15-30 episodes/min).
- Files affected: `scripts/M1_training_speed.m` (new), `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q7, Q8.

### 2026-11-25 - M1 optimisation A: robot visualization off (in memory only)
- Type: decision
- Author: Victor Gargallo with Claude (code written by Victor, guided by Claude)
- Why: the per-step cost shared by training and evaluation, the robot drawing (`plotRobot`
  with `drawnow` at every step), was the most likely bottleneck after the "before" runs.
- Options considered (how to switch the drawing off):
  - Edit and save `whrobot.slx`: simplest; but it changes a course file, and the headline
    evaluation must use the unmodified model.
  - Renamed copy of the model without the block: course file untouched; but a second binary
    model to keep in sync, and `TW1_evaluate` always uses the name `whrobot`.
  - Shadow `plotRobot` with an empty function on the path: no model change; but if left on
    the path it also silences other scripts, and it hides what was changed.
  - Comment the block in memory only (chosen): `whrobot.slx` is never saved, the change is
    visible in the script and switchable with `showRobot`.
- What: switch `showRobot` in `scripts/M1_training_speed.m`. Model change, in memory only:
  file `whrobot.slx`, block `whrobot/visualization` (MATLAB Function that calls `plotRobot`;
  two inputs, no outputs), parameter `Commented`, old value `off`, new value `on`; the model
  is closed with `close_system("whrobot", 0)` (not saved).
  Protocol addition: the "before" configuration was run twice (identical episodes; 28.1 and
  30.1 episodes/min, about 7 % run-to-run noise), so a single-run difference below about
  10 % is not taken as real.
- Verification: `git status` shows `whrobot.slx` unchanged; the same 8647 agent steps as in
  both "before" runs, so the training itself is unchanged, only faster.
- Files affected: `scripts/M1_training_speed.m`, `PROJECT_LOG.md`.
- Links: `results/M1/M1_training_speed_after_A_novis_log.txt`; OPEN_QUESTIONS Q8.

### 2026-11-25 - M1 optimisation B: training-progress window off
- Type: decision
- Author: Victor Gargallo with Claude (code written by Victor, guided by Claude)
- Why: after A, the training-progress window (Reinforcement Learning Training Monitor,
  open by default) was the only graphics left during training.
- Options considered: keep the window (lets us watch the training live, e.g. spot a
  training that is not learning) or switch it off with "Plots","none" (chosen for speed
  runs; the training result `info` still records every episode, so nothing is lost).
- What: switch `showProgress` in `scripts/M1_training_speed.m`; false sets "Plots","none"
  in `rlTrainingOptions` (course default: "training-progress"). No course file changed.
  A stays on (each optimisation is measured on top of the previous one).
- Verification: the same 8647 agent steps as in the "before" and A runs, so the training
  itself is unchanged, only faster.
- Files affected: `scripts/M1_training_speed.m`, `PROJECT_LOG.md`.
- Links: `results/M1/M1_training_speed_after_B_noplot_log.txt`.

### 2026-11-25 - M1 optimisation C (accelerator mode): tested, no gain, not kept
- Type: decision
- Author: Victor Gargallo with Claude (code written by Victor, guided by Claude)
- Why: accelerator mode is the usual Simulink speed-up (also used by `TW1_evaluate`);
  the professor reports only x1.3 for accelerator plus fast restart on his machine.
- What: switch `accelMode` in `scripts/M1_training_speed.m`; true sets the model's
  `SimulationMode` to `accelerator` in memory only (closed without saving). Fast restart
  is already on by default in `rlSimulinkEnv` (now printed in every log).
  First two runs, back to back after B: 72.1 and 57.3 episodes/min (B: 64.2), too noisy to
  decide. Victor proposed repeating with the laptop cooled down: B and C alternated, about
  5 min idle before each run: B 74.3, C 74.1, B 64.8, C 65.2. Within each pair the difference
  is below 1 %; between pairs the speed drifts by about 13 %.
- Decision: C is not kept (no measurable gain; the assignment counts only measured
  optimisations). Final M1 configuration for now: A + B, normal mode.
- Protocol (learned here): the run-to-run noise on this laptop is a slow drift of the
  machine state (memory at about 88 % with other programs open; possibly heat), up to
  about 15 %, not a per-run random error. Configurations are therefore compared by
  alternating them, with a pause before each run and the same programs open; the final
  M1 measurement will alternate "before" and the final configuration, 3 runs each, with
  the other programs closed.
- Verification: the same 8647 agent steps in all six C/B runs; `whrobot.slx` unchanged.
- Files affected: `scripts/M1_training_speed.m`, `PROJECT_LOG.md`.
- Links: `results/M1/` (`*after_C_accel_run*`, `*B_cool_run*`, `*C_cool_run*`).

### 2026-11-26 - M1 optimisation D (parallel training): not feasible on Victor's laptop
- Type: decision
- Author: Victor Gargallo with Claude (code written by Victor, guided by Claude)
- Why: the training used about one of the laptop's 10 cores; parallel training
  (`UseParallel`) simulates episodes on several workers while the main MATLAB learns. It is
  the only candidate that adds resources instead of removing work.
- Options considered: number of workers (10: no memory; 4: chosen, estimated to fit; 2: safe
  but smaller gain); pool start-up inside or outside the timer (outside, printed separately).
  Known drawback: D changes how the agent learns (workers act with a slightly older actor;
  experience order changes), so the 8647-step check no longer applies.
- What happened:
  - Other programs closed (memory: about 55 % without MATLAB, about 85 % with MATLAB
    training). B measured again in these conditions: 70.0 episodes/min (8647 steps).
  - 4 workers: `parpool` error. The "Processes" cluster profile of this MATLAB allows at most
    2 workers (`parcluster("Processes").NumWorkers` = 2), although MATLAB detects 10 physical
    cores. Not changed (persistent MATLAB setting; 4 would not fit in memory anyway).
  - 2 workers: the pool started (memory up to 98 %, CPU about 10 %), but `train` refused:
    "The model 'whrobot' has unsaved changes. The model must be saved before running parallel
    simulations." Parallel training is incompatible with applying A in memory only.
- Decision: D stopped (time limit of 30-45 min agreed beforehand). Not feasible on this
  laptop: profile limit of 2 workers, memory full with 2 workers, and A would need another
  implementation (e.g. an empty `plotRobot` only on the workers' path). Parallel training
  moved to Q12 (lab virtual desktop). Switch `useParallel` kept in the script, set to false.
- Rule (incident): when a run fails after A was applied, `whrobot` stays open with unsaved
  changes; if MATLAB asks "Save whrobot before closing?", always answer No (saving would
  modify the course model). Checked with git after both failures: `whrobot.slx` unchanged.
- Files affected: `scripts/M1_training_speed.m`, `OPEN_QUESTIONS.md` (Q12), `PROJECT_LOG.md`.
- Links: `results/M1/` (`*after_D_par4_log.txt`, `*after_D_par2_log.txt`,
  `*B_closed_run1*`); OPEN_QUESTIONS Q12.

### 2026-11-26 - M1 final measurement: before vs A + B
- Type: decision
- Author: Victor Gargallo with Claude
- Why: report the M1 speed-up factor with its uncertainty, using the protocol learned in C
  (alternated runs).
- What: `scripts/M1_training_speed.m` (100 episodes, `rng(0)`, fresh MATLAB session for every
  run, other programs closed). "Before" (course settings: `showRobot` and `showProgress` true)
  and A + B (both false) alternated, 3 runs each. Pause before each run: about 5 min for runs
  1-2; for runs 3-6, until memory was back to about 55 % plus 1 min (decided during the
  series; alternating keeps the comparison balanced).
- Result: before 27.7, 30.1, 27.5 episodes/min (mean 28.4, sd 1.4); A + B 71.0, 58.9, 63.5
  (mean 64.5, sd 6.1). Factor per pair x2.56, x1.96, x2.31: mean x2.28, 95 % CI x1.5-x3.0
  (t with 2 degrees of freedom; wide because there are only 3 pairs, but every pair is above
  x1.9). Predicted before running: Claude x2.2-x2.6, Victor x2.4.
- Meaning: a 15 000-episode training (as for trained15) takes about 8.8 h with the course
  settings and about 3.9 h with A + B on Victor's laptop.
- Observations: CPU about 10 % (one of 12 logical cores) in both configurations; memory peak
  about 88 % (before) and 82 % (A + B) with one MATLAB open.
- Verification: the same 8647 agent steps in all six runs; `whrobot.slx` unchanged.
- Final M1 configuration: A + B (`showRobot` = false, `showProgress` = false, `accelMode` =
  false, `useParallel` = false).
- Files affected: `scripts/M1_training_speed.m`, `PROJECT_LOG.md`.
- Links: `results/M1/` (`*final_before_run*`, `*final_AB_run*`).

---

## M2 - Understand the reward function

**Stage summary (closed 2026-11-30):** `rewardfun` explained term by term and measured in real episodes (`M2_reward_analysis.md`). Change tested: fix the sign of the effort term, loaded as a copy placed first on the path (`rewards/sign_fixed/`; course file unchanged); Q2 check passed. Two agents trained from scratch, 5000 episodes each (`scripts/M2_train.m`), evaluated with `TW1_evaluate` (N = 1000) and their action effort measured: the prediction held (effort -26 %, mean time +0.34 s, success unchanged). Incidents: trainings much slower than M1 predicted (end-of-episode learning, Q13); `scripts/M2_reward_terms.m` failed on 1-step episodes (fixed). Open questions carried over to M3: Q3, Q11, Q12, Q13, Q14 (which reward from M3).

### 2026-11-26 - M2: change chosen (effort-term sign fixed) and training budget
- Type: decision
- Author: Victor Gargallo with Claude
- Why: M2 asks for one change to `rewardfun`, with a prediction written before training.
- Options considered (details and prediction in `M2_reward_analysis.md`): fix the sign of
  the action term (chosen: corrects the bug found; effect not obvious); larger time penalty
  (aims at speed but may increase crashes; kept for M4); remove the action term (smallest
  effect).
- Budget options: 2000 episodes per training (course agent trained02: 0 % success, nothing
  to compare); 5000 (chosen: trained05 42 % success; about 1.3 h per training with A + B,
  2.6 h for both); 15 000 (about 3.9 h each; left for M5).
- What: two trainings from scratch, identical except the reward (original vs sign fixed),
  5000 episodes each, `rng(0)`, A + B; evaluation with `TW1_evaluate` (N = 1000) and action
  effort with `scripts/M2_reward_terms.m`. Limitation: one training per reward.
- Still to decide: how the modified `rewardfun` is loaded (proposal: a copy in
  `rewards/sign_fixed/` placed first on the path while it is used; check that the model
  really uses it).
- Files affected: `M2_reward_analysis.md`, `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q2, Q11.

### 2026-11-26 - M2: how the modified rewardfun is loaded, and check
- Type: infrastructure
- Author: Victor Gargallo with Claude (code written by Victor, guided by Claude)
- Why: `whrobot.slx` calls `rewardfun` by name, so a renamed copy cannot be used without
  changing the model; the course `rewardfun.mlx` must stay unchanged.
- What: `rewards/sign_fixed/rewardfun.m`: a copy of the course function with one change
  (effort term -0.01*sum(action.^2)). It is used only when its folder is added first on the
  path (`addpath`) and removed afterwards (`rmpath`); `which("rewardfun")` is printed.
  `scripts/M2_reward_terms.m` gained the switch `rewardVariant` ("original" / "sign_fixed").
- Verification (trained15, 100 episodes, `rng(0)`): `which` points to the copy; the reward
  recomputed with the fixed sign equals the reward logged by Simulink (max difference
  2.8e-17), so the model really uses the copy (no stale compiled version); Q2 check: last-step
  reward at least +4.994 at the goal and at most -2.098 at a crash. Course files unchanged.
- Files affected: `rewards/sign_fixed/rewardfun.m` (new), `scripts/M2_reward_terms.m`,
  `PROJECT_LOG.md`.
- Links: `results/M2/M2_reward_terms_sign_fixed_log.txt`; OPEN_QUESTIONS Q2.

### 2026-11-30 - M2: both trainings done
- Type: result
- Author: Victor Gargallo with Claude
- What: `scripts/M2_train.m`, 5000 episodes each, `rng(0)`, A + B, course agent and options.

  | | Original reward | Sign fixed |
  |---|---|---|
  | `rewardfun` used (printed by `which`) | course `rewardfun.mlx` | `rewards/sign_fixed/rewardfun.m` |
  | Agent steps (per episode) | 229 318 (45.9) | 190 786 (38.2) |
  | Wall-clock time | 1036.9 min (17.3 h) | 420.7 min (7.0 h) |
  | Mean reward, last 100 episodes | +1.23 | -0.14 |
  | Status | OK | OK |

- The mean training reward is not comparable between the two agents: each is measured with its
  own reward (the fixed one subtracts the effort term instead of adding it). The comparison is
  made with `TW1_evaluate`, N = 1000 (next step).
- `M2_train.m` stays committed with `rewardVariant = "original"`; training 2 was run with
  "sign_fixed" (each log records the variant and the `rewardfun` file used).
- Training 1 ended at 04:49 on 2026-11-27; a Ctrl+C pressed later that morning had no effect.
- Files affected: `results/M2/M2_agent_original.mat`, `results/M2/M2_agent_sign_fixed.mat`,
  `results/M2/M2_train_original_log.txt`, `results/M2/M2_train_sign_fixed_log.txt`.
- Links: `M2_reward_analysis.md` (prediction).

### 2026-11-30 - Long trainings much slower than M1 predicted (diagnosed in part)
- Type: incident
- Author: Victor Gargallo with Claude (diagnostic script written by Victor, guided by Claude)
- What happened: the M2 budget assumed about 1.3 h per 5000-episode training (M1). Training 1
  took 17.3 h and training 2 took 7.0 h, with identical options.
- Diagnostic (`scripts/M2_train_speed_check.m`, fresh MATLAB session, original reward, same
  settings, 500 episodes in 5 chunks of 100 with the same agent; prediction written before
  running: steps per second fall chunk by chunk as the experience buffer grows):

  | Episodes | Steps per episode | Steps/s | Buffer | Seconds per episode |
  |---|---|---|---|---|
  | 1-100 | 86.5 | 83.3 | 8647 | 1.0 |
  | 101-200 | 68.4 | 11.3 | 15 491 | 6.0 |
  | 201-300 | 41.8 | 5.3 | 19 667 | 7.9 |
  | 301-400 | 22.2 | 1.9 | 21 888 | 11.7 |
  | 401-500 | 17.9 | 1.3 | 23 677 | 13.9 |

  The first chunk gave 8647 steps (same as M1): identical setup. The prediction holds (steps/s
  fall), but the cost is per episode, not per step: episodes get shorter and each one takes longer.
- Cause, explained in part: with the default agent options (`LearningFrequency` = -1,
  `MaxMiniBatchPerEpoch` = 100, `NumEpoch` = 1, printed from the agent), DDPG learns at the end
  of each episode with a number of mini-batches that depends on the buffer length, up to 100
  (MathWorks documentation, `rlDDPGAgentOptions`). This explains a per-episode cost and the jump
  after the first 100 episodes. Not explained (open, Q13): the cost keeps growing after the
  buffer passes 12 800 samples (100 x 128), where it should be constant; and the same options
  gave 12.4 s per episode on average in training 1 and 5.1 s in training 2. Differences between
  the two runs: training 1 ran during the day, in a MATLAB session opened earlier and used for
  other scripts; training 2 ran at night, in a fresh session, with the laptop idle (hypothesis:
  session state and laptop use explain part of it; not tested).
- Consequences: (1) M1 measured only the first 100 episodes, where this cost is still small: the
  x2.28 gain and the "15 000 episodes in about 3.9 h" estimate do not hold for long trainings;
  15 000 episodes would take about 20-50 h on Victor's laptop (5.1-12.4 s per episode; not
  measured beyond 5000 episodes). (2) Long trainings are run in a fresh MATLAB session with the
  laptop idle. (3) Reducing the learning cost changes how the agent learns: a training decision
  for M3 (Q13).
- Files affected: `scripts/M2_train_speed_check.m` (new), `results/M2/M2_train_speed_check_log.txt`,
  `results/M2/M2_train_speed_check_progress.txt`, `results/M2/M2_train_speed_check.mat`,
  `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q12, Q13.

### 2026-11-30 - M2: both agents evaluated, effort measured; result written
- Type: result
- Author: Victor Gargallo with Claude (scripts written by Victor, guided by Claude)
- What: `scripts/M2_evaluate.m` (`TW1_evaluate` unmodified, N = 1000, seed 0, each agent with
  the reward it was trained with, Q2) and `scripts/M2_reward_terms.m` adapted to any agent
  (action effort, N = 1000, `rng(0)`). Original reward: 98.8 %, 7.304 +/- 0.061 s; sign fixed:
  98.6 %, 7.646 +/- 0.068 s; action effort 0.854 and 0.629 per step. All three predictions met;
  full table, interpretation and limitations in `M2_reward_analysis.md`, "Result".
- Incident: the first N = 1000 run of `M2_reward_terms.m` failed: a 1-step episode (4 of 1000)
  left the alignment check with an empty vector. Fixed by skipping the check when the episode has
  one step (commit 6cbc48a); the script now prints how many such episodes there are. The failed
  run left `whrobot` open with the visualization commented out; MATLAB asked to save it on exit
  and the answer was No (`whrobot.slx` unchanged, checked with `git status`).
- Open: which reward later milestones use (the sign bug gives the faster agent); team decision,
  see OPEN_QUESTIONS Q14.
- Files affected: `scripts/M2_evaluate.m`, `scripts/M2_reward_terms.m`, `M2_reward_analysis.md`,
  `results/M2/M2_evaluate_*`, `results/M2/M2_reward_terms_M2_agent_*`.
- Verification: both logs end with status OK; each agent's `rewardfun` path printed in the logs;
  alignment 2.8e-17 and Q2 check passed in both effort runs.
- Links: `M2_reward_analysis.md`; OPEN_QUESTIONS Q2, Q13, Q14.

## M3 - Hyperparameter sweep

### 2026-12-01 - M3: plan under the 11 December deadline
- Type: decision
- Author: Victor Gargallo with Claude
- Why: the work is due on 2026-12-11 (10 days for M3-M6). With the course learning options a
  5000-episode training takes about 7 h (fresh MATLAB session, laptop idle; 17.3 h otherwise),
  too slow for M3, M4 and M5.
- Learning curve of `M2_agent_original` (moving mean over 100 episodes): episodes 500-1500,
  reward -3.7 to -2.6 and about 17 steps (early crashes); 2000-2500, -0.8 to +0.4 (starts
  reaching the goal); 3000-3500, -5.5 and about 88 steps (collapse: wandering until timeout);
  4000-5000, -0.2 to +1.95 (recovered, still improving). Consequences: the budget cannot be cut
  below 5000 episodes safely; training is unstable, so with one training per variant part of any
  difference in the M3 table may be training noise (limitation to state in the report).
- What: decisions on the M3 blocking questions (OPEN_QUESTIONS Q3, Q11, Q13, Q14): first M3
  variant `MaxMiniBatchPerEpoch` = 30, trained tonight; adopted for the rest of the work if not
  significantly worse than the M2 original-reward agent; plan B otherwise. Q12: Victor checks the
  lab virtual desktop today. Roberto checks today that his laptop trains identically (8647 steps).
- Files affected: `OPEN_QUESTIONS.md`, `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q3, Q11, Q12, Q13, Q14; `results/M2/M2_agent_original.mat` (curve).

### 2026-12-01 - Roberto's laptop: training reproducibility check (Q13)
- Type: infrastructure
- Author: Roberto Moullec with Claude.
- Why: Q13 splits the M3 trainings between both laptops once Roberto's laptop gives 8647 agent
  steps in 100 episodes with `rng(0)` (A + B), as Victor's does.
- What: `scripts/M1_training_speed.m` run unchanged, twice, through `tw1_run_logged` on Roberto's
  laptop (Windows 11, MATLAB R2025b, RL Toolbox 25.2); run 1 in a fresh MATLAB session.
  - Result: 8853 agent steps (not 8647) in both runs, identical episode by episode, so Roberto's
    laptop is reproducible with itself.
  - Against Victor's `final_AB_run1` (R2024b): episodes 1-30 identical, first difference at
    episode 31 (Victor 120 steps, Roberto 61). Same seed, start positions, exploration noise and
    initial networks; the trainings diverge once learning accumulates. Hypothesis (not verified):
    floating-point differences between machines or MATLAB versions in the network updates.
  - Agent options checked in R2025b, same as printed by Victor in R2024b (PROJECT_LOG M2):
    `LearningFrequency` = -1, `MaxMiniBatchPerEpoch` = 100, `NumEpoch` = 1; OU noise std 0.3,
    no decay; actor 68 098 and critic 134 145 parameters (same sizes as trained15).
  - Consequence: the 8647-step check only holds within one machine. Trainings on the two laptops
    use the same configuration but are not identical copies; a variant trained on one laptop and
    another on the other laptop also differ by training noise (already a stated limitation: one
    training per variant).
  - Speed, not explained: 26.3 episodes/min (run 1, fresh session) and 27.9 (run 2, not fresh,
    not comparable, Q8), against 64-71 on Victor's laptop with A + B. Roberto's laptop evaluated
    about 1.5 times faster than Victor's (Q7), so the gap is unexpected; to be checked before
    long trainings are planned on it.
- Files affected: `results/M1/M1_training_speed_final_AB_roberto_R2025b_log.txt` and `.mat`,
  `results/M1/M1_training_speed_final_AB_roberto_R2025b_run2_log.txt` and `.mat` (new);
  `OPEN_QUESTIONS.md` (Q13 update), `PROJECT_LOG.md`.
- Verification: both logs end with status OK; episode-by-episode comparison of the saved
  `episodeSteps` (run 1 vs run 2: identical; Roberto vs Victor: identical up to episode 30);
  `git status` shows only the four new files, `whrobot.slx` unchanged.
- Links: OPEN_QUESTIONS Q7, Q8, Q13.

### 2026-12-01 - Claude can pull and push (Roberto's setup)
- Type: convention
- Author: Roberto Moullec with Claude.
- Why: on 2026-12-01 `git pull` and `git push` worked from Claude in the desktop app, which the
  root `CLAUDE.md` said was not possible (no GitHub credentials, checked 2026-11-20).
- What: section "Who does what" of the root `CLAUDE.md` updated: Claude may pull and push, push
  only with the team member's approval; if it fails, the member runs it in their own terminal.
  Each member checks this on their own machine. Commit identity rule unchanged.
- Files affected: `CLAUDE.md` (root), `PROJECT_LOG.md`.
- Verification: push `d4abeb0..64ad58e main -> main` succeeded; no other `.md` file still says
  Claude cannot pull or push.

### 2026-12-01 - M3: mb30 trained and evaluated (not adopted)
- Type: result
- Author: Victor Gargallo with Claude (scripts written by Claude, pasted and run by Victor)
- What: `scripts/M3_train.m`, variant "mb30": `MaxMiniBatchPerEpoch` = 30 (course: 100),
  everything else as the M2 original-reward agent (5000 episodes, `rng(0)`, A + B, course
  `rewardfun`); fresh MATLAB session, laptop not used. Evaluated with `scripts/M3_evaluate.m`
  (new; `TW1_evaluate` unmodified, N = 1000, seed 0) against `M2_agent_original`, with the 95 %
  CI of the difference (Q3).
  - Training: 140.1 min (2.3 h), 131 764 agent steps (26.4 per episode), mean reward over the
    last 100 episodes -2.67.
  - Evaluation: success 19.6 % (80.4 % crashes), mean time to goal 8.638 +/- 0.318 s.
    Difference: success -79.2 +/- 2.6 points, mean time +1.33 +/- 0.32 s: significantly worse
    in both.
  - Prediction (header of `M3_train.m`): wall-clock 1.5-3 h met; "not significantly worse" not met.
  - Learning curve (moving mean over 100 episodes): -4.4 at episode 1000, -3.4 to -3.3 from
    2000 to 3500, -2.2 at 5000 (17-21 steps per episode). At episode 5000 it is where the
    reference was at about episode 1500: with 30 % of the gradient steps it made about 30 % of
    the progress. Progress follows gradient steps, not episodes, so fewer mini-batches do not
    give the same agent in less time.
- Decision (rule of 2026-12-01, OPEN_QUESTIONS Q13): not adopted; plan B, the other M3
  variants keep the course setting (100).
- Files affected: `scripts/M3_evaluate.m` (new), `results/M3/M3_agent_mb30.mat`,
  `results/M3/M3_train_mb30_log.txt`, `results/M3/M3_evaluate_mb30.{fig,png,mat}`,
  `results/M3/M3_evaluate_mb30_log.txt`.
- Verification: both logs end with status OK and print the options applied
  (MaxMiniBatchPerEpoch 30, LearnRate 5e-5, OU noise std 0.3) and the course `rewardfun` path.
- Links: OPEN_QUESTIONS Q3, Q13; commit 5e1c4df.

### 2026-12-01 - M3: plan B, both variants trained on Victor's laptop
- Type: decision
- Author: Victor Gargallo with Claude
- Why: plan B needs two 5000-episode trainings with the course settings. Roberto's laptop gives
  8853 steps instead of 8647 (same configuration; the trainings diverge after episode 30) and
  trains about 2.5 times slower (26-28 vs 64-71 episodes/min, not explained), so a training of
  about 7 h on Victor's laptop would take about 17 h on Roberto's.
- What: both variants on Victor's laptop, one after the other. Pros: same machine and MATLAB
  version as the reference, so the comparison does not mix machines. Cons: about 14 h in
  sequence. Rejected: one variant on each laptop (Roberto's would end around midday and its
  speed is not understood). `scripts/M3_train.m` now chooses the variant with `m3Variant`
  (mb30, lr1e4, noise01; one factor each, written in a `switch`), so both run from one command
  line; the predictions for lr1e4 and noise01 were written in its header before training.
- Files affected: `scripts/M3_train.m`.
- Links: PROJECT_LOG 2026-12-01 (Roberto's laptop check); OPEN_QUESTIONS Q13; commit 218127a.

### 2026-12-03 - M3: lr1e4 and noise01 trained and evaluated; sweep result
- Type: result
- Author: Victor Gargallo with Claude
- What: `scripts/M3_train.m` (5000 episodes, `rng(0)`, A + B, course `rewardfun`, 100
  mini-batches) and `scripts/M3_evaluate.m` (N = 1000, seed 0, against `M2_agent_original`,
  95 % CI of the difference).

  | Variant (one factor changed) | Training | Steps/episode | Success | Mean time to goal | Difference vs reference |
  |---|---|---|---|---|---|
  | Reference `M2_agent_original` (course settings) | 17.3 h (7.0 h*) | 45.9 | 98.8 % | 7.304 +/- 0.061 s | - |
  | mb30: `MaxMiniBatchPerEpoch` 30 | 2.3 h | 26.4 | 19.6 % | 8.638 +/- 0.318 s | -79.2 +/- 2.6 points; +1.33 +/- 0.32 s |
  | lr1e4: learning rate 1e-4 | 11.3 h | 53.2 | 0.0 % (98.8 % timeouts) | - | -98.8 +/- 0.7 points |
  | noise01: noise std 0.1 | 7.7 h | 30.7 | 98.3 % | 9.458 +/- 0.115 s | -0.5 +/- 1.0 points (not significant); +2.15 +/- 0.13 s |

  *Same options in a fresh session with the laptop idle (`M2_agent_sign_fixed`); the reference
  itself was trained in a session used for other work.

- Predictions (header of `M3_train.m`): lr1e4, 0.1-0.4 s faster with success >= 97 %: not met
  (the stated risk, unstable training, happened). noise01, no significant change: success met,
  mean time not met (+2.15 s). Wall-clock "about 7 h": noise01 7.7 h; lr1e4 11.3 h because its
  episodes were long (the cost depends on the agent's behaviour, not only on the settings).
- Learning curves (moving mean over 100 episodes), against the reference:
  - lr1e4: like the reference or slightly ahead up to episode 2500 (-0.22); collapses at
    3000-3500 (-10.0, 90 steps), the same episodes where the reference collapsed (-5.5), but
    deeper and without recovery (-8.6 and 110 steps at 5000: it wanders until the timeout).
  - noise01: slower start (-2.4 at episode 2500), then rises (+1.0 at 3000) and stays between
    +1.3 and +2.4 with no collapse (training reward not comparable with the reference: less
    noise). It learned a safe but slow behaviour (about 37 steps, 9.3 s, per training episode).
- Conclusion: none of the three variants improves on the course configuration: all three are
  significantly worse in mean time or success, each for a different reason. M4 and M5 keep the
  course settings; the best agent is still `M2_agent_original`. Limitation: one training per
  variant (the curves show how unstable training is).
- Note: with 0 successes `M3_evaluate.m` prints "significantly worse in mean time: 0" because
  the mean time is NaN; it means "not defined", not "not worse".
- Laptop during the trainings: not used (laptop idle).
- Files affected: `results/M3/M3_agent_{lr1e4,noise01}.mat`,
  `results/M3/M3_train_{lr1e4,noise01}_log.txt`, `results/M3/M3_evaluate_{lr1e4,noise01}.{fig,png,mat}`,
  `results/M3/M3_evaluate_{lr1e4,noise01}_log.txt`.
- Verification: all logs end with status OK and print the variant, the options applied and the
  `rewardfun` path; the noise01 evaluation log shows `Variant: noise01`, noise std 0.1.
- Links: OPEN_QUESTIONS Q3, Q13.

### 2026-12-03 - M3: noise01 stopped once; wrong variant evaluated once
- Type: incident
- Author: Victor Gargallo with Claude
- noise01, first attempt: started 2026-12-02 04:52 right after lr1e4 (same command line, not a
  fresh session); stopped by hand (Ctrl+C) at about 10:04, after about 5 h, because the laptop
  was needed. It left no file (agent and log are written only at the end). Rerun alone from a
  fresh session on 2026-12-03 at 00:08: that is the reported result.
- Wrong variant evaluated: on 2026-12-03 `M3_evaluate.m` was run with `variant` still "lr1e4",
  so it evaluated lr1e4 again and saved that log as `M3_evaluate_noise01_log.txt` (its header
  showed `Variant: lr1e4`). The numbers were identical to the first lr1e4 evaluation (0 %,
  12 crashes: the evaluation is reproducible); `M3_evaluate_lr1e4.{fig,png,mat}` were rewritten.
  The wrong log was overwritten by the correct noise01 run. Prevention: check the variant line
  on disk before each run, and the `Variant:` line printed at the start.
- Files affected: none lost.

## M4 - Redesign the reward function

### 2026-12-03 - M4: first two reward variants; task for Roberto
- Type: decision
- Author: Victor Gargallo with Claude
- Why: M3 kept the course learning settings; M4 changes the reward ("this is where the real
  improvement comes from", assignment). Under the 11 December deadline there is room for 2-3
  M4 trainings before M5; two variants in parallel, one per laptop, give two results sooner.
- What: reference `M2_agent_original` (course reward and settings; 98.8 %, 7.304 +/- 0.061 s).
  One change per variant; 5000 episodes, `rng(0)`, course agent and options
  (`scripts/M4_train.m`); evaluated with the variant's own reward (Q2; terminal-step signs
  bounded in each `rewardfun.m` header) and compared with `M2_agent_original` and trained15
  (`scripts/M4_evaluate.m`). Predictions in the header of `scripts/M4_train.m`, written
  before training.
  - "time028" (Victor's laptop): time term -0.14 -> -0.28 per step; speed rewarded twice as
    much (`M2_reward_analysis.md`, conclusion 3).
  - "crash10" (Roberto's laptop): crash term -2 -> -10; a crash costs about as much as a
    timeout, so crashing no longer pays (conclusion 4); the safety lever to combine with
    time028 if it crashes more. Goal and crash in the same step now counts as a crash.
  - Machines: Roberto's laptop (R2025b) does not reproduce Victor's trainings exactly (8853
    vs 8647 steps, PROJECT_LOG M3) and is about 2.5 times slower, so crash10's result mixes
    the reward change with a machine difference: a limitation stated in the report, like
    one training per variant.
- **Task for Roberto (Claude: start here after `git pull`):**
  1. Fresh MATLAB session, laptop idle and plugged in, in `Team Work 1/`:
     `m4Variant = "crash10"; tw1_run_logged("M4_train", "results/M4/M4_train_crash10_log.txt")`
     (about 17-28 h). The log must show `Variant: crash10`, the path
     `rewards/crash10/rewardfun.m` and the options 100, 5e-05, 0.3.
  2. When it finishes, fresh session:
     `m4Variant = "crash10"; tw1_run_logged("M4_evaluate", "results/M4/M4_evaluate_crash10_log.txt")`.
  3. Machine check of the evaluation (about 15-25 min): evaluate `M2_agent_original` on
     Roberto's laptop, `S = load("results/M2/M2_agent_original.mat"); R = TW1_evaluate(S.agent, 1000, "Seed", 0)`,
     and log the numbers here. Victor's laptop gave 98.8 %, 7.304 +/- 0.061 s: if they are
     identical, the evaluation does not depend on the machine.
  4. Commit and push `results/M4/` (agent, logs, figures) and this log entry's update.
- Files affected: `rewards/crash10/rewardfun.m` (new), `scripts/M4_train.m` (header),
  `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q2, Q3, Q14; `M2_reward_analysis.md`; commit 2d5dca1 (time028).

### 2026-12-04 - M4: time028 trained and evaluated (not adopted); next variant time028crash10
- Type: result
- Author: Victor Gargallo with Claude
- What: `scripts/M4_train.m`, variant "time028" (time term -0.14 -> -0.28), fresh MATLAB
  session, laptop not used; evaluated with `scripts/M4_evaluate.m` (its own reward, N = 1000,
  seed 0).
  - Training: 283.2 min (4.7 h), 101 726 agent steps (20.3 per episode), mean reward over the
    last 100 episodes -4.19 (not comparable with the reference: different time term).
  - Evaluation: success 80.0 % (20.0 % crashes, 0 timeouts), mean time to goal
    6.199 +/- 0.059 s. Vs `M2_agent_original`: -1.106 +/- 0.085 s, success -18.8 +/- 2.6
    points. Vs trained15: -1.036 +/- 0.086 s, success -18.9 +/- 2.6 points. Objective: not met.
  - Prediction: mean time 6.5-7.0 s exceeded (6.2 s); success >= 97 % not met (the stated
    risk happened); wall-clock 5-11 h, slightly shorter (4.7 h, short episodes).
  - Learning curve (moving mean over 100 episodes, episodes 500 ... 5000): reward -6.1, -5.1,
    -5.0, -5.2, -4.7, -4.9, -4.0, -4.1, -4.7, -4.2; steps 18.5, 13.8, 13.7, 14.8, 13.5, 15.7,
    19.8, 25.1, 26.5, 25.8. From episode 1000 to 3000 the episodes last about 14 steps
    (3.5 s, shorter than the fastest evaluated success, 4.0 s): the agent crashes early. From
    3500 it reaches about 26 steps, the length of a run to the goal. No collapse, no clear
    plateau.
- Decision: not adopted. Speed improves a lot, but an early crash is too cheap (header of
  `scripts/M4_train.m`): next variant "time028crash10" (time -0.28 and crash -10), one change
  with respect to time028, trained on Victor's laptop; prediction written before training.
  It does not wait for Roberto's crash10, which stays the reference for the crash change alone.
- Files affected: `results/M4/M4_agent_time028.mat`, `results/M4/M4_train_time028_log.txt`,
  `results/M4/M4_evaluate_time028.{fig,png,mat}`, `results/M4/M4_evaluate_time028_log.txt`,
  `rewards/time028crash10/rewardfun.m` (new), `scripts/M4_train.m` (header).
- Verification: both logs end with status OK and print the variant, the options applied and
  the path `rewards/time028/rewardfun.m`.
- Links: OPEN_QUESTIONS Q2; `M2_reward_analysis.md` (conclusion 4); commit 2d5dca1.

### 2026-12-04 - M4: crash10 trained and evaluated (not adopted); evaluation machine check
- Type: result
- Author: Roberto Moullec with Claude
- Why: tasks 1-3 of the entry of 2026-12-03 (crash10 on Roberto's laptop, machine check).
- What:
  - Training (`results/M4/M4_train_crash10_log.txt`): variant, `rewards/crash10/rewardfun.m`
    and options 100 / 5e-05 / 0.3 as required; 5000 episodes, 532 170 agent steps (106 per
    episode, M2 reference 46), 2.76 h (30.1 episodes/min), mean reward of the last 100
    episodes -12.39. Run in Roberto's own MATLAB session; an earlier launch on 2026-12-03,
    through the MATLAB session driven by Claude (MCP), stopped without leaving any file
    (cause not found; long runs now go in the member's own MATLAB).
  - Evaluation (`results/M4/M4_evaluate_crash10_log.txt`; TW1_evaluate, N = 1000, seed 0,
    own reward, Q2): success 0.0 %, crash 5.9 %, timeout 94.1 %, penalised mean 30.0 s.
    Prediction (success >= 98 %) refuted: the agent learned to avoid the goal and wander
    until the 30 s timeout, and still crashes more often than the reference (1.2 %).
    Reading: with the goal bonus unchanged (+5) and a crash at -10, wandering is the
    "safe" policy. Decision: crash10 is not adopted. For time028crash10 (Victor, entry
    above): crash10 alone shows the risk stated in its prediction ("wanders until the
    timeout"); with the time term at -0.28 a timeout costs about twice as much, so it may
    not happen there.
  - Machine check: `M2_agent_original` evaluated on Roberto's laptop (R2025b), N = 1000,
    seed 0: 98.8 % (988 / 12 / 0), 7.304 +/- 0.061 s, median 7.250 s, std 0.974 s,
    min / max 4.50 / 10.50 s, penalised 7.577 s, identical to Victor's laptop
    (`results/M2/M2_evaluate_log.txt`). The evaluation does not depend on the machine; the
    difference between laptops is in the training only (Q13).
- Files affected: `results/M4/` (agent, training and evaluation logs, figure), `PROJECT_LOG.md`.
- Verification: logs read; machine-check numbers compared line by line with the M2 log.
- Links: entry of 2026-12-03 (M4); OPEN_QUESTIONS Q2, Q13; `scripts/M4_train.m` (prediction).

### 2026-12-04 - M4: variant time028crash5 for Roberto's laptop (hedge); task for Roberto
- Type: decision
- Author: Victor Gargallo with Claude
- Why: time028 crashes early (80.0 %) and crash10 wanders (0.0 %, 94.1 % timeouts). Tonight
  Victor trains time028crash10, which may close both traps but may also wander. With M5
  needing a winner and the deadline on 11 December, a second variant in parallel can save
  one night if time028crash10 fails.
- What: "time028crash5": time term -0.28 and crash term -5 (between time028 and
  time028crash10); one change with respect to time028. Prediction in the header of
  `scripts/M4_train.m`, written before training. Pros: two results tomorrow; with
  time028crash10 it shows how large the crash penalty must be. Cons: trained on another
  machine (training not reproducible across laptops, Q13; the evaluation is, entry above),
  more logging. Rejected: no training on Roberto's laptop tonight (simpler, but a failure of
  time028crash10 would cost one more night).
- **Task for Roberto (Claude: start here after `git pull`):**
  1. Roberto's own MATLAB (not the session driven by Claude), fresh session, laptop idle,
     plugged in, sleep set to Never, in `Team Work 1/`:
     `m4Variant = "time028crash5"; tw1_run_logged("M4_train", "results/M4/M4_train_time028crash5_log.txt")`.
     The log must show `Variant: time028crash5`, the path `rewards/time028crash5/rewardfun.m`
     and the options 100, 5e-05, 0.3.
  2. When it finishes, fresh session:
     `m4Variant = "time028crash5"; tw1_run_logged("M4_evaluate", "results/M4/M4_evaluate_time028crash5_log.txt")`.
  3. Learning curve (moving mean over 100 episodes, episodes 500 ... 5000), pasted in the log entry:
     `S = load("results/M4/M4_agent_time028crash5.mat"); k = (500:500:5000)'; r = movmean(S.curve.episodeReward,[99 0]); s = movmean(S.curve.episodeSteps,[99 0]); disp([k reshape(r(k),[],1) reshape(s(k),[],1)])`
  4. Commit and push `results/M4/` and the log entry. Also pending: Roberto's M3 rows in
     `AI_use_log.md`, to close M3.
- Files affected: `rewards/time028crash5/rewardfun.m` (new), `scripts/M4_train.m` (header),
  `PROJECT_LOG.md`.
- Links: entries of 2026-12-03 and 2026-12-04 (M4); OPEN_QUESTIONS Q2, Q13.

### 2026-12-05 - M4: time028crash5 trained and evaluated (objective met); MATLAB hangs on Roberto's laptop
- Type: result
- Author: Roberto Moullec with Claude
- Why: task of the entry of 2026-12-04 (time028crash5 on Roberto's laptop).
- What:
  - Training (`results/M4/M4_train_time028crash5_log.txt`): variant,
    `rewards/time028crash5/rewardfun.m` and options 100 / 5e-05 / 0.3 as required; 5000
    episodes, 130 043 agent steps (26.0 per episode), 246.5 min (4.1 h, 20.3 episodes/min),
    mean reward of the last 100 episodes -5.36 (not comparable across rewards).
  - Evaluation (`results/M4/M4_evaluate_time028crash5_log.txt`; TW1_evaluate, N = 1000,
    seed 0, own reward, Q2): success 98.2 % (18 crashes, 0 timeouts), mean time to goal
    6.645 +/- 0.056 s (median 6.750 s, std 0.899 s, min / max 4.00 / 9.00 s), penalised
    7.066 s. Vs trained15: -0.590 +/- 0.084 s (significantly lower), success -0.7 +/- 1.0
    points (not significantly lower). Vs `M2_agent_original`: -0.659 +/- 0.083 s, success
    -0.6 +/- 1.1 points. **Objective vs trained15: met** (first M4 variant to meet it).
  - Prediction: mean time 6.2-6.8 s met (6.645 s); success 90-97 % exceeded (98.2 %);
    wall-clock 3-8 h met (4.1 h).
  - Learning curve (moving mean over 100 episodes, episodes 500 ... 5000): reward -12.3,
    -8.3, -7.9, -7.5, -7.6, -6.4, -5.4, -5.4, -5.2, -5.4; steps 31.1, 13.9, 12.9, 12.8, 14.4,
    20.4, 27.8, 30.2, 32.6, 34.4. As time028: episodes 1000-2500 end in early crashes (about
    13 steps); from 3000 the agent reaches the goal. Steps still rising at 5000: no clear
    plateau.
  - Limits, to state in the report: success 98.2 % is only 0.3 points above the 97.9 %
    threshold; one training only, on Roberto's laptop (training not reproducible across
    laptops, Q13; the evaluation is, entry of 2026-12-04). Whether this agent goes to M5 is
    a team decision.
  - Incident: the first two launches of the evaluation (16:30 and 17:06) hung after about
    5-6 min: MATLAB "Busy" at 0 % CPU, then "The connection to the MATLAB process has been
    lost"; MATLAB had to be ended from the Task Manager. The third launch (17:35) finished
    in 341 s with status OK, and MATLAB hung again after it. Memory was at about 86-87 %
    (other programs open). Cause not found; no file was affected (the evaluation writes
    only at the end).
- Files affected: `results/M4/` (agent, training and evaluation logs, figure), `PROJECT_LOG.md`.
- Verification: both logs end with status OK and print the variant, the options and the
  rewardfun path; key numbers checked in the log on disk.
- Links: entries of 2026-12-04 (M4); OPEN_QUESTIONS Q2, Q13; `scripts/M4_train.m` (prediction).

### 2026-12-06 - M4: time028crash10 trained and evaluated (not adopted); M4 result
- Type: result
- Author: Victor Gargallo with Claude
- What (time028crash10, Victor's laptop): `scripts/M4_train.m`, fresh MATLAB session, laptop
  not used; evaluated with `scripts/M4_evaluate.m` (own reward, N = 1000, seed 0).
  - Training: 284.8 min (4.7 h), 191 458 agent steps (38.3 per episode), mean reward over the
    last 100 episodes -10.69.
  - Evaluation: success 92.7 % (1.7 % crashes, 5.6 % timeouts), mean time to goal
    9.231 +/- 0.122 s (median 9.000 s, max 20.50 s). Vs trained15: +1.996 +/- 0.137 s
    (significantly higher), success -6.2 +/- 1.7 points. Objective: not met.
  - Prediction (success >= 97 %, 6.2-7.0 s, 5-8 h): success and mean time not met (the
    stated risk, a cautious agent that loses speed or wanders, happened); wall-clock met.
  - Learning curve (moving mean over 100 episodes, episodes 500 ... 5000): reward -30.3,
    -15.3, -13.2, -13.2, -12.9, -11.4, -9.1, -9.1, -10.1, -10.7; steps 106.1, 23.2, 15.7,
    15.4, 13.3, 19.1, 26.1, 44.6, 51.2, 54.8. Wanders at first (as crash10), crashes early
    in episodes 1000-2500 (as time028), reaches the goal at about 3500 (26 steps), then
    drifts to longer episodes until 5000: the saved agent (episode 5000) is not the best
    one seen during training.
- M4 result (all variants: 5000 episodes, course agent and options, own reward, N = 1000,
  seed 0):

  | Variant (laptop) | Success | Crash | Timeout | Mean time to goal | Vs trained15 |
  |---|---|---|---|---|---|
  | Reference `M2_agent_original` (course reward) | 98.8 % | 1.2 % | 0 % | 7.304 +/- 0.061 s | not lower |
  | time028: time -0.28 (Victor) | 80.0 % | 20.0 % | 0 % | 6.199 +/- 0.059 s | -1.04 s; success -18.9 points |
  | crash10: crash -10 (Roberto) | 0.0 % | 5.9 % | 94.1 % | - | success -98.9 points |
  | time028crash10: time -0.28, crash -10 (Victor) | 92.7 % | 1.7 % | 5.6 % | 9.231 +/- 0.122 s | +2.00 s; success -6.2 points |
  | **time028crash5: time -0.28, crash -5 (Roberto)** | **98.2 %** | **1.8 %** | **0 %** | **6.645 +/- 0.056 s** | **-0.59 +/- 0.08 s; success -0.7 +/- 1.0 (n.s.)** |

  - Each term moves what was expected: the time term gives speed (time028, -1.04 s), the
    crash term removes crashes (20 % -> 1.7 %). But the agent always finds the cheapest
    failure the reward leaves: early crashes (time028), wandering (crash10), excessive
    caution (time028crash10). What matters is the balance between the terms: crash -5 keeps
    most of time028's speed with the crash rate of the reference.
  - time028crash5 is the only variant that meets the objective (time significantly lower
    than trained15, success >= 97.9 %), and has the best penalised mean (7.066 s vs 7.577 s
    for the reference). Limits: success only 0.3 points above the threshold (its own
    95 % CI is +/- 0.8); one training only, on Roberto's laptop (Q13); its steps per episode
    still rise at 5000 (28 -> 34 from 3500), a milder form of the drift of time028crash10.
  - With the -0.28 rewards the goal is found only at about episode 3500, and the final agent
    can drift: relevant for the length of the M5 training.
- Decision: the M4 reward is time028crash5. How M5 trains it (laptop, number of episodes,
  the drift) is decided by the team at the start of M5.
- Files affected: `results/M4/M4_agent_time028crash10.mat`, `results/M4/M4_train_time028crash10_log.txt`,
  `results/M4/M4_evaluate_time028crash10.{fig,png,mat}`, `results/M4/M4_evaluate_time028crash10_log.txt`
  (commit 4819443), `PROJECT_LOG.md`.
- Verification: both time028crash10 logs end with status OK and print the variant, the
  options and the path `rewards/time028crash10/rewardfun.m`; the table was checked against
  the five evaluation logs.
- Links: entries of 2026-12-03 to 2026-12-05 (M4); OPEN_QUESTIONS Q2, Q10, Q13; `M2_reward_analysis.md`.

## M5 - Final long training

**Stage summary (closed 2026-12-10):** the M4 agent (reward time028crash5) was continued in two chunks of 5000 episodes on Victor's laptop (`scripts/M5_train.m`): chunk 2 (15 000 episodes) gave 98.6 %, 6.221 +/- 0.042 s, -14.0 % vs trained15 ("good"). M5 was then reopened to aim at -20 % (improvement plan; `propuestas_mejora_roberto.md`): two rounds of one change each, 5000 episodes per run from a saved agent (`scripts/M5x_train.m`, `scripts/M5x_evaluate.m`), snapshots every 1000 episodes, selection on seed 1 and report on seed 0, adoption only if significantly faster than the current final agent (95 % CI of the difference) with success above the limit, predictions written before training. Round 1: noise 0.1 (noise01: adopted, 98.5 %, 6.090 s) and time -0.35 / crash -6.25 (time035crash625: 98.0 %, 6.131 s, not adopted under 98.3 %). The professor confirmed that the success limit comes from our own baseline (>= 97.9 %, Q10), so round 2 followed the branch "both improve": half learning rate on noise01 (noise01lr: -0.034 +/- 0.058 s, not adopted) and noise 0.1 on time035crash625 (time035noise01: adopted). **Final agent:** `results/M5/M5x_time035noise01_snap5.mat` (reward time035crash625); N = 1000, seed 0: 98.4 %, 6.006 +/- 0.040 s, penalised 6.390 s; vs trained15 -1.229 +/- 0.075 s, -17.0 %; meets both success limits (97.9 % and 98.3 %); "excellent" (5.79 s) not reached. Training cost of the final agent (from scratch, M4 + M5): 25 000 episodes, 34.6 h; including the two M5x runs not adopted, 35 000 episodes and about 39.8 h, plus one launch lost to a Windows Update restart. Incidents: MATLAB hangs in evaluations on Roberto's laptop (cause unknown); the lost launch. Open questions carried over to M6: none.

### 2026-12-06 - M4 closed; M5 plan (team decisions)
- Type: decision
- Author: Victor Gargallo with Claude
- M4 closed with the reward time028crash5 (entry above). Rejected: one more round of reward
  variants (time -0.35, crash -6/-7): one night per two variants, and with one training per
  variant a small difference could not be told from luck ("not with one lucky run").
- M5 decisions:
  1. Continue the M4 agent time028crash5 (5000 episodes) instead of a new training from
     scratch. Pros: it already reaches the goal (the -0.28 rewards need about 3500 episodes
     to find it), the M4 agent stays as a fallback, and it follows the plan of 2026-12-01
     (OPEN_QUESTIONS Q13). Cons: started on Roberto's laptop and continued on Victor's
     (declared); its buffer was not saved.
  2. Chunks of 5000 episodes on Victor's laptop (day or night, laptop idle). Chunk 1 brings
     it to 10 000 episodes; chunk 2 (15 000, the training budget of trained15) is decided
     after chunk 1.
  3. Drift: only the agent at the end of each chunk is evaluated (N = 1000, seed 0), with the
     rule in the header of `scripts/M5_train.m`, fixed before training. Rejected: snapshots
     every 1000 episodes (choosing the best of many with the same evaluation is optimistic).
  4. The saved M4 agent has an empty experience buffer (Length 0, checked in MATLAB): chunk 1
     uses NumWarmStartSteps = 10000 (fill the buffer before learning; default 128). Each chunk
     saves the agent with its buffer (SaveExperienceBufferWithAgent, checked to exist and to
     keep the buffer after save and load) for the next chunk; that file is committed only if
     it is under 100 MB (GitHub limit).
- Files affected: `scripts/M5_train.m`, `scripts/M5_evaluate.m` (new), `PROJECT_LOG.md`.
- Links: OPEN_QUESTIONS Q2, Q3, Q10, Q13; entries of M4.

### 2026-12-06 - M5 chunk 1 trained and evaluated; chunk 2 decided
- Type: experiment + decision
- Author: Victor Gargallo with Claude
- Chunk 1: the M4 agent time028crash5 continued for 5000 episodes (10 000 in total) on
  Victor's laptop (R2024b): 414.3 min = 6.9 h (12.1 episodes/min), 178 887 steps (35.8 per
  episode). Start checked in the log: rewardfun time028crash5, buffer 0, NumWarmStartSteps
  10000. Saved buffer: 178 887 experiences, 16 MB (committed).
- Curve (moving mean of 100 episodes, episodes 500 ... 5000 of the chunk): reward -5.2, -6.0,
  -4.1, -5.3, -4.6, -5.4, -4.5, -4.9, -5.7, -5.5; steps 35.4, 38.8, 34.3, 39.7, 32.5, 38.5,
  36.0, 37.5, 37.6, 39.1. No dip at the start (the warm-up worked); flat reward.
- Evaluation (TW1_evaluate unmodified, N = 1000, seed 0, reward time028crash5; 856 s):
  success 98.5 %, crash 1.5 %, timeout 0 %; mean time to goal 6.359 +/- 0.047 s;
  penalised mean 6.714 s.
  - vs the M4 agent: time -0.286 +/- 0.073 s (significantly lower), success +0.3 +/- 1.1.
  - vs trained15: time -0.876 +/- 0.078 s (-12.1 %), success -0.4 +/- 1.0: objective met,
    and past the -10 % "good" mark.
  - vs M2_agent_original: time -0.945 +/- 0.077 s, success -0.3 +/- 1.0.
- Prediction check: success and the 6.3-6.9 s range were right (low end), but the
  significant gain and the -10 % mark happened although "not expected": the prediction was
  conservative. Wall-clock was underestimated (6.9 h vs 4.5-6 h: 35.8 steps per episode,
  not about 30). The rise in steps in the training curve (34 -> 37-39) did not show in the
  evaluation (training includes exploration noise).
- Decision: run chunk 2 (+5000 episodes, 15 000 in total = the training budget of
  trained15). Pros: chunk 1 still improved; the same budget as trained15 gives a fairer
  comparison. Cons: about 7 h more of laptop time; drift risk, covered by the rule fixed
  before training (chunk 1 is kept if chunk 2 is significantly worse). Rejected: close M5
  now with chunk 1 (no knowledge of whether it keeps improving).
- Current M5 result: chunk 1, until chunk 2 is evaluated.
- Files affected: `results/M5/` (chunk 1 files), `scripts/M5_train.m` (header: chunk 2
  prediction), `PROJECT_LOG.md`.

### 2026-12-07 - M5 chunk 2 trained and evaluated; M5 closed
- Type: experiment + decision
- Author: Victor Gargallo with Claude
- Chunk 2: chunk 1 continued for 5000 episodes (15 000 in total, the training budget of
  trained15) on Victor's laptop (R2024b): 424.2 min = 7.07 h (11.8 episodes/min), 171 929
  steps (34.4 per episode). Start checked in the log: M5_agent_chunk1_buffer.mat, buffer
  178 887. Saved buffer: 350 816 experiences, 31 MB (committed).
- Curve (moving mean of 100 episodes, episodes 500 ... 5000 of the chunk): reward -4.7, -4.1,
  -4.6, -3.3, -4.3, -5.0, -3.5, -4.0, -5.8, -4.1; steps 37.1, 32.6, 35.2, 30.9, 32.7, 34.5,
  31.5, 34.5, 37.0, 32.9. No dip at the start (the saved buffer worked); no drift towards
  caution (steps did not rise).
- Evaluation (TW1_evaluate unmodified, N = 1000, seed 0, reward time028crash5; 395 s):
  success 98.6 %, crash 1.4 %, timeout 0 %; mean time to goal 6.221 +/- 0.042 s;
  penalised mean 6.554 s.
  - vs chunk 1: time -0.138 +/- 0.063 s (significantly lower), success +0.1 +/- 1.0.
  - vs the M4 agent: time -0.424 +/- 0.070 s, success +0.4 +/- 1.1.
  - vs trained15 (same budget, 15 000 episodes): time -1.014 +/- 0.076 s (-14.0 %),
    success -0.3 +/- 1.0: objective met.
  - vs M2_agent_original: time -1.083 +/- 0.074 s, success -0.2 +/- 1.0.
- Prediction check: success, the 6.1-6.5 s range and the wall-clock (6.5-7.5 h) were right;
  "no significant change from chunk 1" was wrong (a small significant gain): as in chunk 1,
  the prediction was conservative. Gains shrink: -0.286 s (chunk 1), -0.138 s (chunk 2).
- Decision (rule fixed before training): the final M5 agent is chunk 2,
  `results/M5/M5_agent_chunk2.mat`. M5 closed. Rejected: chunk 3 (it breaks the planned
  budget, so the comparison with trained15 would no longer be at equal training; about 7 h
  more; shrinking gains, -20 % = 5.79 s still far).
- Total training cost of the final agent: 15 000 episodes, 18.1 h (M4 4.11 h on Roberto's
  laptop, R2025b; M5 6.91 + 7.07 h on Victor's laptop, R2024b); declared, as training is
  machine-dependent.
- Files affected: `results/M5/` (chunk 2 files), `PROJECT_LOG.md`.

### 2026-12-08 - M5 reopened: improvement plan adopted (target -20 %)
- Type: decision
- Author: Victor Gargallo with Claude
- Why: the team wants to try to raise the improvement from -14.0 % towards -20 % ("excellent",
  5.79 s). The plan is Roberto's proposal (`propuestas_mejora_roberto.md`, 2026-12-08),
  adopted instead of a simpler one by Victor/Claude (time -0.35 with crash -5, reusing the
  chunk 2 buffer), which it improves: it keeps the crash/time ratio, does not reuse a buffer
  whose rewards were computed with the old reward, and selects snapshots on a seed that is
  not the reported one. Roberto's rough physical bound (about 5.61 s with no time lost
  turning; not validated) makes -20 % unlikely (estimated 5-10 %); most likely -16/-17 %.
- Round 1 (night of 2026-12-08, 5000 episodes each, from the chunk 2 agent, one change each):
  - Victor: `time035crash625` (time -0.35, crash -6.25, both x 1.25; terminal-step sign
    checked, Q2): empty buffer + NumWarmStartSteps 10000.
  - Roberto: `noise01` (exploration noise 0.3 -> 0.1, same reward): chunk 2 buffer.
  - Predictions in the header of `scripts/M5x_train.m`.
- Selection and rule, fixed before training: a snapshot every 1000 episodes; the snapshot
  with the lowest mean time among those with success >= 98.3 % on seed 1 is selected, and
  reported on seed 0; adopted only if significantly faster than chunk 2 on seed 0 (CI of the
  difference, Q3) and success >= 98.3 % (professor's baseline minus 1). Otherwise chunk 2
  stays the final agent. Chunk 2 (15 000 episodes, -14.0 %) stays the main result; any
  adopted agent is reported with its extra episodes, hours, the reward change mid-training
  and the machine.
- Round 2 (2026-12-09), decided now: both improve -> Victor combines both changes from his
  selected snapshot, Roberto continues his with half the learning rate; only time035crash625
  improves -> Victor continues it, Roberto applies noise 0.1 to Victor's snapshot; only
  noise01 improves -> Roberto continues it with half the learning rate, Victor applies the
  time pressure to Roberto's snapshot; neither -> stop, negative result, time goes to M6.
  Results frozen on 2026-12-10 at midday.
- Limit (declared): no control run (continuation without changes), so part of any gain may
  come from training longer (about -0.07 s by the chunk trend).
- Files affected: `rewards/time035crash625/rewardfun.m`, `scripts/M5x_train.m`,
  `scripts/M5x_evaluate.m` (new), `PROJECT_LOG.md`.
- Verification: `checkcode` reports nothing for the three new files; files checked on disk
  byte by byte (CRLF).
- Links: `propuestas_mejora_roberto.md`; OPEN_QUESTIONS Q2, Q3, Q10; entry of 2026-12-07.

### 2026-12-08 - M5x round 1: time035crash625 trained and evaluated (not adopted)
- Type: experiment
- Author: Victor Gargallo with Claude
- Training (`scripts/M5x_train.m`, run time035crash625): chunk 2 agent without buffer,
  reward time -0.35 / crash -6.25, NumWarmStartSteps 10000; 5 blocks of 1000 episodes
  (15 000 -> 20 000) on Victor's laptop (R2024b): 543.6 min = 9.06 h (9.2 episodes/min),
  174 453 steps (34.9 per episode; per block 34.9, 35.1, 35.1, 33.6, 35.7). Start checked in
  the log (rewardfun time035crash625, buffer 0, noise 0.3). Mean reward of the last 100
  episodes per block: -7.77, -6.98, -8.51, -7.27, -10.45 (not comparable with earlier rewards:
  other time and crash terms). Saved buffer: 174 453 experiences, 16 MB (committed).
- Reference: chunk 2 on seed 1 was evaluated by both members at the same time (Roberto,
  R2025b, committed in ace5b6e; Victor, R2024b): identical results (99.3 %, 6.196 +/- 0.044 s),
  one more check that the evaluation does not depend on the machine. Victor's log is kept as
  `M5x_chunk2_seed1_R2024b_log.txt`; his duplicate `.mat` was dropped (Roberto's is used).
- Selection on seed 1 (N = 1000; vs chunk 2, 6.196 s):
  snap1 98.7 %, 6.286 s (+0.091 +/- 0.062); snap2 99.0 %, 6.212 s (+0.017 +/- 0.063);
  snap3 98.8 %, 6.144 s (-0.052 +/- 0.061); snap4 98.8 %, 6.144 s (-0.052 +/- 0.062);
  snap5 98.5 %, 6.128 s (-0.067 +/- 0.062). Selected: snap5. Snap3 and snap4 give identical
  numbers: checked in MATLAB that their actor parameters differ (isequal = 0), so it is a
  coincidence of the 0.25 s grid, not a block without learning.
- Report on seed 0 (N = 1000, reward time035crash625, Q2): success 98.0 %, crash 2.0 %,
  timeout 0 %; mean time 6.131 +/- 0.042 s (-15.3 % vs trained15); vs chunk 2: time
  -0.090 +/- 0.059 s (significantly lower), success -0.6 points.
- Decision (rule fixed before training): **not adopted**, success 98.0 % < 98.3 %. It would
  meet the assignment objective with our baseline (>= 97.9 %, Q10) but not with the
  professor's (99.3 % - 1); the rule was not changed after seeing the result. Reported as a
  finding: more time pressure gives a faster agent (-0.09 s) at the cost of more crashes
  (+0.6 points), the expected speed/safety trade-off. Chunk 2 stays the final agent unless
  noise01 (Roberto) is adopted.
- Prediction check: gain -0.09 s vs -0.15 to -0.25 s predicted (below); more crashes, the
  stated risk, happened; wall-clock 9.06 h vs 6-7 h (underestimated: 9.2 episodes/min, not
  about 12, with the same steps per episode as M5; cause not known).
- Round 2 depends on noise01 (tree in the entry above).
- Files affected: `results/M5/M5x_time035crash625_*` (5 snapshots, buffer, training log,
  seed 1 and seed 0 evaluations, figure), `results/M5/M5x_chunk2_seed1_R2024b_log.txt`,
  `PROJECT_LOG.md`.

### 2026-12-08 - M5x round 1: noise01 trained and evaluated (adopted)
- Type: experiment + decision
- Author: Roberto Moullec with Claude
- Training (`scripts/M5x_train.m`, run noise01): chunk 2 agent with its buffer (350 816), same
  reward time028crash5, exploration noise 0.3 -> 0.1; 5 blocks of 1000 episodes (15 000 ->
  20 000) on Roberto's laptop (R2025b): 156.1 min = 2.6 h (32.0 episodes/min), 131 971 steps
  (26.4 per episode). Checked before training: R2025b loads the buffer file, and setting the
  noise on the loaded agent really changes its exploration noise (std of the exploration
  actions around the greedy action x 0.32; commit ace5b6e). Mean reward of the last 100
  episodes per block: -0.61, -0.68, -0.46, -0.64, -0.52 (not comparable with chunk 2: less
  exploration noise). Saved buffer: 482 787 experiences, 43 MB (committed).
- Selection on seed 1 (N = 1000; vs chunk 2, 6.196 s): snap1 99.1 %, 6.173 s (-0.023 +/- 0.062);
  snap2 99.2 %, 6.201 s (+0.005 +/- 0.062); snap3 99.1 %, 6.119 s (-0.076 +/- 0.061);
  snap4 98.9 %, 6.071 s (-0.125 +/- 0.061); snap5 99.0 %, 6.066 s (-0.129 +/- 0.061).
  Selected: snap5. Still improving at block 5.
- Report on seed 0 (N = 1000, reward time028crash5): success 98.5 % (15 crashes, 0 timeouts),
  mean time 6.090 +/- 0.041 s, penalised 6.449 s; vs chunk 2: -0.131 +/- 0.058 s
  (significantly lower), success -0.1 points; **-15.8 % vs trained15**. The seed 0 gain equals
  the seed 1 gain (-0.131 vs -0.129 s): no sign that the selection inflated it.
- Decision (rule fixed before training, success >= 98.3 %): **adopted**. New final agent:
  `results/M5/M5x_noise01_snap5.mat`, 20 000 episodes, 20.7 h in total (18.08 + 2.60).
  Chunk 2 stays the result at equal budget with trained15 (15 000 episodes, -14.0 %).
- Prediction check: -0.05 to -0.15 s predicted, -0.131 s measured (met); wall-clock 4-6 h
  predicted, 2.6 h measured.
- Limits (declared): no control run, so part of the gain may come from training longer (about
  -0.07 s by the chunk trend). Both round 1 runs trained 5000 more episodes from chunk 2:
  noise01 gained -0.131 s with the same success, time035crash625 -0.090 s with more crashes.
- Round 2: per the tree of the plan entry ("only noise01 improves" under the rule fixed before
  training). Roberto proposes an adjustment after a clarification from the professor about the
  baseline (`propuestas_mejora_roberto.md`, section 8); Victor decides.
- Files affected: `results/M5/M5x_noise01_*` (5 snapshots, buffer, training log, seed 1 and
  seed 0 evaluations, figure), `PROJECT_LOG.md`.

### 2026-12-08 - M5x round 2 decided (branch "both improve")
- Type: decision
- Author: Victor Gargallo with Claude
- After round 1: noise01 snap5 adopted (Roberto's entry above: 98.5 %, 6.090 +/- 0.041 s,
  -15.8 % vs trained15), the new final agent; time035crash625 snap5 not adopted under the
  98.3 % rule (98.0 %, 6.131 s).
- New information: the professor confirmed that the success limit is our own baseline minus
  1 point (>= 97.9 %, OPEN_QUESTIONS Q10; reported by Roberto). Under it time035crash625 also
  meets the round 1 rule, so round 2 follows the branch "both improve" of the tree fixed
  before training (propuestas_mejora_roberto.md, section 8, adopted by Victor). The final
  agent after round 1 does not change (noise01 is faster and meets both limits).
- Round 2 (one change each, 5000 episodes, 5 snapshots):
  - Victor, `time035noise01`: time035crash625 snap5 with its buffer, noise 0.3 -> 0.1.
  - Roberto, `noise01lr`: noise01 snap5 with its buffer, learning rate 5e-5 -> 2.5e-5.
  - Predictions and rule in the header of `scripts/M5x_train.m`: selection on seed 1 with
    success >= 98.3 % (kept: seed 0 gave 0.5-0.7 points less success than seed 1 for all
    three agents evaluated on both); adoption on seed 0 if significantly faster than noise01
    snap5 and success >= 97.9 %. Results frozen on 2026-12-10 at midday.
- Pros: the tree was fixed before training and only the limit changes, by outside
  information. Cons: the change of limit comes after round 1 results; it is declared, with
  both readings shown (98.3 % and 97.9 %).
- Files affected: `scripts/M5x_train.m`, `scripts/M5x_evaluate.m`, `PROJECT_LOG.md`.

### 2026-12-10 - M5x round 2: noise01lr trained and evaluated (not adopted)
- Type: experiment + decision
- Author: Roberto Moullec with Claude
- Training (`scripts/M5x_train.m`, run noise01lr): noise01 snap5 with its buffer (482 787),
  same reward time028crash5 and noise 0.1, actor and critic learning rate 5e-5 -> 2.5e-5;
  5 blocks of 1000 episodes (20 000 -> 25 000) on Roberto's laptop (R2025b): 155.1 min =
  2.6 h (32.2 episodes/min), 129 518 steps (25.9 per episode). Block 2 took 36.7 min (the
  others 29-30): a Windows update task ran in the background; no standby. Checked before
  training (2026-12-08, nothing saved): with one learning update on the same minibatch, the
  learning rate set on the loaded agent halves the parameter step exactly (actor 0.5001,
  critic 0.5000). Mean reward of the last 100 episodes per block: -0.50, -0.52, -0.41, -0.41,
  -0.57. Saved buffer: 612 305 experiences, 54 MB (committed).
- Selection on seed 1 (N = 1000; vs noise01 snap5, 99.0 %, 6.066 s): snap1 99.2 %, 6.060 s
  (-0.006 +/- 0.060); snap2 99.3 %, 6.058 s (-0.009 +/- 0.059); snap3 99.0 %, 6.032 s
  (-0.034 +/- 0.059); snap4 99.3 %, 6.048 s (-0.018 +/- 0.060); snap5 99.2 %, 6.046 s
  (-0.020 +/- 0.060). Selected: snap3. None significantly faster; the five are within 0.03 s.
- Report on seed 0 (N = 1000, reward time028crash5): success 98.3 % (17 crashes, 0 timeouts),
  mean time 6.056 +/- 0.041 s, penalised 6.463 s; vs noise01 snap5: -0.034 +/- 0.058 s (not
  significant), success -0.2 points; -16.3 % vs trained15.
- Decision (rule fixed before training: significantly faster than noise01 snap5 and success
  >= 97.9 %): **not adopted**. noise01 snap5 stays the final agent (20 000 episodes, 20.7 h,
  -15.8 %). Cost of this run: 2.6 h (the selected snapshot after 1.6 h).
- Prediction check: -0.03 to -0.10 s predicted, -0.034 s measured (inside the range, at its
  weak end, not significant); success about 98.5 % predicted, 98.3 % measured; about 40 %
  chance of adoption predicted, not adopted; wall-clock 2.5-3.5 h predicted, 2.6 h measured.
- Reading: halving the learning rate for 5000 more episodes gave no measurable gain; the flat
  seed 1 results suggest that this agent gains little from more training at noise 0.1.
- Files affected: `results/M5/M5x_noise01lr_*` (5 snapshots, buffer, training log, seed 1 and
  seed 0 evaluations, figure), `PROJECT_LOG.md`.

### 2026-12-10 - M5x round 2: time035noise01 trained and evaluated (adopted)
- Type: experiment + decision + incident
- Author: Victor Gargallo with Claude
- Incident: the first launch (evening of 2026-12-08, Victor's laptop) was lost: Windows Update
  restarted the laptop at 03:08-03:14 on 2026-12-09 (System event 1074, TrustedInstaller,
  "planned operating-system update"); no snapshot or log had been saved. Relaunched on
  2026-12-09 at 16:57 after pausing Windows Update and setting sleep to "never" when plugged
  in. At relaunch Simulink offered to restore an autosave copy of `whrobot.slx` left by the
  restart; not restored (the course file is unchanged, `*.autosave` is git-ignored).
- Training (`scripts/M5x_train.m`, run time035noise01): time035crash625 snap5 with its buffer
  (174 453), same reward time035crash625, noise 0.3 -> 0.1; 5 blocks of 1000 episodes
  (20 000 -> 25 000) on Victor's laptop (R2024b): 447.2 min = 7.45 h (11.2 episodes/min),
  129 996 steps (26.0 per episode). Mean reward of the last 100 episodes per block: -2.54,
  -2.44, -2.13, -2.46, -2.46. Saved buffer: 304 449 experiences, 27 MB (committed).
- Selection on seed 1 (N = 1000; vs noise01 snap5, 99.0 %, 6.066 s): snap1 99.0 %, 6.102 s
  (+0.036 +/- 0.060); snap2 99.0 %, 6.041 s (-0.026 +/- 0.059); snap3 98.9 %, 6.068 s
  (+0.002 +/- 0.060); snap4 99.2 %, 6.016 s (-0.051 +/- 0.059); snap5 98.8 %, 5.995 s
  (-0.071 +/- 0.059, significant). Selected: snap5.
- Report on seed 0 (N = 1000, reward time035crash625): success 98.4 % (16 crashes,
  0 timeouts), mean time 6.006 +/- 0.040 s, penalised 6.390 s; vs noise01 snap5:
  -0.084 +/- 0.057 s (significant), success -0.1 points; -17.0 % vs trained15.
- Decision (rule fixed before training: significantly faster than noise01 snap5 and success
  >= 97.9 %): **adopted**. noise01lr was not adopted, so time035noise01 snap5 is the
  **final agent**: `results/M5/M5x_time035noise01_snap5.mat` (25 000 episodes; training
  chain chunk 2 18.08 h + time035crash625 9.06 h + this run 7.45 h = 34.6 h, without the
  lost launch).
- Prediction check: -0.03 to -0.12 s predicted, -0.084 s measured; success 97.5-98.5 %
  predicted, 98.4 % measured; about 35 % chance of adoption predicted, adopted; wall-clock
  6-9 h predicted, 7.45 h measured.
- Reading: the faster reward (time035crash625) gave the speed and lowering the exploration
  noise recovered the success rate (98.0 % -> 98.4 %), so the two round 1 changes add up.
  The seed 1 time still falls at snap5, but results are frozen on 2026-12-10, so training
  stops here; -20 % (5.79 s) is not reached.
- Files affected: `results/M5/M5x_time035noise01_*` (5 snapshots, buffer, training log,
  seed 1 and seed 0 evaluations, figure), `PROJECT_LOG.md`.

## M6 - Presentation

### 2026-12-10 - M6: presentation created (PowerPoint, 10 slides, about 8 min)
- Type: decision + deliverable
- Author: Victor Gargallo with Claude
- Format (team decision): PowerPoint, in English (project rule: every deliverable in English),
  about 8 minutes, half each: Victor slides 1-5 and 10, Roberto slides 6-9; timed speaker
  notes on every slide. File: `presentation/TW1_presentation.pptx`.
- Content (the four points the professor asks for): the result first (trained15 7.235 s,
  98.9 % vs ours 6.006 s, 98.4 %); the strategy (milestones M0-M5x and the four rules); one
  slide per stage (M0-M1, M2-M3, M4, M5 and M5x); the comparison with trained15 (gains and
  costs, with the two `TW1_evaluate` figures); our code; lessons and AI use.
- Own figures (closes Q9): native PowerPoint charts built from the saved N = 1000
  `TW1_evaluate` results, without new simulations (M1 speed, M3 success rates, M5 mean-time
  evolution with the -10 % and -20 % lines). Pros: much clearer than the `TW1_evaluate`
  figure (overlapping pie labels, histogram bins off the 0.25 s grid). Cons: they are ours,
  not the course tool's; every value was checked against its log.
- Derived numbers (not printed by any log): ours vs trained15, mean time
  -1.229 +/- 0.075 s and success -0.5 +/- 1.0 points, computed from the two seed-0 logs with
  the Q3 method (normal CI of the difference; the same computation gives the +/-0.076 s of
  the chunk 2 log). Penalised mean -1.10 s (7.486 -> 6.390 s).
- Verification: the deck was opened in PowerPoint and exported slide by slide (no overflow
  or overlap); all numbers checked against `results/` logs and this log.
- Files affected: `presentation/TW1_presentation.pptx` (commit 3e2187a), `PROJECT_LOG.md`,
  `OPEN_QUESTIONS.md`.

### 2026-12-10 - M6: charts redrawn with shapes for Google Slides (correction)
- Type: correction
- Author: Victor Gargallo with Claude
- Corrects the M6 entry above ("native PowerPoint charts"). The team presents from Google
  Drive (Google Slides). There the three native PowerPoint charts (slides 4, 5 and 7) lost
  their category labels (shown as 1-4), as seen by Victor in the uploaded file.
- Change: the three charts are now drawn with shapes and text boxes (bars, gridlines, the
  dashed -10 % / -20 % lines and a manual legend), which Google Slides shows as PowerPoint
  does. Numbers are written with a decimal point, so the decimal comma that PowerPoint took
  from the Spanish regional setting is gone too. Same values as before; Q9 unchanged (still
  our own charts from the saved N = 1000 results).
- Verification: deck opened in PowerPoint, slides 4, 5 and 7 exported and checked; no native
  chart left in the file. The view in Google Slides is checked by Victor after the upload.
- Files affected: `presentation/TW1_presentation.pptx`, `PROJECT_LOG.md`.
