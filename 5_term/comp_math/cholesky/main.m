clc;
clear;

N = 1000;

rng(20);

x_target = rand(N, 1);

MAX_ITERS = 10000;
EPSILON = 1e-8;

C = rand(N);
A = C' * C;

b = A * x_target;

L = zeros(N);

tic;

for i = 1:N
    k = 1:i-1;
    L(i, i) = sqrt(A(i, i) - sum(L(i, k) .^ 2));

    for j = i+1:N
        L(j, i) = (A(j, i) - sum(L(i, k) .* L(j, k))) ./ L(i, i);
    end
end

toc

L(1:10, 1:10)

disp("||A - LL'||_F = " + norm(A - L*L', 'fro'))

% Ax = b <-> LL'x=b <-> L'x = y, Ly = b

% Ly = b

y = zeros(N, 1);

tic;

for i = 1:N
    k = 1:i-1;
    y(i) = (b(i) - L(i, k) * y(k)) / L(i, i);
end

toc

% L'x = y

x = zeros(N, 1);

tic;

for i = N:-1:1
    k = i+1:N;
    x(i) = (y(i) - L(k, i)' * x(k)) / L(i, i);
end

toc

disp("||x - x_target|| = " + norm(x - x_target))