# M2 - Understanding the reward function

Source: `reinforcementlearning_course_files/rewardfun.mlx` (unchanged).
Measurements: `scripts/M2_reward_terms.m`, log `results/M2/M2_reward_terms_log.txt`
(trained15, 100 episodes with random starts, `rng(0)`).

## The function

    x = state(1)/10;  y = state(2)/10;  omega = state(6);
    r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.14 - 0.001*omega^2 - ...
        - 0.01*sum(action.^2) + 5*madeit - 2*collided;

It is computed at every agent step (0.25 s) with the state reached after the action:
the sum of the terms recomputed this way equals the reward logged by Simulink to within
3e-17 (with the state before the action the difference is 0.017).

## Term by term

| # | Term | What it rewards or penalises | Sign | Value per step | Sum per successful episode (measured) |
|---|---|---|---|---|---|
| 1 | `0.06 exp(-3y)` | Moving down towards the exit | + | 0.010 at the start (y = 6) to 0.094 at the goal (y = -1.5) | +0.97 |
| 2 | `0.05 exp(-8x^2)` | Staying centred on the corridor (\|x\| < 1.4) | + | 0.003 (\|x\| = 6) to 0.050 (x = 0) | +0.92 |
| 3 | `-0.14` | Every step: a time penalty | - | -0.14 | -4.14 |
| 4 | `-0.001 omega^2` | Turning fast | - | 0 to -0.039 (omega = 2 pi) | -0.01 |
| 5 | `- - 0.01 sum(a.^2)` | Large actions. The double minus (line break after `- ...`) makes it **+0.01 sum(a.^2)**: a bonus, while it was presumably meant as an effort penalty | + (should be -) | 0 to +0.02 | +0.27 |
| 6 | `+5 madeit` | Reaching the goal (centre y < -1.5); last step only | + | +5 | +5 |
| 7 | `-2 collided` | Crashing into a shelf; last step only | - | -2 | - (crash episodes) |

## Totals per episode (measured, trained15)

| Outcome | Episodes | Steps | Path terms (1-5) | Terminal | Total |
|---|---|---|---|---|---|
| Goal | 97 | 29.5 | -1.99 | +5 | +3.01 |
| Crash | 3 | 4.0 | -0.29 | -2 | -2.29 |

## Conclusions

1. **The net reward per step is negative almost everywhere.** Terms 1, 2 and 5 add at most
   0.164 against the fixed -0.14; the net is about -0.067 per step in a typical successful
   episode. There is no place where the agent gains by staying.
2. **The time term dominates the path** (-4.14 per successful episode, against +1.9 from
   terms 1 and 2).
3. **Speed is weakly rewarded.** Arriving 1 s earlier (4 steps) gains only about +0.27,
   against +5 for arriving and -2 for crashing: the reward pushes much more towards
   "arrive without crashing" than towards "arrive fast", while our objective is a lower
   mean time to goal.
4. **Crashing is cheaper than running out of time.** An early crash totals about -2.3; a
   timeout would cost about -6 to -12 (120 steps of -0.05 to -0.1; estimate, no timeout was
   observed). An agent that cannot find the exit learns to crash rather than to wander.
5. **The action bonus (sign bug)** is small per episode (+0.27) but per step it is of the
   same order as terms 1 and 2; it may encourage strong (saturated) actions, which trained15
   uses. Fixing the sign could make the robot slower.
6. **The +5 makes the last-step reward positive at the goal**, which is how `TW1_evaluate`
   counts a success. Any change must keep the last-step reward positive at the goal and
   negative at a crash (OPEN_QUESTIONS Q2). Edge case: arriving and crashing in the same step
   gives about +3, counted as a success.
7. **trained15's crashes happen at the very start** (4 steps, 1 s, on average; 3 of 100
   episodes): probably difficult start positions (hypothesis, not checked).

## Proposed change and prediction (written 2026-11-26, before training)

**Change:** fix the sign of the action term: `+0.01 sum(a.^2)` (current bonus) becomes
`-0.01 sum(a.^2)` (effort penalty, as presumably intended). Nothing else changes. The
last-step reward stays positive at the goal (+5, minus at most 0.02) and negative at a crash
(-2 minus a small amount), as required by OPEN_QUESTIONS Q2; this is checked before the first
evaluation.

