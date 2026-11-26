clear; clc; close all;

a = 0;
b = 1;
y0 = 1;
N = 20;
h = (b - a) / N;
x = a:h:b;
n = length(x);

f = @(x, y) 2*x*(x.^2+y);
y_exact = @(x) 2*exp(x.^2)-x.^2-1;

y_euler = zeros(1, n);
y_mod_euler = zeros(1, n);
y_rk4 = zeros(1, n);

y_euler(1) = y0;
y_mod_euler(1) = y0;
y_rk4(1) = y0;

%%%%%
for k = 1:n-1
    y_euler(k+1) = y_euler(k) + h * f(x(k), y_euler(k));
end

%%%%%%
for k = 1:n-1
    y_pred = y_mod_euler(k) + h * f(x(k), y_mod_euler(k));
    y_mod_euler(k+1) = y_mod_euler(k) + (h/2) * (f(x(k), y_mod_euler(k)) + f(x(k+1), y_pred));
end

%%%%%
for k = 1:n-1
    K1 = f(x(k), y_rk4(k));
    K2 = f(x(k) + h/2, y_rk4(k) + h/2 * K1);
    K3 = f(x(k) + h/2, y_rk4(k) + h/2 * K2);
    K4 = f(x(k) + h, y_rk4(k) + h * K3);
    y_rk4(k+1) = y_rk4(k) + (h/6) * (K1 + 2*K2 + 2*K3 + K4);
end

figure;
plot(x, y_exact(x), 'g-', 'LineWidth', 2); hold on;
plot(x, y_euler, 'r--o');
plot(x, y_mod_euler, 'g--s');
plot(x, y_rk4, 'b--^');
grid on;
legend('Точное', 'Эйлер', 'Эйлер-Коши', 'Рунге-Кутты 4', 'Location', 'NorthWest');

abs(y_exact(x(n-1)) - y_euler(n-1))
abs(y_exact(x(n-1)) - y_mod_euler(n-1))
abs(y_exact(x(n-1)) - y_rk4(n-1))