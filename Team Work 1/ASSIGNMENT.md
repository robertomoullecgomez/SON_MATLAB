# Team Work 1 - Assignment (verbatim)

Source: "Instrucciones work 1.pdf" (SON professor, distributed with the course material), checked against the assignment page on ATENEA ("Work 1 - RL with Matlab").
This is the authoritative text. It is copied verbatim: only line breaks were joined and markdown headings/lists were added; the wording, including its typos, is unchanged. Do not summarise or edit it.

Notes on the sources (2026-11-20):
- The PDF and the ATENEA page have the same wording (checked word by word); ATENEA adds only a title and a block on remote lab access (Terra VDI), which is not part of the assignment and is not copied here (it contains shared credentials).
- **Milestone numbering:** the ATENEA page numbers the milestones 0-6; the PDF numbers them 1-7. We follow ATENEA (0-6), as used in class: M0 = reproduce the baseline ... M6 = presentation. Our own familiarization stage, before M0, is called F.

---

Dear SON students,

You have now completed the MATLAB Reinforcement Learning course and you can all run trainDDPGrobot.mlx. Here is what Team Work 1 actually asks of you.

**Teams.** Two of you, plus your AI. The AI is part of the team, not a secret: its use must be declared (see the last point).

## The objective

Starting from MATLAB's pre-trained agent trained15, develop an agent that is demonstrably better — and prove it with numbers, not with one lucky run.

"Better" means either of these, and the difference must be larger than the 95 % confidence interval:

- a lower mean time to goal, with a success rate no more than 1 point below the baseline; or
- a higher success rate, with a mean time no more than 5 % worse.

For reference, the baseline measured over 1000 simulations is 99.3 % success and 7.24 s mean time, and last year's best team reached 5.58 s at the same success rate (−21.5 %). A −10 % improvement is a good result; −20 % is excellent.

Important: use trained15, not the trained10 that the course script loads by default. They are very different agents and your results will not be comparable otherwise.

## How you must measure

Download TW1_evaluate.m from ATENEA and use it unmodified for every number you report. It fixes the evaluation protocol so that all teams are comparable:

```matlab
S = load('trainedDDPG.mat');
Rbase = TW1_evaluate(S.trained15, 1000, 'Plot', true, 'Label', "baseline");
Rmine = TW1_evaluate(myAgent, 1000, 'Plot', true, 'Label', "team 7 v3");
```

Use a small number of simulations while you explore, but N = 1000 for anything you claim — with N = 20 the confidence interval is ±0.45 s, which is wider than most of the improvements you will be chasing.

Note the penalised mean time that the function also reports: the ordinary mean time only averages the successful episodes, so an agent that crashes on the difficult starting positions looks faster. Think about which number actually tells you what you want to know.

## Changing the robot model

You are allowed to modify whrobot.slx — for example its velocity saturation limit. But that changes the problem rather than improving the agent, so:

1. Your headline result must be measured on the unmodified model.
2. Any change to the model is reported in a separate section, stating exactly which block and which value you changed.
3. In that section you must evaluate the baseline on the modified model too. Comparing your agent on a modified model against the baseline on the original one is not a valid comparison.

## Milestones

We will go through these one per session:

0. Reproduce the baseline: the three outcome percentages, mean time with confidence interval, histogram.
1. Make training affordable: measure your episodes/minute before optimising, optimise, measure again, report the factor. No optimisation counts unless you measured it.
2. Understand the reward function. This one matters more than it looks. Go through rewardfun term by term and explain what each one rewards or penalises, including its sign and its order of magnitude. Do not change anything until you can explain all of it. Then propose one change and write down your prediction before you train.
3. Hyperparameter sweep: one factor at a time, identical training budget for every variant, results in a table.
4. Redesign the reward function. This is where the real improvement comes from.
5. Final long training, final evaluation at N = 1000, comparison against the baseline, and the total training cost declared in episodes and hours.
6. Presentation (10 minutes) plus your files and the AI-use declaration.

## A warning about copying recipes

Last year's team reported a ×40 training speed-up. On my machine, switching to accelerator mode and fast restart gives only ×1.3 — their bottleneck was something else. Measure your own setup before you optimise it.

## AI-use declaration

Mandatory. Every team submits the UPC AI-use declaration (Annex 2) with the final delivery. Work submitted without it will not be evaluated. Keep a short log as you go so that filling it in at the end takes five minutes instead of an hour.

## What earns a good mark

A team that does not beat the baseline but documents clearly what it tried, what it measured and why it failed will score well. A team that reports a big improvement without confidence intervals will not.

---

As commented in class you will have to: Make a presentation to the class including:

1) the code(s) that you have generated
2) the estrategy that you have planned towards the final goal: improve the quality of the agent that you have trained for the Robot enviroment.
3) Compare the performance of your trainned agent and the one provided by Matlab.
4) Comment, evaluate which improvements or drawbacks has your trained agent (or your training method) in comparisson with the Matlab trained agent results obtained (you can use the Reinforcement Learning Designer, or not, as you prefer)

(You can use any format for your presentation. E.g. a) A Live Matlab file with all -code, screenshots of the results, you comments, etc-); b) separate files, one for the code --e.g. *.m file-, and another for the results and comments -PowerPoint or Word-. The format that you prefer.

(And b): Upload it in ATENEA at the corresponding Upload Task)
