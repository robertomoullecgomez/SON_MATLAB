function r = rewardfun(state,action,madeit,collided)
% Copy of the course rewardfun (reinforcementlearning_course_files/rewardfun.mlx)
% with TWO changes (M5 improvement plan, variant "time035crash625"): time term -0.35
% per step instead of -0.14 and crash term -6.25 instead of -2. One change with respect
% to "time028crash5" (the reward of the final M5 agent): both terms scaled by 1.25, so
% the crash/time ratio that worked in M4 (5/0.28 = 6.25/0.35 = 17.9) is kept and only
% the time pressure grows. Everything else as the course, including the effort-term
% sign bug of the original ("- ..." then "- 0.01*sum" gives +0.01*sum(action.^2)),
% written explicitly.
% Used only when rewards/time035crash625 is placed first on the MATLAB path.
%
% Terminal-step sign (OPEN_QUESTIONS Q2), bounds over all states:
%   path terms per step are between -0.35 - 0.039 = -0.389 and
%   0.094 + 0.05 - 0.35 + 0.02 = -0.186, so
%   goal: at least 5 - 0.389 = +4.61 > 0;  crash: at most -6.25 - 0.186 = -6.44 < 0;
%   goal and crash in the same step: at most 5 - 6.25 - 0.186 = -1.44 < 0, so it is
%   counted as a crash (as in "time028crash5"; declared).

x = state(1)/10;
y = state(2)/10;
omega = state(6);

r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.35 - 0.001*omega^2 ...
    + 0.01*sum(action.^2) + 5*madeit - 6.25*collided;
