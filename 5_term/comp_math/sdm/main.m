clc;
clear;

N = 1000;
M = 500;

rng(20);

x_target = rand(N, 1) * M;

MAX_ITERS = 10000;
EPSILON = 1e-10;

R = rand(N) * M;
A = R' * R;
A = A + diag(sum(A, 2));

b = A * x_target;

x = ones(N, 1);

tic;

for i = 1:MAX_ITERS
    r = b - A * x;

    if (norm(r) / norm(b) < EPSILON)
        break;
    end

    alpha = (r' * r) / (r' * A * r);

    x = x + alpha * r;
end

toc

disp("Итерации = " + i);
disp("||x - x_target||_2 = " + norm(x - x_target));
