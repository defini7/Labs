clc;
clear;
close all;

% sin(x + y) - 1.2*x = 0.1
% x^2 + y^2 = 1

% x = (0.1 - sin(x+y)) / 1.2
% y = sqrt(1 - x^2)

EPSILON = 1e-5;
MAX_ITERS = 1000;

y1 = fimplicit(@(x, y) sin(x + y) - 1.2*x - 0.1, [-3, 3, -3, 3]);
set(y1, 'color', 'b', 'LineWidth', 2);

hold on

y2 = fimplicit(@(x, y) x.^2 + y.^2 - 1, [-3, 3, -3, 3]);
set(y2, 'color', 'r', 'LineWidth', 2);

grid on

title('Система 1: sin(x + y) - 1.2 * x = 0.1, x^2 + y^2 = 1');
xlabel('x');
ylabel('y');

F = @(x,y) sin(x + y) - 1.2*x - 0.1;
G = @(x,y) x^2 + y^2 - 1;

f = @(x,y) (sin(x + y) - 0.1) / 1.2;
g = @(x) sqrt(1 - x^2);
%g = @(x) -sqrt(1 - x^2);

% Метод итераций

old_sol = [0.4 0.5];

for i = 1:MAX_ITERS
    new_sol = [f(old_sol(1), old_sol(2)), g(old_sol(1))];

    if norm(new_sol - old_sol) < EPSILON
        break
    end

    old_sol = new_sol;
end

disp('Решение:');
disp(new_sol);
disp('Количество итераций:');
disp(i);
disp('Невязка:');
disp(sqrt(F(new_sol(1), new_sol(2))^2 + G(new_sol(1), new_sol(2))^2));

% Метод Ньютона

%x_old = 0.4;
%y_old = 0.5;

x_old = -1000;
y_old = 1000;

for i = 1:MAX_ITERS
    x_new = x_old + det([-F(x_old,y_old), cos(x_old + y_old); -G(x_old,y_old), 2*y_old]) / det([cos(x_old + y_old) - 1.2, cos(x_old + y_old); 2*x_old, 2*y_old]);
    y_new = y_old + det([cos(x_old + y_old) - 1.2, -F(x_old,y_old); 2*x_old, -G(x_old,y_old)]) / det([cos(x_old + y_old) - 1.2, cos(x_old + y_old); 2*x_old, 2*y_old]);

    if sqrt((x_new - x_old)^2 + (y_new - y_old)^2) < EPSILON
        break
    end

    x_old = x_new;
    y_old = y_new;
end

disp('Решение:');
disp([x_new, y_new]);
disp('Количество итераций:');
disp(i);
disp('Невязка:');
disp(sqrt(F(x_new, y_new)^2 + G(x_new, y_new)^2));

plot(x_new, y_new, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 8);