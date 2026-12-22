clc;
clear;

N = 1000;
M = 500;

rng(20);

A = rand(N, M) * 1000;
b = rand(N, 1) * 1000;

%R = 300;
%A = randn(N, R) * randn(R, M);
%b = rand(N, 1) * 1000;

tic;

% U -> m,n; S -> n,n; V -> n,n;
[U, S, V] = svd(A, "econ");

% ||Ax-b||^2_2 = ||USV'x-b||^2_2 = ||SV'x-U'b||^2_2 + ||(I-UU')b||^2_2

sv = diag(S);
tol = 1e-10 * max(sv);
r = sum(sv > tol);
sv = sv(1:r);

% c = U'b
c = (U(:, 1:M)' * b);
c = c(1:r);

% Sy = c <-> y_i = c_i / sigma_i, i=1,r, y_k = 0, k=r+1,n
y = c ./ sv;

% y = V'x <-> x = Vy
x = V(:, 1:r) * y;

toc

%disp(U)
%disp(S)
%disp(V)

x_matlab = A \ b;

disp("||Ax - b||_2 = " + norm(A * x - b, 2));
disp("||A*x_matlab - b||_2 = " + norm(A * x_matlab - b));
disp("||(I - UU')b||_2 = " + norm((eye(N) - U(:, 1:r) * U(:, 1:r)') * b));
disp("||x - x_matlab||_2 = " + norm(x - x_matlab));
