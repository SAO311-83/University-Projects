clc;
clear;
close all;

Fs = 48000;
f0 = 400;

t = (0:1/Fs:1).';
m_sin = sin(2*pi*f0*t);

basePath = fileparts(pwd);
outPath  = fullfile(basePath, 'out/data');
if ~exist(outPath, 'dir'), mkdir(outPath); end

save(fullfile(outPath, 'sine_raw.mat'), 'm_sin', 'Fs', 'f0', 't');
fprintf("Saved: %s\n", fullfile(outPath, 'sine_raw.mat'));

soundsc(m_sin, Fs);
pause(length(m_sin)/Fs + 0.3);
