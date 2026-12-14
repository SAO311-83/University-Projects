clc;
clear;
close all;

num = [1];
den = [1, 3, 2];

w = logspace(-1, 2, 1000);

G_Matrix = zeros(size(w));

for i = 1:length(w)
    s = 1 * j * w(i);
    G_Matrix(i) = polyval(num, s) / polyval(den, s);
end

magnitude = abs(G_Matrix);
phase = angle(G_Matrix) * (180 / pi);

figure;

subplot(2, 1, 1);
semilogx(w, 20 * log10(magnitude), 'b', 'LineWidth', 1.5);
grid on;
xlabel('Frequency(log)');
ylabel('Magni');
title('Bode plot - magnitude');

subplot(2, 1, 2);
semilogx(w, phase, 'r', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (rad/s)');
ylabel('Phase (degrees)');
title('Bode plot - phase');
