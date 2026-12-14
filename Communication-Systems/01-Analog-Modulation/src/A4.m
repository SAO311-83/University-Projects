clc;
clear;
close all;

basePath = fileparts(pwd);
outPath  = fullfile(basePath, 'out/frequencyanalysis');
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

DEFAULT_ZOOM_MIN_HZ = 0;
DEFAULT_ZOOM_MAX_HZ = 2000;

for k = 1:numel(sigNames)
    name = sigNames{k};
    x  = sig.(name).x;
    Fs = sig.(name).Fs;

    N   = size(x,1);
    nCh = size(x,2);

    X = fft(x, [], 1);
    Xs = fftshift(X, 1);

    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);

    magX   = abs(Xs);
    phaseX = angle(Xs);

    df = Fs/N;
    fprintf('[A4] %s: Fs=%d Hz, N=%d, df=%.6f Hz, channels=%d\n', upper(name), Fs, N, df, nCh);

    fig = figure('Color','w','Name',sprintf('%s - A4 (mag+phase)', name));

    % Magnitude
    subplot(2,1,1);
    plot(f, magX, 'LineWidth', 0.8);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('|X(f)|');
    title(sprintf('%s | Magnitude Spectrum | fftshift | Fs=%d Hz', upper(name), Fs), 'Interpreter','none');
    xlim([-Fs/2, Fs/2]);

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location', 'best');
    end

    % Phase
    subplot(2,1,2);
    plot(f, phaseX, 'LineWidth', 0.8);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('arg(X(f)) (rad)');
    title(sprintf('%s | Phase Spectrum | fftshift', upper(name)), 'Interpreter','none');
    xlim([-Fs/2, Fs/2]);

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location', 'best');
    end

    saveas(fig, fullfile(outPath, sprintf('%s_A4_mag_phase.png', name)));
    % close(fig);

    figZ = figure('Color','w','Name',sprintf('%s - A4 magnitude zoom', name));
    plot(f, magX, 'LineWidth', 0.8);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('|X(f)|');
    title(sprintf('%s | Magnitude Spectrum (Zoom) | 0..%.0f Hz', upper(name), DEFAULT_ZOOM_MAX_HZ), 'Interpreter','none');


    xlim([DEFAULT_ZOOM_MIN_HZ, DEFAULT_ZOOM_MAX_HZ]);

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location', 'best');
    end

    saveas(figZ, fullfile(outPath, sprintf('%s_A4_magnitude_zoom_0_to_%.0fHz.png', name, DEFAULT_ZOOM_MAX_HZ)));
    % close(figZ);
end

disp('A.4 done (RAW). One mag+phase figure per signal + one zoomed magnitude figure per signal.');
