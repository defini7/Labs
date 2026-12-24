clc;
clear all;
close all;

[T, Y] = ode45(@syst19, [0 1], [3 -3]);

plot(T, Y(:, 1), '*b', T, Y(:, 2), '*r');

hold on;

t = linspace(0, 1, 200);

y1 = (t + 2) .* exp(2 * t) + exp(3 * t);
y2 = -2 * (1 + t) .* exp(2 * t) - exp(3 * t);

plot(t, y1, '-b', t, y2, '-r');

legend('y1 ode45', 'y2 ode45', 'y1 точное', 'y2 точное', 'Location', 'northwest');

grid;
