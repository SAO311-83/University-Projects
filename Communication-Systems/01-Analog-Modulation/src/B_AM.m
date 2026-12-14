clc; clear; close all;

% ---------- Paths ----------
basePath = fileparts(pwd);
dataFile = fullfile(basePath, 'out', 'data', 'sig_A6_proc.mat');
outPath  = fullfile(basePath, 'out', 'B', 'AM');
saveDataFile = fullfile(basePath, 'out', 'data');
if ~exist(outPath,'dir'), mkdir(outPath); end

tx = struct();

assert(exist(dataFile,'file')==2, "Cannot find: %s", dataFile);
S = load(dataFile);
assert(isfield(S,'proc'), "File does not contain variable 'proc'.");
proc = S.proc;

% ---------- Parameters ----------
fc = 12000;     % carrier frequency (Hz)
Ac = 1.0;       % carrier amplitude
mu = 0.7;       % modulation index (keep <=1 to avoid over-modulation)
tZoomSec = 0.01;

sigNames = fieldnames(proc);

for k = 1:numel(sigNames)
    name = sigNames{k};
    m  = proc.(name).x;
    Fs = proc.(name).Fs;

    t = (0:size(m,1)-1).'/Fs;
    s = Ac * (1 + mu*m) .* cos(2*pi*fc*t);


    schemeTag = 'AM';
    b0MatDir = fullfile(basePath, 'out', 'B0', schemeTag, 'mat');
    if ~exist(b0MatDir,'dir'), mkdir(b0MatDir); end

    x = s;
    t = (0:size(m,1)-1).'/Fs;
    params = struct();
    params.scheme = schemeTag;
    params.Ac = Ac;
    params.fc = fc;
    params.mu = mu;

    save(fullfile(b0MatDir, sprintf('%s_%s_x_clean.mat', name, schemeTag)),'x','Fs','params','name','m','t');

    tx.(name).x  = s;
    tx.(name).Fs = Fs;
    figTitle = sprintf('%s | AM | fc=%g Hz, mu=%g', upper(name), fc, mu);
    fig = plotVertical(m, s, Fs, figTitle, tZoomSec);

    saveas(fig, fullfile(outPath, sprintf('%s_AM.png', name)));
    close(fig);
end

params = struct();
params.scheme = 'AM';
params.fc = fc;
params.Ac = Ac;
params.mu = mu;

save(fullfile(saveDataFile, 'B_AM_tx.mat'), 'tx', 'params');
disp('[B-AM] Saved modulated signals to out/data/B_AM_tx.mat');


% ================= LOCAL FUNCTIONS =================
function fig = plotVertical(m, s, Fs, figTitle, tZoomSec)
    if nargin < 5, tZoomSec = 0.01; end
    fig = figure('Color','w', 'Name', figTitle);
    tl = tiledlayout(fig, 3, 1, 'Padding','compact', 'TileSpacing','compact');

    % (1) message
    ax1 = nexttile(tl,1);
    t = (0:size(m,1)-1).'/Fs;
    plot(ax1, t, m, 'LineWidth', 0.7);
    grid(ax1,'on'); xlabel(ax1,'Time (s)'); ylabel(ax1,'m(t)');
    title(ax1,'Message m(t)','Interpreter','none');
    xlim(ax1,[0, min(tZoomSec, t(end))]);

    % (2) modulated
    ax2 = nexttile(tl,2);
    ts = (0:size(s,1)-1).'/Fs;
    plot(ax2, ts, s, 'LineWidth', 0.7);
    grid(ax2,'on'); xlabel(ax2,'Time (s)'); ylabel(ax2,'s(t)');
    title(ax2,'Modulated signal s(t)','Interpreter','none');
    xlim(ax2,[0, min(tZoomSec, ts(end))]);

    % (3) spectrum
    ax3 = nexttile(tl,3);
    plotSpectrumDB(ax3, s, Fs, 'Spectrum of s(t) (FFT, two-sided, dB)');

    title(tl, figTitle, 'Interpreter','none');

    if size(m,2) > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:size(m,2), 'UniformOutput', false);
        legend(ax1, lg{:}, 'Location','best');
        legend(ax2, lg{:}, 'Location','best');
        legend(ax3, lg{:}, 'Location','best');
    end
end

function plotSpectrumDB(ax, x, Fs, ttl)
    N = size(x,1);
    X = fftshift(fft(x, [], 1), 1);
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);

    % dB magnitude (normalize per channel for nicer display)
    mag = abs(X);
    mag = mag ./ max(mag, [], 1);
    Pdb = 20*log10(mag + eps);

    plot(ax, f, Pdb, 'LineWidth', 0.7);
    grid(ax,'on');
    xlabel(ax,'Frequency (Hz)');
    ylabel(ax,'|S(f)| (dB, norm)');
    xlim(ax, [-Fs/2, Fs/2]);
    title(ax, ttl, 'Interpreter','none');
end
