function r = rewardfun(state,action,madeit,collided)
% Copy of the course rewardfun (reinforcementlearning_course_files/rewardfun.mlx)
% with ONE change (M4, variant "crash10"): the crash term is -10 instead of -2.
% Everything else as the course, including the effort-term sign bug of the original
% ("- ..." then "- 0.01*sum" gives +0.01*sum(action.^2)), written explicitly.
% Used only when rewards/crash10 is placed first on the MATLAB path.
%
% Terminal-step sign (OPEN_QUESTIONS Q2), bounds over all states:
%   path terms per step are between -0.14 - 0.039 = -0.179 and
%   0.094 + 0.05 - 0.14 + 0.02 = +0.024, so
%   goal: at least 5 - 0.179 = +4.82 > 0;  crash: at most -10 + 0.024 = -9.98 < 0;
%   goal and crash in the same step: at most 5 - 10 + 0.024 = -4.98 < 0, so it is
%   counted as a crash (with the course reward it counted as a success, about +3):
%   stricter than the course; declared in the report.

x = state(1)/10;
y = state(2)/10;
omega = state(6);

r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.14 - 0.001*omega^2 ...
    + 0.01*sum(action.^2) + 5*madeit - 10*collided;
