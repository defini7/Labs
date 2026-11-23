clc;
clear;
close all;

% cos(3x) + y = 1.5
% 2x - sin(2y - 0.5) = 2

% x = (2 + sin(2y - 0.5)) / 2
% y = 1.5 - cos(3x)

EPSILON = 1e-5;
MAX_ITERS = 1000;

y1 = fimplicit(@(x, y) cos(3*x) + y - 1.5, [-3, 3, -3, 3]);
set(y1, 'color', 'b', 'LineWidth', 2);

hold on

y2 = fimplicit(@(x, y) 2*x - sin(2*y - 0.5) - 2, [-3, 3, -3, 3]);
set(y2, 'color', 'r', 'LineWidth', 2);

grid on

title('Система 1: cos(3x) + y = 1.5, 2x - sin(2y - 0.5) = 2');
xlabel('x');
ylabel('y');

F = @(x,y) cos(3*x) + y - 1.5;
G = @(x,y) 2*x - sin(2*y - 0.5) - 2;

f = @(x,y) 1 + sin(2*y - 0.5) / 2;
g = @(x,y) 1.5 - cos(3*x);

% Метод итераций

alpha = 0.3;
old_sol = [0.5 0.5];

for i = 1:MAX_ITERS
    new_sol(1) = old_sol(1) + alpha * (f(old_sol(1), old_sol(2)) - old_sol(1));
    new_sol(2) = old_sol(2) + alpha * (g(old_sol(1), old_sol(2)) - old_sol(2));
    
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
x_old = 0.5;
y_old = 0.5;

for i = 1:MAX_ITERS
    x_new = x_old + det([-F(x_old,y_old), 1; -G(x_old,y_old), -2*cos(2*y_old - 0.5)]) / det([-3*sin(3*x_old), 1; 2, -2*cos(2*y_old - 0.5)]);
    y_new = y_old + det([-3*sin(3*x_old), -F(x_old,y_old); 2, -G(x_old,y_old)]) / det([-3*sin(3*x_old), 1; 2, -2*cos(2*y_old - 0.5)]);
    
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