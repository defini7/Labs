clc;
clear;

N = 1000;
M = 500;

rng(20);

A = rand(N, M) * 1000;
b = rand(N, 1) * 1000;

tic;

% Q -> m,n; R -> n,n
[Q, R] = qr(A, "econ");
%[Q, R] = qr_householder(A);

% ||Ax - b||^2_2 = ||QRx - b||^2 = ||QRx - QQ'b + QQ'b - b||^2 =
% = ||Q(Rx - Q'b) - (I - QQ')b||^2 = ||Q(Rx-Q'b)||^2 + ||(I-QQ')b||^2 =
% = ||Rx-Q'b||^2_2 + ||(I-QQ')b||^2_2

% ||Q(Rx-Q'b)||^2_2 = (Q(Rx-Q'b)'(Q(Rx-Q'b)=(Rx-Q'b)'(Q'Q)(Rx-Q'b) = 
% = ||Rx-Q'b||^2_2

% если rank(A) < min(N, M) = M, то есть будет дефицит ранга,
% то R вырождена (это следует из того, что ортогональное преобразование не
% меняет ранг матрицы, то есть rank(A) = rank(QR) = rank(R), и тогда
% rank(R) = rank(A) < M, то есть матрица R вырождена)
c = Q' * b;

x = zeros(M, 1);

for i = M:-1:1
    k = i+1:M;
    x(i) = (c(i) - R(i, k) * x(k)) / R(i, i);
end

toc

x_matlab = A \ b;

disp("||Ax - b||_2 = " + norm(A * x - b, 2));
disp("||A*x_matlab - b||_2 = " + norm(A * x_matlab - b));
disp("||(I - QQ')b||_2 = " + norm((eye(N) - Q * Q') * b));
disp("||x - x_matlab||_2 = " + norm(x - x_matlab));

%{
% dim(A) = [n, m] (n >= m), dim(Q) = [n, m], dim(R) = [m, m]
function [Q, R] = qr_householder(A)
    [n, m] = size(A);

    R = A;
    U = zeros(n, m);

    for k = 1:m
        x = R(k:n, k);
        nx = norm(x);

        if nx == 0
            continue;
        end

        s = sign(x(1));

        if s == 0
            s = 1;
        end

        u = x;
        u(1) = u(1) + s * nx;
        u = u / norm(u);

        % HR = (I-2uu^T)R = R - 2u((u^T)R)
        R(k:n, k:m) = R(k:n, k:m) - 2 * u * (u' * R(k:n, k:m));
        U(k:n, k) = u;
    end

    % собираем Q позже, а не сразу в цикле выше, чтоб получить не
    % квадратную, а прямоугольную
    Q = eye(n, m);

    % QH = Q(I-2uu^T) = Q - 2(Qu)u^T
    for k = m:-1:1
        u = U(k:n, k);
        Q(k:n, :) = Q(k:n, :) - 2 * u * (u' * Q(k:n, :));
    end

    R = triu(R(1:m, 1:m));
end
%}