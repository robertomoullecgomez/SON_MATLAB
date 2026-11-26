function r = rewardfun(state,action,madeit,collided)
% Copy of the course rewardfun (reinforcementlearning_course_files/rewardfun.mlx)
% with ONE change (M2): the effort term is a penalty, -0.01*sum(action.^2).
% In the original, the line break after "- ..." followed by "- 0.01*..." makes it +0.01.
% Used only when rewards/sign_fixed is placed first on the MATLAB path.

x = state(1)/10;
y = state(2)/10;
omega = state(6);

r = 0.06*exp(-3*y) + 0.05*exp(-8*x^2) - 0.14 - 0.001*omega^2 ...
    - 0.01*sum(action.^2) + 5*madeit - 2*collided;
    