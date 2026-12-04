function r = rewardfun(state,action,madeit,collided)
% Copy of the course rewardfun (reinforcementlearning_course_files/rewardfun.mlx)
% with TWO changes (M4, variant "time028crash5"): time term -0.28 per step instead
% of -0.14 (as "time028") and crash term -5 instead of -2. One change with respect
% to "time028": the crash term (half of "time028crash10"). Everything else as the
% course, including the effort-term sign bug of the original ("- ..." then
% "- 0.01*sum" gives +0.01*sum(action.^2)), written explicitly.
% Used only when rewards/time028crash5 is placed first on the MATLAB path.
%
% Terminal-step sign (OPEN_QUESTIONS Q2), bounds over all states:
%   path terms per step are between -0.28 - 0.039 = -0.319 and
%   0.094 + 0.05 - 0.28 + 0.02 = -0.116, so
%   goal: at least 5 - 0.319 = +4.68 > 0;  crash: at most -5 - 0.116 = -5.12 < 0;
%   goal and crash in the same step: at most 5 - 5 - 0.116 = -0.12 < 0, so it is
%   counted as a crash (as in "crash10"; stricter than the course; declared).

x = state(1)/10;
y = state(2)/10;
omega = state(6);

r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.28 - 0.001*omega^2 ...
    + 0.01*sum(action.^2) + 5*madeit - 5*collided;