**Why this change (options considered):**
- Fix the sign (chosen): it corrects the bug found above with a one-character change, and
  its effect is not obvious (correcting the bug could make the robot slower, conclusion 5).
- Larger time penalty (e.g. -0.20 per step): aims directly at speed (conclusion 3), but it
  may increase crashes (conclusion 4) and the value is arbitrary; kept for M4 (reward
  redesign).
- Remove the action term: smallest expected effect.

**Comparison design:**
- Two agents trained from scratch with identical settings except the reward (original
  `rewardfun` vs sign fixed): 5000 episodes each, `rng(0)`, M1 configuration A + B, the
  course agent and training options.
- Budget chosen from the course agents trained with the original reward (`TW1_evaluate`,
  N = 200, seed 1; exploration): trained02 (2000 episodes) 0 % success, trained05 (5000
  episodes) 42 % success. With 2000 episodes neither agent would reach the goal.
- Evaluation: `TW1_evaluate` with N = 1000 for each agent (each with the reward it was
  trained with, Q2), and the action effort (mean sum of a^2 per step) with
  `scripts/M2_reward_terms.m`.
- Limitation: one training per reward. Two training runs that differ only in the random
  seed can give quite different agents, so a small difference cannot be attributed to the
  change.

**Prediction:** fixed sign (effort penalty) vs original reward, both trained from scratch for
5000 episodes with the same seed: mean action effort (sum of a^2 per step) lower; mean time to
goal similar or slightly higher (up to +0.5 s); success rate similar (within +/-15 points,
which a single training per reward cannot separate from training noise).
Reasoning: the penalty costs at most 0.02 per step, less than the net cost of one extra step
(about 0.067), so strong actions still pay when they save time; useless strong actions (for
example over-steering) should disappear.

## Result (2026-11-30)

Measurements: `TW1_evaluate` (unmodified), N = 1000, seed 0, each agent evaluated with the
reward it was trained with (Q2), log `results/M2/M2_evaluate_log.txt`; action effort with
`scripts/M2_reward_terms.m`, N = 1000, `rng(0)`, logs
`results/M2/M2_reward_terms_M2_agent_<variant>_log.txt`.

| Agent (from scratch, 5000 episodes) | Success | Crash | Mean time to goal | Penalised mean | Action effort per step |
|---|---|---|---|---|---|
| Original reward | 98.8 % | 1.2 % | 7.304 +/- 0.061 s | 7.577 s | 0.854 +/- 0.009 |
| Sign fixed | 98.6 % | 1.4 % | 7.646 +/- 0.068 s | 7.959 s | 0.629 +/- 0.010 |
| trained15 (M0, reference) | 98.9 % | 1.1 % | 7.235 +/- 0.063 s | 7.486 s | - |

Action effort: mean over episodes of (sum of a^2 over the episode / number of steps), with
its 95 % CI; maximum 2. Pooled over all steps it is 0.841 and 0.612.

**Prediction check (all three met):**
1. Action effort lower: yes, -0.225 +/- 0.014 per step (-26 %).
2. Mean time to goal similar or up to +0.5 s: yes, +0.34 +/- 0.09 s (95 % CI of the
   difference; the increase is significant).
3. Success rate within +/-15 points: yes, -0.2 points (not significant).

**Interpretation:**
- Fixing the sign does what an effort penalty should: the agent uses about a quarter less
  action, and pays for it with about one more step per successful episode (31.6 against
  30.2 steps). The penalty is small (at most 0.02 per step) but it was enough to change the
  behaviour.
- For our objective (a lower mean time to goal) the fix does not help: the reward with the
  sign bug gives the faster agent.
- The agent trained from scratch with the original reward matches trained15 (+0.07 +/- 0.09 s,
  not significant). The 5000-episode budget was enough, although trained05 (42 % success,
  exploration) suggested otherwise.
- Crashes still happen at the very start (about 3.5 steps on average), as for trained15.

**Limitations:**
- One training per reward, with one seed: part of the +0.34 s may be training noise. Repeating
  each training with other seeds would separate the two, but each training took 7-17 h
  (OPEN_QUESTIONS Q13), so it was not done.
- The effort and the evaluation are measured on different runs (`rng(0)` and seed 0). The
  outcome counts are identical (988/12 and 986/14), which suggests the same start positions,
  but this was not checked.
