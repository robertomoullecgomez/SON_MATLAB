# SON_MATLAB

Reinforcement Learning team works for SON (Smart Optical Networks), ETSETB-UPC, 2026-27.
Team: Roberto Moullec, Victor Gargallo.

## Contents
| Folder | Work | Status |
|---|---|---|
| `Team Work 1/` | Warehouse robot (DDPG): develop an agent demonstrably better than MATLAB's `trained15` | M0 (baseline) done |
| `Team Work 2/` | - | not started |

## Requirements
MATLAB R2024b or later (tested on R2024b and R2025b, identical results) with Simulink,
Reinforcement Learning Toolbox and Deep Learning Toolbox.

## Getting started on a new computer
1. Clone the repository OUTSIDE OneDrive/Dropbox (sync tools and git conflict):
   `git clone https://github.com/robertomoullecgomez/SON_MATLAB.git`
2. In MATLAB: `cd "SON_MATLAB/Team Work 1"`, then `P = tw1_setup("scratch")`
   (adds paths, sends Simulink build files to `cache/`, which git ignores).
3. Optional check: `tw1_run_logged("M0_baseline", "results/M0/M0_baseline_log.txt")`
   (about 15-25 min) must give exactly the numbers in the committed log. Re-running
   overwrites files in `results/`: if they are identical, discard them with `git restore`.
4. Using Claude: set the MATLAB extension's Initial Working Folder to the repository root.
   Claude reads `CLAUDE.md` for the project rules.

## Team Work 1 layout
| Path | Content |
|---|---|
| `reinforcementlearning_course_files/` | Original course files (model, reward, agents) |
| `TW1_evaluate.m` | Official evaluation harness (never modified) |
| `tw1_setup.m`, `tw1_run_logged.m` | Shared helpers: setup, logged runs |
| `scripts/` | Milestone scripts: `M<k>_*.m`, one per milestone, k = 0-6 as numbered on ATENEA (`ASSIGNMENT.md`); `F_*.m`: familiarization stage |
| `results/M<k>/`, `results/F/` | Logs (`*_log.txt`), results (`.mat`), figures |
| `CLAUDE.md` | Project rules and key facts (also read by Claude) |
| `PROJECT_LOG.md` | Infrastructure changes, decisions, incidents |
| `AI_use_log.md` | AI contributions (for the mandatory AI-use declaration) |
| `OPEN_QUESTIONS.md` | Open questions with severity, owner and working assumption |

## Working rules
- `git pull` before starting; commit and `git push` when finishing. Pull again right before
  editing the shared logs.
- Binary files (`.slx`, `.mlx`, `.mat`) cannot be merged: only one person edits a given
  binary file at a time, after telling the other. New code goes in `.m` files.
- Original course files are modified only with team approval, preferably on a renamed copy,
  and every change is recorded in `PROJECT_LOG.md`. `TW1_evaluate.m` is never modified.
- Every reported number comes from `TW1_evaluate` with N = 1000; milestone scripts are run
  through `tw1_run_logged` so their full output is saved.
- Code and documents in English.

## Course material
`reinforcementlearning_course_files/` and `TW1_evaluate.m` are course material (MathWorks /
SON professor). This repository must stay private.
