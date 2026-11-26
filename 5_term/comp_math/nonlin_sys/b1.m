clc;
clear;
close all;

EPSILON = 1e-5;
MAX_ITERS = 1000;

y1 = fimplicit(@(x, y) tan(x.*y + 0.5) - x.^2, [-1.5, 1.5, -1.5, 1.5]);
set(y1, 'color', 'b', 'LineWidth', 2);

hold on

y2 = fimplicit(@(x, y) x.^2 + y.^2 - 1, [-1.5, 1.5, -1.5, 1.5]);
set(y2, 'color', 'r', 'LineWidth', 2);

grid on

title('Система 2: tg(xy+0.5)=x^2, x^2+y^2=1');
xlabel('x');
ylabel('y');

F = @(x,y) tan(x*y + 0.5) - x^2;
G = @(x,y) x^2 + y^2 - 1;

starts = [0.8 0.6; -0.8 0.6; 0.8 -0.6; -0.8 -0.6];
signs = [1; -1; 1; -1];

for k = 1:size(starts, 1)
    f = @(x) signs(k) * sqrt(max(1 - x^2, 0));
    g = @(x,y) sqrt(max(tan(x*y + 0.5), 0));

    old_sol = starts(k, :);

    for i = 1:MAX_ITERS
        new_x = g(old_sol(1), old_sol(2));
        new_y = f(new_x);
        new_sol = [new_x, new_y];

        if norm(new_sol - old_sol) < EPSILON
            break
        end

        old_sol = new_sol;
    end

    disp('Метод итераций. Решение:');
    disp(new_sol);
    disp('Количество итераций:');
    disp(i);
    disp('Невязка:');
    disp(sqrt(F(new_sol(1), new_sol(2))^2 + G(new_sol(1), new_sol(2))^2));

    x_old = starts(k, 1);
    y_old = starts(k, 2);

    for i = 1:MAX_ITERS
        x_new = x_old + det([-F(x_old,y_old), x_old/(cos(x_old*y_old + 0.5)^2); -G(x_old,y_old), 2*y_old]) / det([y_old/(cos(x_old*y_old + 0.5)^2) - 2*x_old, x_old/(cos(x_old*y_old + 0.5)^2); 2*x_old, 2*y_old]);
        y_new = y_old + det([y_old/(cos(x_old*y_old + 0.5)^2) - 2*x_old, -F(x_old,y_old); 2*x_old, -G(x_old,y_old)]) / det([y_old/(cos(x_old*y_old + 0.5)^2) - 2*x_old, x_old/(cos(x_old*y_old + 0.5)^2); 2*x_old, 2*y_old]);

        if sqrt((x_new - x_old)^2 + (y_new - y_old)^2) < EPSILON
            break
        end

        x_old = x_new;
        y_old = y_new;
    end

    disp('Метод Ньютона. Решение:');
    disp([x_new, y_new]);
    disp('Количество итераций:');
    disp(i);
    disp('Невязка:');
    disp(sqrt(F(x_new, y_new)^2 + G(x_new, y_new)^2));

    plot(x_new, y_new, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 8);
end