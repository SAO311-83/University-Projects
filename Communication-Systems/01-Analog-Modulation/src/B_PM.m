clc; clear; close all;

basePath = fileparts(pwd);
scriptDir   = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);
saveDataFile = fullfile(basePath, 'out', 'data');

tx = struct();
dataFile = fullfile(projectRoot, 'out', 'data', 'sig_A6_proc.mat');

if exist(dataFile, 'file') ~= 2
    cand = dir(fullfile(projectRoot, 'out', '**', 'sig_A6_proc.mat'));
    if ~isempty(cand)
        dataFile = fullfile(cand(1).folder, cand(1).name);
        fprintf('[INFO] sig_A6_proc.mat found at:\n%s\n', dataFile);
    else
        error("Cannot find sig_A6_proc.mat under projectRoot/out/ ...");
    end
end

S = load(dataFile);
if ~isfield(S,'proc')
    error("Loaded file does not contain variable 'proc'. File: %s", dataFile);
end
proc = S.proc;

outPath = fullfile(projectRoot, 'out', 'B', 'PM');
if ~exist(outPath,'dir'), mkdir(outPath); end


fc = 12000;
Ac = 1.0;
kp = pi/2;
tZoomSec = 0.01;

sigNames = fieldnames(proc);

for k = 1:numel(sigNames)
    name = sigNames{k};
    m  = proc.(name).x;   % NxC (C=1 or 2)
    Fs = proc.(name).Fs;

    N = size(m,1);
    t = (0:N-1).'/Fs;     % Nx1

    % PM: s(t) = Ac*cos(2*pi*fc*t + kp*m(t))
    phi_pm = 2*pi*fc*t + kp*m;   % NxC (implicit expansion)
    s_pm = Ac * cos(phi_pm);

    schemeTag = 'PM';
    b0MatDir = fullfile(basePath, 'out', 'B0', schemeTag, 'mat');
    if ~exist(b0MatDir,'dir'), mkdir(b0MatDir); end

    x = s_pm;
    t = (0:size(m,1)-1).'/Fs;

    save(fullfile(b0MatDir, sprintf('%s_%s_x_clean.mat', name, schemeTag)),'x','Fs','name','m','t');
    tx.(name).x  = s_pm;
    tx.(name).Fs = Fs;
    figTitle = sprintf('%s | PM | fc=%g Hz, kp=%.4f rad/unit', upper(name), fc, kp);
    fig = plotVertical_local(m, s_pm, Fs, figTitle, tZoomSec);

    saveas(fig, fullfile(outPath, sprintf('%s_PM.png', name)));
    %close(fig);
end
params = struct();
params.scheme = 'PM';
params.fc = fc;
params.Ac = Ac;
params.kp = kp;

save(fullfile(saveDataFile, 'B_PM_tx.mat'), 'tx', 'params');
disp('[B-PM] Saved modulated signals: out/data/B_tx/B_PM_tx.mat');

disp('B-PM done. One PNG per signal saved in out/B/PM/');

function fig = plotVertical_local(m, s, Fs, figTitle, tZoomSec)
    if nargin < 5, tZoomSec = 0.01; end

    fig = figure('Color','w', 'Name', figTitle);
    tl = tiledlayout(fig, 3, 1, 'Padding','compact', 'TileSpacing','compact');

    % 1) message
    ax1 = nexttile(tl,1);
    t = (0:size(m,1)-1).'/Fs;
    plot(ax1, t, m, 'LineWidth', 0.7);
    grid(ax1,'on'); xlabel(ax1,'Time (s)'); ylabel(ax1,'m(t)');
    title(ax1,'Message m(t)','Interpreter','none');
    xlim(ax1,[0, min(tZoomSec, t(end))]);

    % 2) PM signal
    ax2 = nexttile(tl,2);
    plot(ax2, t, s, 'LineWidth', 0.7);
    grid(ax2,'on'); xlabel(ax2,'Time (s)'); ylabel(ax2,'s(t)');
    title(ax2,'PM signal s(t)','Interpreter','none');
    xlim(ax2,[0, min(tZoomSec, t(end))]);

    % 3) spectrum of s(t)
    ax3 = nexttile(tl,3);
    plotSpectrumDB_local(ax3, s, Fs, 'Spectrum of s(t) (FFT, two-sided, dB)');

    title(tl, figTitle, 'Interpreter','none');

    % legend if stereo
    if size(m,2) > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:size(m,2), 'UniformOutput', false);
        legend(ax1, lg{:}, 'Location','best');
        legend(ax2, lg{:}, 'Location','best');
        legend(ax3, lg{:}, 'Location','best');
    end
end

function plotSpectrumDB_local(ax, x, Fs, ttl)
    N = size(x,1);
    X = fftshift(fft(x, [], 1), 1);
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);

    mag = abs(X);
    mag = mag ./ (max(mag, [], 1) + eps);
    Pdb = 20*log10(mag + eps);

    plot(ax, f, Pdb, 'LineWidth', 0.7);
    grid(ax,'on');
    xlabel(ax,'Frequency (Hz)');
    ylabel(ax,'|S(f)| (dB, norm)');
    xlim(ax, [-Fs/2, Fs/2]);
    title(ax, ttl, 'Interpreter','none');
end
