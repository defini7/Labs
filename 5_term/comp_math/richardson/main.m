clc;
clear;

N = 100;

rng(20);

x_target = rand(N, 1);

MAX_ITERS = 200000;
EPSILON = 1e-8;

C = rand(N);
C = C + diag(sum(C, 2));
A = C' * C;

b = A * x_target;

lambda = real(eig(A));
lambda_min = min(lambda);
lambda_max = max(lambda);

best_alpha = 2 / (lambda_min + lambda_max);

alphas = sort([1.0 0.1 0.01 0.001 0.0001, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9, 1e-10, best_alpha]);
iters = zeros(size(alphas));

for k = 1:numel(alphas)
    alpha = alphas(k);

    M = eye(N) - alpha * A;
    r = alpha * b;

    x_prev = ones(N, 1);
    x_new = x_prev;

    for i = 1:MAX_ITERS
        x_new = M * x_prev + r;

        if (norm(b - A * x_new) / norm(b) < EPSILON)
            break;
        end

        x_prev = x_new;
    end

    iters(k) = i;
end

figure;

loglog(alphas, iters, 'o-', 'LineWidth', 2, 'MarkerSize', 8);

grid on;

xlabel('Коэф.');
ylabel('Итерации');
