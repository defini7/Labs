clc;
clear;

N = 1000;
M = 1000;

rng(20);

A = rand(N) * M;

tic;

R = A;
Q = eye(N);

for k = 1:N
    x = R(k:N, k);

    if norm(x) == 0
        continue;
    end

    e = zeros(length(x), 1);
    e(1) = 1;
    
    alpha = sign(x(1)) * norm(x);

    if x(1) == 0
        alpha = norm(x);
    end

    u = x + alpha * e;
    u = u / norm(u);

    % HR = (I-2uu^T)R = R - 2u((u^T)R)
    R(k:N, :) = R(k:N, :) - 2 * u * (u' * R(k:N, :));

    % QH = Q(I-2uu^T) = Q - 2(Qu)u^T
    Q(:, k:N) = Q(:, k:N) - 2 * (Q(:, k:N) * u) * u';
end

toc

% проверка на равенство QR и A
disp("||Q*R - A||_F = " + norm(Q * R - A, 'fro'));

% проверка ортогональности матрицы Q
disp("||Q'*Q - I||_F = " + norm(Q' * Q - eye(N), 'fro'));

% проверка верхнетреугольности матрицы R
disp("||tril(R,-1) - 0||_F = " + norm(tril(R, -1), 'fro'));