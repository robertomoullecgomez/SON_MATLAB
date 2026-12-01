# SON_MATLAB - general rules (both team works)

Each team work has its own `CLAUDE.md` with its specific rules and facts. **Before working inside a team-work folder (e.g. `Team Work 1/`), read its `CLAUDE.md`.**

## Working conventions (mandatory)
- **Explain before acting.** Before any action (running code, creating/modifying/deleting files, requesting access, changing settings), explain what will be done, why, and which files are affected, and wait for the team member's approval.
- **Narrate while acting.** During execution, briefly say what each step is doing and why as it happens, and report each step's result before moving on. No silent multi-step runs.
- Talk to the team members in **Spanish**. Every file, code comment, report and deliverable is in **English**.
- Goal: a 10/10 grade. Be critical and demanding: rigor, measurements and documentation over flashy results.
- **Keep it simple.** Use the tools the course provides; no extra analyses, figures or open questions unless they block a decision or the assignment asks for them.
- **No file is created, modified or deleted without explicit approval.** The rules for each work's original course files are in that work's `CLAUDE.md`.
- One change at a time; write the prediction before training; log every experiment (what changed, episodes, wall-clock hours, result).
- Each team work keeps its own logs, in its own folder: `AI_use_log.md`, `PROJECT_LOG.md`, `OPEN_QUESTIONS.md`. `AI_use_log.md` and `PROJECT_LOG.md` are organised by stage (one section per milestone); when a stage closes, its section is tidied once and gets a short stage summary, and is not edited afterwards.
- **AI-use log (`AI_use_log.md`), kept per milestone**: (a) **end of every work session**: Claude appends 2-3 plain draft notes to the current milestone's section (what the AI did; no table, no verification), so nothing is lost between sessions or between team members; (b) **end of every milestone (closing routine)**: (1) Claude turns the notes into final rows (all fields: Annex 2 scope, verification, decision), plus AI errors/incidents and team decisions; (2) Claude proposes a concrete way to verify each row; (3) the team member says in Spanish what was checked, how, and what was decided (or "not verified"); (4) Claude writes the final English text, shows it, and writes it to the file only after the team member validates or modifies it; (5) the stage summary is added and the section is closed. Follow the scope at the top of `AI_use_log.md`: only contributions that shape the work, not routine mechanics.
- Infrastructure changes, team decisions, conventions and incidents go in `PROJECT_LOG.md`, following its scope and entry template (append to the current stage's section; corrections are new entries).
- Open questions go in `OPEN_QUESTIONS.md` (severity A/B/C, owner, status, working assumption, needed by); never delete one, mark it resolved with its answer.
- **At the start of every milestone**, check "Next blocking points" in `OPEN_QUESTIONS.md`: a question needed by that milestone must be answered (or decided by the team) before the work that depends on it goes on.

## Pair work
- Team: **Roberto Moullec** and **Victor Gargallo**, each on their own computer with Claude Code. Shared files must work on both machines.
- No machine-specific absolute paths in code or shared docs. Use paths relative to the project root (each work's setup function returns them).
- **Binary files** (`.slx`, `.mlx`, `.mat`) cannot be merged by git: only one person edits a given binary file at a time, and tells the other first. New code goes in `.m` files whenever possible.
- Git: follow the "Git workflow" section below.
- Every entry in `PROJECT_LOG.md` and every row in `AI_use_log.md` names the team member.
- Before starting work, read `PROJECT_LOG.md` (the current stage's section) to see what the other member did.

## Repository
- GitHub: `robertomoullecgomez/SON_MATLAB` (private: it contains course material). Root = this folder.
- `Team Work 1/`, `Team Work 2/`: one folder per team work. `README.md` explains the layout and how to set up a new computer.
- `.gitignore` excludes regenerable, machine-specific files (Simulink `cache/`, `slprj/`, `*.slxc`, `*.mex*`, editor backups). `.gitattributes` marks `.slx`, `.mlx`, `.mat`, `.fig` and other binaries as binary (never diffed or merged).

## Git workflow
Run every command from the repository root (`SON_MATLAB/`).

1. **Start of every session:** `git pull`, then read the current stage's section of `PROJECT_LOG.md` to see what the other member did.
2. **Before editing a shared log** (`PROJECT_LOG.md`, `AI_use_log.md`, `OPEN_QUESTIONS.md`): `git pull` again, so that both members never edit an old version.
3. **Commit** at meaningful points, one logical change per commit, and only with the team member's approval:
   - `git status` first: only the expected files may appear. Never commit `cache/`, temporary files or anything with credentials.
   - Renames with `git mv`, so that the history follows the file.
   - `git add -A` (or the specific files), then `git commit`.
   - Message: first line says what changed (imperative, at most ~72 characters); body lists the changes and how they were verified. Commits made by Claude end with the attribution lines (`Co-Authored-By: Claude ...`).
4. **End of every session:** commit, then `git push`, so the other member can pull it.
5. **If the push is rejected** (the other member pushed first): `git pull`; git merges text files (`.md`, `.m`) automatically; if it reports a conflict, open the file, keep the right content, `git add` it and `git commit`; check that everything still works, then `git push`.
6. **Binary files** (`.slx`, `.mlx`, `.mat`, `.fig`) cannot be merged: avoid conflicts with the binary-file rule in "Pair work".

**Who does what (Roberto's setup, checked 2026-12-01):** Claude in the desktop app can run `git pull` and `git push` itself (both worked on 2026-12-01; on 2026-11-20 it had no GitHub credentials and could not). It pushes only with the team member's approval, like every commit. If a pull or push fails (e.g. no credentials on another machine or setup), the team member runs it in their own terminal (PowerShell or Git Bash: `cd C:\Users\<user>\SON_MATLAB`, then `git pull` / `git push`), and Claude reports at the end of each session whether there are local commits not yet pushed (`git status` shows "ahead N"). Each member checks this on their own machine. Committing needs file-deletion permission on the folder (git deletes its own lock files). Claude's git has no git identity: Claude's commits pass the team member's identity explicitly, `git -c user.name="<name>" -c user.email="<email>" commit ...` (same identity as the member's own commits, see `git log`); the git configuration is never changed.

## Tooling rules (Claude + MATLAB)
- MATLAB MCP calls stop waiting after ~80 s but keep running in MATLAB: for long jobs, save results to a file and poll for it. Never relaunch a job blindly.
- **Verify every file write**: after writing or copying a file into the project, check the on-disk content (byte comparison or `fileread`). A copy tool once silently wrote a stale version (see `Team Work 1/PROJECT_LOG.md`).
- After changing a `.m` file, run `clear <name>; rehash` before calling it from MATLAB.
- `diary` does not capture output when MATLAB is driven through the MCP server: use each work's logging helper (`evalc`-based).
