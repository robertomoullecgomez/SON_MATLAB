function r = rewardfun(state,action,madeit,collided)
% Copy of the course rewardfun (reinforcementlearning_course_files/rewardfun.mlx)
% with ONE change (M4, variant "time028"): the time term is -0.28 per step instead
% of -0.14. Everything else as the course, including the effort-term sign bug of the
% original ("- ..." then "- 0.01*sum" gives +0.01*sum(action.^2)), written explicitly.
% Used only when rewards/time028 is placed first on the MATLAB path.
%
% Terminal-step sign (OPEN_QUESTIONS Q2), bounds over all states:
%   path terms per step are between -0.28 - 0.039 = -0.319 and
%   0.094 + 0.05 - 0.28 + 0.02 = -0.116, so
%   goal: at least 5 - 0.319 = +4.68 > 0;  crash: at most -2 - 0.116 = -2.12 < 0;
%   goal and crash in the same step: at least 3 - 0.319 = +2.68 (counted as a
%   success, as with the course reward).

x = state(1)/10;
y = state(2)/10;
omega = state(6);

r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.28 - 0.001*omega^2 ...
    + 0.01*sum(action.^2) + 5*madeit - 2*collided;