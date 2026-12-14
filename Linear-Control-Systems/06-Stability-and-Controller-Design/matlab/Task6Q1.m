clc;
clear;
close all;

s = tf('s');
sys = (24*(1+9.09*s))/((1+9.09*76.73*s)*s*(s+0.6)*(s+2));

subplot(1,2,1); margin(sys); grid on;
subplot(1,2,2); nyqlog(sys);
