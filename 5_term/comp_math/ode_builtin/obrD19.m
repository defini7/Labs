clc;
clear all;
close all;

[T, X] = ode45(@D19, [0 1], 1);

plot(T, X, '*r');

hold on;

t = linspace(0,1,200);

plot(t, 2 * exp(t .^ 2) - t .^ 2 - 1, '-b');

legend('ode45', 'точное');

grid;
