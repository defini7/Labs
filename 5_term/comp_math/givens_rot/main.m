clc;
clear;

N = 10;
M = 1000;

EIGEN_VALUES_ITERS = 10000;

rng(20);

x_target = rand(N, 1) * M + ones(N) * M;

A = rand(N) * M + ones(N) * M;
A = A + diag(sum(A, 2) * 2);

b = A * x_target;

orig_A = A;

tic;

for n = 1:EIGEN_VALUES_ITERS
    R = A;
    Q = eye(N);

    for x = 1:N
        for y = N:-1:(x+1)
            if abs(R(y, x)) > 0
                [c, s] = givens_params(R(x, x), R(y, x));
    
                for k = x:N
                    ry = R(y, k); rx = R(x, k);
                    R(x, k) = s * ry + c * rx;
                    R(y, k) = c * ry - s * rx;
                end
    
                for k = 1:N
                    qy = Q(k, y); qx = Q(k, x);
                    Q(k, x) = s * qy + c * qx;
                    Q(k, y) = c * qy - s * qx;
                end
    
                R(y, x) = 0;
            end
        end
    end

    A = R * Q;
end

toc

disp("A_n диагональ")
diag(A)

disp("Собственные значения A")
sort(eig(orig_A), "descend")

% проверка на равенство QR и A
%disp("||Q*R - A||_F = " + norm(Q * R - A, 'fro'));

% проверка ортогональности матрицы Q
%disp("||Q'*Q - I||_F = " + norm(Q' * Q - eye(N), 'fro'));

% проверка верхнетреугольности матрицы R
%disp("||tril(R,-1) - 0||_F = " + norm(tril(R, -1), 'fro'));

function [c, s] = givens_params(a, b)
    if b == 0
        c = 1;
        s = 0;
    else
        r = hypot(a, b);
        c = a / r;
        s = b / r;
    end
end