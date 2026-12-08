# Improvement proposals after M5 (Roberto)

Draft proposal by Roberto Moullec with Claude, 2026-12-08. **Not decided**: it changes the team
decision that closed M5 (PROJECT_LOG, 2026-12-07), so it needs Victor's agreement before any
training is launched. The numbers below are estimates, not measurements, unless a results file
is cited.

## 1. Where we are
- Final M5 agent (`results/M5/M5_agent_chunk2.mat`, 15 000 episodes, reward time028crash5):
  98.6 %, mean time to goal 6.221 +/- 0.042 s, i.e. **-14.0 %** vs trained15 (7.235 s), objective
  met (`results/M5/M5_evaluate_chunk2_log.txt`).
- Assignment: -10 % is "good", -20 % is "excellent". -20 % means **5.79 s**, 0.43 s below the
  current agent.
- The assignment sets no limit on the number of training episodes; it asks to declare the total
  training cost in episodes and hours (milestone 5). The "same budget as trained15" (15 000
  episodes) is our own rule. The 15 000-episode agent stays the main result ("-14 % at equal
  budget"); anything trained beyond it is reported as an extra, with the extra cost declared.

## 2. How much room is left (rough physical bound)
`TW1_evaluate` measures the time to goal as the simulation time of the last step, on a 0.25 s
grid. The robot accelerates at most at 0.5 m/s^2 (F/m, F <= 1, m = 2) and turns with angular
acceleration at most about 1.28 rad/s^2; it never goes above about 3 m/s, so it already
accelerates close to the maximum.

Rough model (Monte Carlo, 200 000 starts drawn as `randomstart`; script in the appendix): the
robot follows the shortest path from its start to the corridor entrance (0.8, 1.5), then straight
down 3 m to y = -1.5, accelerating from rest at the maximum; forward or reverse allowed; times
rounded up to the 0.25 s grid.

| Assumption | Mean time to goal |
|---|---|
| No time lost turning (not reachable) | **5.61 s** (-22.5 %) |
| Turning half overlapped with accelerating | 6.35 s |
| Turning first, then accelerating | 7.09 s |

Reading: the current agent (6.22 s) is already better than the "half overlapped" case, and 5.79 s
is only 0.18 s above a bound that ignores turning. Last year's 5.58 s is at this bound, so the
model is pessimistic somewhere (or that team did something we do not know). The model is crude
and not validated: it is an order of magnitude, not a result. **Realistic target: 5.95-6.10 s
(-16 % to -18 %); "excellent" is unlikely.**

## 3. Strategies, best to worst
Gains vs the current agent (6.221 s); percentages vs trained15 (7.235 s): % = (t - 7.235) / 7.235.
"Meets the rule" = significantly faster than chunk 2 (CI of the difference) and success >= 98.3 %
(section 6).

| # | Strategy | Why it may work | Likely gain | Likely % | Optimistic | P(meets the rule) | Risk | Cost |
|---|---|---|---|---|---|---|---|---|
| 1 | **More time pressure**: time term -0.35 per step and crash -6.25 (same crash/time ratio as time028crash5), continuing from chunk 2 | The time term is the lever that gave the most speed (time028: -1.1 s vs the reference); scaling the crash term keeps the balance that worked in M4 | -0.15 to -0.25 s | -16 % to -17.5 % | -0.4 s, -19.6 % | about 50 % | Medium: more crashes | 1 night |
| 2 | **Less exploration noise** (std 0.3 -> 0.1), same reward, continuing from chunk 2 | When fine-tuning an agent that already works, the data concentrate near its own trajectories and the critic gets more accurate where it matters. noise01 failed in M3, but that training started from scratch, when exploration is needed | -0.05 to -0.15 s | -14.7 % to -16 % | -0.25 s, -17.5 % | about 50 % | Low | 1 night |
| 3 | **Save the agent every 1000 episodes, select on seed 1, report on seed 0** (always on, with 1, 2 and 4) | The training reward oscillates between windows (chunk 2: -3.3 to -5.8), so the final agent is a random point of that oscillation; selecting on a seed that is not the reported one does not inflate the result | -0.03 to -0.1 s | +0.4 to +1.4 points | - | about 80 % (rarely significant alone) | None | about 6 min per evaluation |
| 4 | **Half the learning rate** (5e-5 -> 2.5e-5), round 2 | Smaller updates reduce the oscillation and help to stay on a good policy | -0.03 to -0.1 s | +0.4 to +1.4 points | - | about 60 % (rarely significant alone) | Low | 1 night |
| 5 | **Combine what works** (1 + 2, with 3) | Gains add partly | -0.25 to -0.35 s | -17.5 % to -19 % | -0.45 s, -20.2 % | about 30 % | Medium | 1 night |
| 6 | Continue unchanged (chunk 3) | Gains shrink: -0.29 s (chunk 1), -0.14 s (chunk 2) | about -0.07 s | -15 % | -0.1 s, -15.4 % | about 50 % | Low | 1 night |
| 7 | Reward for progress towards the goal (potential-based shaping, Ng et al. 1999) | Denser signal at every step | ? | ? | ? | ? | High: new code, terminal-step sign check (Q2) | No time: future work |

Notes:
- Gains do not add: they share the same margin (about 0.6 s between 6.22 s and the bound, much
  of it unavoidable turning time).
- Below about 0.06 s nothing can be shown: the 95 % CI of the difference with chunk 2 is about
  +/- 0.06 s at N = 1000. Strategies 3 and 4 only count inside a combination.
- Strategy 1 changes the reward, so the saved buffer of chunk 2 (rewards computed with the old
  reward) is not used: empty buffer and NumWarmStartSteps = 10000, as M5 chunk 1 (no dip at the
  start). Strategy 2 keeps the reward, so it starts from `results/M5/M5_agent_chunk2_buffer.mat`.
- Strategy 1 is evaluated with its own reward (Q2), after checking the terminal-step sign
  (goal at least 5 - 0.389 = +4.61 > 0; crash at most -6.25 - 0.186 = -6.44 < 0; goal and crash
  in the same step at most 5 - 6.25 - 0.186 = -1.44 < 0, counted as a crash).

**Rejected:**
- Changing the agent sample time (0.25 s): `TW1_evaluate` fixes 120 steps, so with 0.1 s the
  episode limit would become 12 s; it changes the fixed protocol.
- Modifying `whrobot.slx`: does not count for the headline result, and the robot does not reach
  its velocity limit anyway.
- Selecting agents on seed 0: optimistic.

## 4. Plan (two rounds; presentation on Friday 11 December)

**Today, Tuesday 8, before launching anything:**
1. Victor agrees (or not) with this proposal.
2. Training script based on `scripts/M5_train.m`: 5 blocks of 1000 episodes, saving the agent after
   each block (without buffer for evaluation, with buffer at the end); evaluation script for the
   snapshots; `rewardfun.m` for strategy 1 with its sign bounds. Predictions and rules written
   before training.
3. Evaluate chunk 2 on seed 1 (about 7 min), the reference for selection.
4. On Roberto's laptop (R2025b): check that the chunk 2 agent with buffer, saved in R2024b, loads
   (1 min).

**Round 1, Tuesday night (5000 episodes each):**

| | Roberto (R2025b; faster in long trainings) | Victor (R2024b; never failed) |
|---|---|---|
| Strategy | **2**: noise 0.1, same reward, chunk 2 buffer | **1**: time -0.35 / crash -6.25, empty buffer + 10 000 warm-up steps |
| Why this split | No new reward; lower risk on the laptop whose MATLAB hung | New reward and sign check; most reliable laptop |
| Wall-clock (estimate) | 4-6 h | 6-7 h |

**Wednesday 9, morning:** each member evaluates his 5 snapshots on seed 1 and the selected one on
seed 0. If Roberto's MATLAB hangs again, Victor evaluates Roberto's snapshots (0.8 MB each
without buffer).

**Round 2, Wednesday afternoon or night**, decided now:
- Both improve: Victor combines 1 + 2 from his best snapshot; Roberto continues the best of
  strategy 2 with half the learning rate (strategy 4).
- Only 1 improves: Victor continues it; Roberto applies noise 0.1 to Victor's best snapshot.
- Only 2 improves: Roberto continues it with half the learning rate; Victor applies the time
  pressure to Roberto's best snapshot.
- Neither improves: stop; documented as a negative result; all time goes to the presentation.

**Thursday 10, morning:** final evaluations; results frozen at midday; the rest of Thursday is for
the presentation.

## 5. Expected outcome of the whole plan (estimates)
| Final result | Probability |
|---|---|
| At least -16 % | about 55 % |
| At least -18 % | about 20-25 % |
| -20 % ("excellent") | about 5-10 % |
| Nothing improves (stays at -14 %) | about 25 % |

Most likely: about -16 % / -17 %. To be refined with the round 1 results.

## 6. Rules fixed before training
- Each strategy changes one thing with respect to its starting agent.
- Selection on seed 1 only; seed 0 is used only to report.
- Adopted only if significantly faster than chunk 2 (CI of the difference, Q3) **and** success
  >= 98.3 % (the professor's baseline, 99.3 % - 1, stricter than our 97.9 %).
- The 15 000-episode agent stays the main result; any extra agent is reported with its extra
  episodes and hours, the mid-training reward change (strategy 1) and the machine it was trained
  on.
- No control run (continuation without changes) fits in two laptops and two nights: part of any
  gain may come from training longer (about -0.07 s by the chunk trend). Declared.

## 7. Value for the presentation, even without training
The bound of section 2 explains why -20 % is hard (5.79 s vs a rough bound of 5.61 s), and the
ranked strategies with predictions show the method, whatever their outcome.

## 8. Proposal after the professor's clarification on the baseline (2026-12-08, for Victor to decide)
**New information.** The professor said (reported by Roberto on 2026-12-08; date and channel not
recorded) that the comparison is with our own measured baseline (trained15, N = 1000, seed 0:
98.9 %, 7.235 s), so the success limit is **97.9 %**; his 99.3 % / 7.24 s is only an example.
The M5x plan used 98.3 % as a precaution, because this was not known (Q10 had been decided as
97.9 % by the team, not officially).

**Effect on the results so far** (seed 0):

| Agent | Success | Mean time | vs trained15 | >= 97.9 % (ours) | >= 98.3 % |
|---|---|---|---|---|---|
| M4 time028crash5 | 98.2 % | 6.645 s | -8.2 % | yes | no |
| M5 chunk 2 | 98.6 % | 6.221 s | -14.0 % | yes | yes |
| M5x time035crash625 snap5 | 98.0 % | 6.131 s | -15.3 % | yes | no |
| M5x noise01 snap5 | 98.5 % | 6.090 s | -15.8 % | yes | yes |

No result is wrong and no experiment is lost. Only one thing changes: time035crash625 would
meet the rule (significantly faster than chunk 2, 98.0 % >= 97.9 %). It is not better than
noise01, so the final agent stays noise01 snap5, but round 2 would follow the branch "both
improve" instead of "only noise01 improves".

**Proposed changes (Victor decides):**
1. **Q10:** record the professor's answer (resolved: >= 97.9 %). Why: it is an official answer
   now, not only a team decision.
2. **Round 2 branch "both improve"**, already written in the tree before training:
   - Victor, `time035noise01`: his time035crash625 snap5 (with its buffer, same reward) with
     noise 0.3 -> 0.1. Why: it combines the two changes that worked; the buffer can be reused
     (same reward), so no warm-up.
   - Roberto, `noise01lr`: noise01 snap5 (with its buffer) with the learning rate
     5e-5 -> 2.5e-5. Why: same as in the other branch; small expected gain (-0.03 to -0.10 s).
   Why follow the tree and not a new plan: the tree was fixed before training; only the
   threshold changes, and it changes because of outside information, not our results.
3. **Selection on seed 1: keep >= 98.3 %.** Why: it was fixed before round 1, and it leaves a
   margin: in the three agents evaluated on both seeds, seed 0 gives 0.5-0.7 points less
   success (chunk 2 99.3 -> 98.6, noise01 99.0 -> 98.5, time035crash625 98.5 -> 98.0).
4. **Adoption on seed 0: >= 97.9 % and significantly faster than noise01 snap5**
   (6.090 +/- 0.041 s), the current final agent. Why: the tree compares with chunk 2 because it
   was written before any agent was adopted; a round 2 agent must beat the current best.
5. **Scripts:** in `M5x_train.m`, the two runs with their predictions (written before
   training) and the learning-rate option; in `M5x_evaluate.m`, two thresholds (selection
   98.3 %, adoption 97.9 %) and the reference per run (chunk 2 for round 1, noise01 snap5 for
   round 2). Claude can draft them if Victor agrees.
6. **Presentation:** show both readings; noise01 meets both.

If Victor prefers to keep 98.3 %, round 2 stays on the branch "only noise01 improves"
(Roberto: noise01 with half the learning rate; Victor: time pressure on noise01 snap5).

## Appendix: bound script (Python, run 2026-12-07)
```python
# Rough lower bound of the mean time to goal (unicycle, |a| <= 0.5 m/s^2, |alpha| <= 1.28 rad/s^2).
import math, random
random.seed(0); N = 200000
def ceil_grid(t): return math.ceil(t/0.25)*0.25
s0 = s1 = s2 = 0.0
for _ in range(N):
    x0 = random.uniform(2.5, 6); y0 = random.uniform(2.6, 6); th = random.uniform(0, 2*math.pi)
    d = math.hypot(x0-0.8, y0-1.5) + 3.0          # to the corridor entrance, then 3 m down
    t_acc = 2*math.sqrt(d)                        # d = 0.25 t^2 (from rest, a = 0.5)
    ang = math.atan2(1.5-y0, 0.8-x0)
    dphi = abs((th-ang+math.pi) % (2*math.pi) - math.pi); dphi = min(dphi, math.pi-dphi)
    t_turn = 2*math.sqrt(dphi/1.28)               # bang-bang turn from rest
    s0 += ceil_grid(t_acc); s1 += ceil_grid(t_acc + 0.5*t_turn); s2 += ceil_grid(t_acc + t_turn)
print(s0/N, s1/N, s2/N)                           # 5.61, 6.35, 7.09
```
By symmetry the start side (x0 positive or negative) does not matter.
