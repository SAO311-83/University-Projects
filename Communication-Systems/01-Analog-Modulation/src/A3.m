clc;
clear;
close all;

basePath = fileparts(pwd);
outPath  = fullfile(basePath, 'out/timeanalysis');
loadPath = fullfile(basePath, 'out/data');
if ~exist(outPath, 'dir'), mkdir(outPath); end

R = load(fullfile(loadPath, 'sig_raw.mat'));
S = load(fullfile(loadPath, 'sine_raw.mat'));

raw = R.raw;

sig = struct();
names = fieldnames(raw);
for i = 1:numel(names)
    key = names{i};
    sig.(key).x  = raw.(key).x;
    sig.(key).Fs = raw.(key).Fs;
end
sig.sine.x  = S.m_sin;
sig.sine.Fs = S.Fs;

sigNames = fieldnames(sig);

Tzoom = 0.5;

for k = 1:numel(sigNames)
    name = sigNames{k};
    x  = sig.(name).x;
    Fs = sig.(name).Fs;

    N   = size(x,1);
    nCh = size(x,2);

    t = (0:N-1).'/Fs;

    Nz = min(N, floor(Tzoom*Fs) + 1);

    fig = figure('Color','w','Name',sprintf('%s - A3 time (full+zoom)', name));


    subplot(2,1,1);
    plot(t, x, 'LineWidth', 0.8);
    grid on;
    xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('%s | Time Domain (Full) | Fs=%d Hz', upper(name), Fs), 'Interpreter','none');

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location', 'best');
    end


    subplot(2,1,2);
    plot(t(1:Nz), x(1:Nz,:), 'LineWidth', 0.8);
    grid on;
    xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('%s | Time Domain (First 0.5 s) | Fs=%d Hz', upper(name), Fs), 'Interpreter','none');

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location', 'best');
    end

    saveas(fig, fullfile(outPath, sprintf('%s_A3_time.png', name)));
    % close(fig);
end

disp('A.3 done (RAW). One PNG per signal (full+zoom), channels overlaid.');
