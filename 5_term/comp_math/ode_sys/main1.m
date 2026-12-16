clear; clc; close all;

a = 0;
b = 3;
y0 = [3; -3];
N = 30;
h = (b - a) / N;
x = a:h:b;
n = length(x);

f = @(x, y) [4*y(1) + y(2) - exp(2*x); y(2) - 2*y(1)];

y_exact = @(x) [(x+2).*exp(2*x) + exp(3*x); -2*(1+x).*exp(2*x) - exp(3*x)];

y_ex = y_exact(x);

y_euler = zeros(2, n);
y_mod_euler = zeros(2, n);
y_rk4 = zeros(2, n);

y_euler(:,1) = y0;
y_mod_euler(:,1) = y0;
y_rk4(:,1) = y0;

tol = 1e-12;
maxit = 50;

for k = 1:n-1
    y_old = y_euler(:,k);
    xk1 = x(k+1);
    y = y_old;

    for it = 1:maxit
        G = y - y_old - h * f(xk1, y);

        if norm(G) < tol
            break;
        end

        J = eye(2);
        eps_j = 1e-8;
        for j = 1:2
            yj = y;  yj(j) = yj(j) + eps_j;
            dfj = (f(xk1, yj) - f(xk1, y)) / eps_j; % df/dy_j
            J(:,j) = J(:,j) - h * dfj; % столбец J
        end

        % y = y - J^{-1} * G
        y = y - J \ G;
    end

    y_euler(:, k+1) = y;
end

% 2 порядок
for k = 1:n-1
    y_pred = y_mod_euler(:,k) + h * f(x(k), y_mod_euler(:,k));
    y_mod_euler(:,k+1) = y_mod_euler(:,k) + (h/2) * (f(x(k), y_mod_euler(:,k)) + f(x(k+1), y_pred));
end

% 4 порядок
for k = 1:n-1
    K1 = f(x(k), y_rk4(:,k));
    K2 = f(x(k) + h/2, y_rk4(:,k) + h/2 * K1);
    K3 = f(x(k) + h/2, y_rk4(:,k) + h/2 * K2);
    K4 = f(x(k) + h, y_rk4(:,k) + h * K3);
    y_rk4(:,k+1) = y_rk4(:,k) + (h/6) * (K1 + 2*K2 + 2*K3 + K4);
end

figure;
plot(x, y_ex(1,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_euler(1,:), 'r--o');
plot(x, y_mod_euler(1,:), 'm--s');
plot(x, y_rk4(1,:), 'b--^');
grid on;
title('y_1(x): сравнение всех методов');
legend('Точное', '1 порядок', '2 порядок', '4 порядок', 'Location', 'NorthWest');

figure;
plot(x, y_ex(2,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_euler(2,:), 'r--o');
plot(x, y_mod_euler(2,:), 'm--s');
plot(x, y_rk4(2,:), 'b--^');
grid on;
title('y_2(x): сравнение всех методов');
legend('Точное', '1 порядок', '2 порядок', '4 порядок', 'Location', 'NorthWest');

figure;
subplot(2,2,1);
plot(x, y_ex(1,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_euler(1,:), 'r--o');
grid on; title('y_1: Точное и 1 порядок');
legend('Точное', '1 порядок', 'Location', 'NorthWest');

subplot(2,2,2);
plot(x, y_ex(1,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_mod_euler(1,:), 'm--s');
grid on; title('y_1: Точное и 2 порядок');
legend('Точное', '2 порядок', 'Location', 'NorthWest');

subplot(2,2,3);
plot(x, y_ex(1,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_rk4(1,:), 'b--^');
grid on; title('y_1: Точное и 4 порядок');
legend('Точное', '4 порядок', 'Location', 'NorthWest');

subplot(2,2,4);
plot(x, y_ex(1,:), 'g-', 'LineWidth', 2);
grid on; title('y_1: Точное решение');
legend('Точное', 'Location', 'NorthWest');

figure;
subplot(2,2,1);
plot(x, y_ex(2,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_euler(2,:), 'r--o');
grid on; title('y_2: Точное и 1 порядок');
legend('Точное', '1 порядок', 'Location', 'NorthWest');

subplot(2,2,2);
plot(x, y_ex(2,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_mod_euler(2,:), 'm--s');
grid on; title('y_2: Точное и 2 порядок');
legend('Точное', '2 порядок', 'Location', 'NorthWest');

subplot(2,2,3);
plot(x, y_ex(2,:), 'g-', 'LineWidth', 2); hold on;
plot(x, y_rk4(2,:), 'b--^');
grid on; title('y_2: Точное и 4 порядок');
legend('Точное', '4 порядок', 'Location', 'NorthWest');

subplot(2,2,4);
plot(x, y_ex(2,:), 'g-', 'LineWidth', 2);
grid on; title('y_2: Точное решение');
legend('Точное', 'Location', 'NorthWest');

y_ex_n = y_ex(:,n-1);
abs(y_ex_n - y_euler(:,n-1))
abs(y_ex_n - y_mod_euler(:,n-1))
abs(y_ex_n - y_rk4(:,n-1))
