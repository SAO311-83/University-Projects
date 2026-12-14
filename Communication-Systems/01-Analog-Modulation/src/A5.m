clc;
clear;
close all;

basePath = fileparts(pwd);
loadPath = fullfile(basePath, 'out/data');
outPath  = fullfile(basePath, 'out/powerspectrum');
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

ENERGY_LEVELS = [0.90, 0.99];

rows = {};

for k = 1:numel(sigNames)
    name = sigNames{k};
    x  = sig.(name).x;
    Fs = sig.(name).Fs;

    N   = size(x,1);
    nCh = size(x,2);

    X  = fft(x, [], 1);
    Xs = fftshift(X, 1);
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);

    P_dB = 20*log10(abs(Xs) + eps);

    df = Fs/N;
    fprintf('[A5] %s: Fs=%d Hz, N=%d, df=%.6f Hz, channels=%d\n', upper(name), Fs, N, df, nCh);


    fig = figure('Color','w','Name',sprintf('%s - A5 power spectrum', name));
    plot(f, P_dB, 'LineWidth', 0.8);
    xlabel('Frequency (Hz)');
    ylabel('P(f) (dB)');
    title(sprintf('%s | Power Spectrum (dB) | Fs=%d Hz', upper(name), Fs), 'Interpreter','none');
    xlim([-Fs/2, Fs/2]);

    if nCh > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:nCh, 'UniformOutput', false);
        legend(lg{:}, 'Location','best');
    end

    saveas(fig, fullfile(outPath, sprintf('%s_A5_power.png', name)));
    % close(fig);

    [~, idxByAbsF] = sort(abs(f), 'ascend');

    for ch = 1:nCh
        E = abs(Xs(:,ch)).^2;

        Etot = sum(E);
        Ecum = cumsum(E(idxByAbsF));

        for lev = ENERGY_LEVELS
            m = find(Ecum >= lev*Etot, 1, 'first');
            f_edge = max(abs(f(idxByAbsF(1:m))));
            BW = 2*f_edge;

            rows(end+1, :) = {name, ch, Fs, N, lev, f_edge, BW};
            fprintf('[A5] %s ch%d | %.0f%% energy: f_edge=%.2f Hz => BW=%.2f Hz\n', ...
                upper(name), ch, lev*100, f_edge, BW);
        end
    end
end

T = cell2table(rows, 'VariableNames', ...
    {'Signal','Channel','Fs_Hz','N','EnergyFraction','f_edge_Hz','BW_Hz'});

save(fullfile(outPath, 'A5_bandwidth_results.mat'), 'T', 'ENERGY_LEVELS');
writetable(T, fullfile(outPath, 'A5_bandwidth_results.csv'));

disp('A.5 done (RAW). One power spectrum plot per signal + BW table saved.');
