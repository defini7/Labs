clc;
clear;

N = 1000;
M = 1000;

rng(20);

x_target = rand(N, 1);

MAX_ITERS = 10000;
EPSILON = 1e-8;

A = rand(N) * M;

b = A * x_target;

tic;
[Q, R] = qr_householder(A, N);
toc

% Ax = b <-> QRx = b <-> Rx = Q'b <-> Rx = c

c = Q' * b;

x = zeros(N, 1);

tic;

for i = N:-1:1
    k = i+1:N;
    x(i) = (c(i) - R(i, k) * x(k)) / R(i, i);
end

toc

disp("||x - x_target|| = " + norm(x - x_target))
disp("||x - x_target|| / ||x_target|| = " + norm(x - x_target) / norm(x_target))

function [Q, R] = qr_householder(A, n)
    R = A;
    Q = eye(n);
    
    for k = 1:n
        x = R(k:n, k);
    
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
        
        R(k:n, :) = R(k:n, :) - 2 * u * (u' * R(k:n, :));
        Q(:, k:n) = Q(:, k:n) - 2 * (Q(:, k:n) * u) * u';
    end
end