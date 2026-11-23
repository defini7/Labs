clc;
clear;

N = 1000;

rng(20);

x_target = rand(N, 1);

MAX_ITERS = 200000;
EPSILON = 1e-8;

% Полож. опр.: x' * A * x = x' * C' * C * x = (Cx)' * (Cx) = ||Cx||^2 > 0, где x ~= 0
% Симметричность: A' = (C' * C)' = C' * C'' = C' * C = A

C = rand(N);
C = C + diag(sum(C, 2)); % SDD
A = C' * C; % SPD

b = A * x_target;

lambda = real(eig(A));
lambda_min = min(lambda);
lambda_max = max(lambda);

alpha = 2 / (lambda_min + lambda_max);

C = eye(N) - alpha * A;
r = alpha * b;

x_prev = ones(N, 1);

tic;

for i = 1:MAX_ITERS
  x_new = C * x_prev + r;

  if (norm(b - A*x_new) / norm(b) < EPSILON)
    break;
  end

  x_prev = x_new;
end

toc

disp("Итераций выполнено: " + i);
disp("Относительная ошибка: " + norm(x_new - x_target) / norm(x_target));
disp("Абсолютная ошибка: " + norm(x_new - x_target));
