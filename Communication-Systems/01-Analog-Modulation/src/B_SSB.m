clc; clear; close all;

basePath = fileparts(pwd);
dataFile = fullfile(basePath, 'out', 'data', 'sig_A6_proc.mat');
outPath  = fullfile(basePath, 'out', 'B', 'SSB');
saveDataFile = fullfile(basePath, 'out', 'data');
if ~exist(outPath,'dir'), mkdir(outPath); end
tx = struct();
assert(exist(dataFile,'file')==2, "Cannot find: %s", dataFile);
S = load(dataFile);
assert(isfield(S,'proc'), "File does not contain variable 'proc'.");
proc = S.proc;

fc = 12000;
MODE = "USB";   % "USB" or "LSB"
tZoomSec = 0.01;

sigNames = fieldnames(proc);

for k = 1:numel(sigNames)
    name = sigNames{k};
    m  = proc.(name).x;
    Fs = proc.(name).Fs;

    t = (0:size(m,1)-1).'/Fs;

    % analytic signal via FFT mask
    ma = analyticSignalFFT(m);

    if upper(MODE) == "USB"
        s = real(ma .* exp(1j*2*pi*fc*t));
    elseif upper(MODE) == "LSB"
        s = real(conj(ma) .* exp(1j*2*pi*fc*t));
    else
        error('MODE must be "USB" or "LSB".');
    end

    schemeTag = 'SSB';
    b0MatDir = fullfile(basePath, 'out', 'B0', schemeTag, 'mat');
    if ~exist(b0MatDir,'dir'), mkdir(b0MatDir); end

    x = s;
    t = (0:size(m,1)-1).'/Fs;

    save(fullfile(b0MatDir, sprintf('%s_%s_%s_x_clean.mat', name, schemeTag, char(MODE))),'x','Fs','name','m','t');

    tx.(name).x  = s;
    tx.(name).Fs = Fs;
    figTitle = sprintf('%s | SSB-%s | fc=%g Hz', upper(name), MODE, fc);
    fig = plotVertical(m, s, Fs, figTitle, tZoomSec);

    saveas(fig, fullfile(outPath, sprintf('%s_SSB_%s.png', name, MODE)));
    %close(fig);
end

params = struct();
params.scheme = 'SSB';
params.fc = fc;
params.mode = MODE;   % "USB" or "LSB"


save(fullfile(saveDataFile, 'B_SSB_tx.mat'), 'tx', 'params');
disp('[B-SSB] Saved modulated signals to out/data/B_SSB_tx.mat');
% ================= LOCAL FUNCTIONS =================
function xa = analyticSignalFFT(x)
    % x: NxC real
    N = size(x,1);
    X = fft(x, [], 1);

    H = zeros(N,1);
    if mod(N,2)==0
        H(1) = 1;
        H(N/2+1) = 1;
        H(2:N/2) = 2;
    else
        H(1) = 1;
        H(2:(N+1)/2) = 2;
    end

    xa = ifft(X .* H, [], 1);
end

function fig = plotVertical(m, s, Fs, figTitle, tZoomSec)
    fig = figure('Color','w', 'Name', figTitle);
    tl = tiledlayout(fig, 3, 1, 'Padding','compact', 'TileSpacing','compact');

    ax1 = nexttile(tl,1);
    t = (0:size(m,1)-1).'/Fs;
    plot(ax1, t, m, 'LineWidth', 0.7);
    grid(ax1,'on'); xlabel(ax1,'Time (s)'); ylabel(ax1,'m(t)');
    title(ax1,'Message m(t)','Interpreter','none');
    xlim(ax1,[0, min(tZoomSec, t(end))]);

    ax2 = nexttile(tl,2);
    ts = (0:size(s,1)-1).'/Fs;
    plot(ax2, ts, s, 'LineWidth', 0.7);
    grid(ax2,'on'); xlabel(ax2,'Time (s)'); ylabel(ax2,'s(t)');
    title(ax2,'Modulated signal s(t)','Interpreter','none');
    xlim(ax2,[0, min(tZoomSec, ts(end))]);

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
