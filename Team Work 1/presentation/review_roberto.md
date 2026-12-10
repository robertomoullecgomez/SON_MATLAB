# Review of the presentation (Roberto, 2026-12-10)

Reviewed: `TW1_presentation.pptx` as in commit 3e2187a, all 10 slides and their speaker notes.
Every number was checked against the logs and matches: M0-M5 results (the five M4 rewards,
the three M3 settings), the final agent (median / max, crashes, penalised mean) and slide 9
(ratio 17.9, bounds +4.61 / -6.44, 6 rewards, the scripts). The four items the assignment asks
for are covered, and the notes add up to about 8:15. The file was not edited (binary file:
Victor edits it). Proposed changes, most important first.

## Content (important)
1. **Slide 1 (subtitle and notes).** "Improving MATLAB's DDPG agent trained15" and "start from
   MATLAB's trained agent trained15" suggest that we started from trained15's weights. Our
   agent is trained from scratch; trained15 is the baseline to beat, not a starting point
   (OPEN_QUESTIONS Q1). Proposed subtitle: "Beating MATLAB's DDPG agent trained15 with a
   redesigned reward"; notes: "build, from scratch, an agent that is demonstrably better than
   trained15".
2. **Slide 10, lesson 2.** "settings gave nothing; the reward balance gave -17 %" is not exact.
   The -17 % comes from the reward (M4: -8 %), longer training (15 000 episodes: -14 %) and the
   fine-tuning of M5x, where lower exploration noise, a learning setting, gave -0.131 +/- 0.058 s
   on its own (noise01). Proposed: "the reward gave -8 %, longer training -14 %, fine-tuning
   -17 %". It also gives a better lesson: noise 0.1 hurts when training from scratch (M3:
   +2.15 s) but helps when fine-tuning (M5x: -0.13 s).
3. **Slide 7 (M5x box and notes).** Round 2 shows only the run that worked. Add the run that
   was not adopted, e.g. "Half learning rate: -0.03 +/- 0.06 s, n.s., not adopted
   (noise01lr)", so that the slide is not selective.
4. **Slide 8 (training row).** 25 000 episodes / 34.6 h is the chain of the final agent. The
   assignment asks for the total training cost: add "+10 000 eps, 5.2 h in M5x runs not
   adopted" (35 000 episodes and about 39.8 h in total, plus the launch lost to the Windows
   Update restart). Also add the comparison at equal budget, the fairest one: chunk 2,
   15 000 episodes, -1.014 +/- 0.076 s, -14.0 % (PROJECT_LOG, 2026-12-07).

## Minor
5. **Slide 9 (code box).** The real file first scales the position:
   `x = state(1)/10; y = state(2)/10;`. Without that line, `exp(-3*y)` reads as if y were in
   metres. There is room at the top of the box.
6. **Charts of slides 4, 5 and 7** show a decimal comma (64,5; 98,8%; 7,235) while all the text
   uses a point. PowerPoint takes it from the regional setting of the computer (Spanish), so it
   will look like this on our laptops: type the data labels as text, or accept it.
7. **Slide 7.** The y-axis starts at 5.5 s, which makes the differences between bars look
   larger than they are. Most rigorous: points with +/- CI error bars; otherwise make the cut
   axis visible.
8. **Slides 2 and 8.** "+/- 0.08 s" vs sqrt(0.040^2 + 0.063^2) = 0.075 s (PROJECT_LOG, M5 stage
   summary). Rounding up is conservative, but the numbers should match: "+/- 0.075 s".
9. **Slide 8.** The TW1_evaluate figures are small for the audience, and in the pies the
   "Timeout" / "Crash" labels overlap (TW1_evaluate's own figure, which is not changed).
   Cropping them to the histograms would make them readable.
