# SON_MATLAB - general rules (both team works)

Each team work has its own `CLAUDE.md` with its specific rules and facts. **Before working inside a team-work folder (e.g. `Team Work 1/`), read its `CLAUDE.md`.**

## Working conventions (mandatory)
- **Explain before acting.** Before any action (running code, creating/modifying/deleting files, requesting access, changing settings), explain what will be done, why, and which files are affected, and wait for the team member's approval.
- **Narrate while acting.** During execution, briefly say what each step is doing and why as it happens, and report each step's result before moving on. No silent multi-step runs.
- Talk to the team members in **Spanish**. Every file, code comment, report and deliverable is in **English**.
- Goal: a 10/10 grade. Be critical and demanding: rigor, measurements and documentation over flashy results.
- **No file is created, modified or deleted without explicit approval.** The rules for each work's original course files are in that work's `CLAUDE.md`.
- One change at a time; write the prediction before training; log every experiment (what changed, episodes, wall-clock hours, result).
- Each team work keeps its own logs, in its own folder: `AI_use_log.md`, `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`. `AI_use_log.md` and `PROJECT_LOG.md` are organised by stage (one section per milestone); when a stage closes, its section is tidied once and gets a short stage summary, and is not edited afterwards.
- **End-of-session routine (`AI_use_log.md`)**: (1) Claude drafts one row per AI contribution of the session (all fields, including verification and decision), plus AI errors/incidents and team decisions; (2) Claude proposes a concrete way to verify each row; (3) the team member says in Spanish what was checked, how, and what was decided (or "not verified"); (4) Claude writes the final English text, shows it, and writes it to the file only after the team member validates or modifies it. Follow the scope at the top of `AI_use_log.md`: only contributions that shape the work, not routine mechanics.
- Infrastructure changes, team decisions, conventions and incidents go in `PROJECT_LOG.md`, following its scope and entry template (append to the current stage's section; corrections are new entries).
- Open questions go in `OPEN_QUESTIONS.md` (severity A/B/C, owner, status, working assumption); never delete one, mark it resolved with its answer.

## Pair work
- Team: **Roberto Moullec** and **Victor Gargallo**, each on their own computer with Claude Code. Shared files must work on both machines.
- No machine-specific absolute paths in code or shared docs. Use paths relative to the project root (each work's setup function returns them).
- **Binary files** (`.slx`, `.mlx`, `.mat`) cannot be merged by git: only one person edits a given binary file at a time, and tells the other first. New code goes in `.m` files whenever possible.
- **Git workflow**: `git pull` before starting any work, commit and `git push` when finishing. Pull again right before editing the shared logs (`PROJECT_LOG.md`, `AI_use_log.md`, `OPEN_QUESTIONS.md`).
- Every entry in `PROJECT_LOG.md` and every row in `AI_use_log.md` names the team member.
- Before starting work, read `PROJECT_LOG.md` (the current stage's section) to see what the other member did.

## Repository
- GitHub: `robertomoullecgomez/SON_MATLAB` (private: it contains course material). Root = this folder.
- `Team Work 1/`, `Team Work 2/`: one folder per team work. `README.md` explains the layout and how to set up a new computer.
- `.gitignore` excludes regenerable, machine-specific files (Simulink `cache/`, `slprj/`, `*.slxc`, `*.mex*`, editor backups). `.gitattributes` marks `.slx`, `.mlx`, `.mat`, `.fig` and other binaries as binary (never diffed or merged).

## Tooling rules (Claude + MATLAB)
- MATLAB MCP calls stop waiting after ~80 s but keep running in MATLAB: for long jobs, save results to a file and poll for it. Never relaunch a job blindly.
- **Verify every file write**: after writing or copying a file into the project, check the on-disk content (byte comparison or `fileread`). A copy tool once silently wrote a stale version (see `Team Work 1/PROJECT_LOG.md`).
- After changing a `.m` file, run `clear <name>; rehash` before calling it from MATLAB.
- `diary` does not capture output when MATLAB is driven through the MCP server: use each work's logging helper (`evalc`-based).
