clc;
clear;
close all;

s = tf('s');
sys = 1/(s*(s+2)*(s+5));
Gcl = (-2.67+1)/s;
g = sys*Gcl/(1+sys*Gcl);
subplot(1,2,1); margin(Gcl*sys); grid on;
subplot(1,2,2); step(g);
