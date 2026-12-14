clc;
clear;
s= tf('s');
sys = ((s+1)*(s+10))/s^2;
nyqlog(sys);
