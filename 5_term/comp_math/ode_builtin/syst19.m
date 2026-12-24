function dy = syst19(x, y)
    dy = zeros(2, 1);
    dy(1) = 4 * y(1) + y(2) - exp(2 * x);
    dy(2) = y(2) - 2 * y(1);
end
