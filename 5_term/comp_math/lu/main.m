clc;
clear;

N = 1000;

rng(20);

x_target = rand(N, 1);

MAX_ITERS = 10000;
EPSILON = 1e-8;

A = rand(N);

b = A * x_target;

LU = A;

% нету смысла каждый раз перемножать матрицы P_i между собой -
% тупо меняем местами элементы в векторе
perm = 1:N;

tic;

for i = 1:N
    % выбираем самый большой элемент в столбце
    [~, p] = max(abs(LU(i:N, i)));

    % (1, ..., N - i + 1) -> (i, ..., N)
    p = p + i - 1;
    
    if p ~= i
        LU([i p], :) = LU([p i], :);
        perm([i p]) = perm([p i]);
    end

    for j = i+1:N
        LU(j, i) = LU(j, i) / LU(i, i); % L
        LU(j, i+1:N) = LU(j, i+1:N) - LU(j, i) * LU(i, i+1:N); % U
    end
end

L = tril(LU, -1) + eye(N);
U = triu(LU);

toc

L(1:10, 1:10)
U(1:10, 1:10)
perm(1:10)

disp("||PA - LU||_F = " + norm(A(perm, :) - L*U, "fro"))

% Ax = b <-> PAx = Pb <-> LUx = Pb <-> Ux = y, Ly = Pb

pb = b(perm); % Pb

% Ly = Pb

y = zeros(N, 1);

tic;

for i = 1:N
    k = 1:i-1;
    y(i) = pb(i) - L(i, k) * y(k);
end

toc

% Ux = y

x = zeros(N, 1);

tic;

for i = N:-1:1
    k = i+1:N;
    x(i) = (y(i) - U(i, k) * x(k)) / U(i, i);
end

toc

disp("||x - x_target|| = " + norm(x - x_target))
disp("||x - x_target|| / ||x_target|| = " + norm(x - x_target) / norm(x_target))