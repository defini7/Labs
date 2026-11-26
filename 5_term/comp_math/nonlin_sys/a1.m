clc;
clear;
close all;

EPSILON = 1e-5;
MAX_ITERS = 1000;

y1 = fimplicit(@(x, y) sin(x - 1) + 1 - y, [-2, 4, -1, 3]);
set(y1, 'color', 'b', 'LineWidth', 2);

hold on

y2 = fimplicit(@(x, y) 2*x - sin(y + 1) - 1, [-2, 4, -1, 3]);
set(y2, 'color', 'r', 'LineWidth', 2);

grid on

title('Система 1: sin(x-1)+1=y, 2x-sin(y+1)=1');
xlabel('x');
ylabel('y');

F = @(x,y) sin(x - 1) + 1 - y;
G = @(x,y) 2*x - sin(y + 1) - 1;

f = @(x) sin(x - 1) + 1;
g = @(y) (1 + sin(y + 1)) / 2;

old_sol = [0.0, 0.0];

for i = 1:MAX_ITERS
    new_sol = [g(old_sol(2)), f(old_sol(1))];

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

x_old = 1.0;
y_old = 1.0;

for i = 1:MAX_ITERS
    x_new = x_old + det([-F(x_old,y_old), -1; -G(x_old,y_old), -cos(y_old + 1)]) / det([cos(x_old - 1), -1; 2, -cos(y_old + 1)]);
    y_new = y_old + det([cos(x_old - 1), -F(x_old,y_old); 2, -G(x_old,y_old)]) / det([cos(x_old - 1), -1; 2, -cos(y_old + 1)]);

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