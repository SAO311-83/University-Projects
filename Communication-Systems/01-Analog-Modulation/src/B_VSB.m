clc; clear; close all;

basePath = fileparts(pwd);
dataFile = fullfile(basePath, 'out', 'data', 'sig_A6_proc.mat');
outPath  = fullfile(basePath, 'out', 'B', 'VSB');
saveDataFile = fullfile(basePath, 'out', 'data');
if ~exist(outPath,'dir'), mkdir(outPath); end
tx = struct();

assert(exist(dataFile,'file')==2, "Cannot find: %s", dataFile);
S = load(dataFile);
assert(isfield(S,'proc'), "File does not contain variable 'proc'.");
proc = S.proc;

fc = 12000;
fracBW = 0.99;      % bandwidth estimate energy fraction
vestigeRatio = 0.20; % V = 0.2*B (tunable)
tZoomSec = 0.01;

sigNames = fieldnames(proc);

for k = 1:numel(sigNames)
    name = sigNames{k};
    m  = proc.(name).x;
    Fs = proc.(name).Fs;

    t = (0:size(m,1)-1).'/Fs;

    % DSB-SC first
    s_dsb = m .* cos(2*pi*fc*t);

    % Estimate one-sided message BW from channel 1
    B = estimateBW99(m(:,1), Fs, fracBW);
    V = vestigeRatio * B;

    % Apply VSB mask in frequency domain
    N = size(s_dsb,1);
    Sspec = fftshift(fft(s_dsb, [], 1), 1);
    H = vsbMask(N, Fs, fc, B, V);      % Nx1
    s = real(ifft(ifftshift(Sspec .* H, 1), [], 1));


    schemeTag = 'VSB';
    b0MatDir = fullfile(basePath, 'out', 'B0', schemeTag, 'mat');
    if ~exist(b0MatDir,'dir'), mkdir(b0MatDir); end

    x = s;
    t = (0:size(m,1)-1).'/Fs;

    save(fullfile(b0MatDir, sprintf('%s_%s_x_clean.mat', name, schemeTag)),'x','Fs','name','m','t');
    tx.(name).x  = s;
    tx.(name).Fs = Fs;

    tx.(name).B = B;
    tx.(name).V = V;

    figTitle = sprintf('%s | VSB | fc=%g Hz, B%.0f%%=%.0f Hz, V=%.0f Hz', ...
        upper(name), fc, fracBW*100, B, V);
    fig = plotVertical(m, s, Fs, figTitle, tZoomSec);

    saveas(fig, fullfile(outPath, sprintf('%s_VSB.png', name)));
    %close(fig);
end

params = struct();
params.scheme = 'VSB';
params.fc = fc;

save(fullfile(saveDataFile, 'B_VSB_tx.mat'), 'tx', 'params');
disp('[B-VSB] Saved modulated signals: out/data/B_VSB_tx.mat');

% ================= LOCAL FUNCTIONS =================
function B = estimateBW99(x, Fs, frac)
    N = length(x);
    X = fft(x);
    K = floor(N/2)+1;
    E = abs(X(1:K)).^2;
    f = (0:K-1).' * (Fs/N);

    Ec = cumsum(E);
    idx = find(Ec >= frac*Ec(end), 1, 'first');
    B = f(idx);
end

function H = vsbMask(N, Fs, fc, B, V)
    % Two-sided frequency vector (fftshift domain)
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);

    % We pass USB fully: [fc, fc+B]
    % We keep a vestige of LSB near fc with a linear ramp: [fc-V, fc]
    % Mirror to negative frequencies to keep real-valued output behavior.

    Hpos = zeros(N,1);

    for i = 1:N
        fi = f(i);
        if fi >= fc && fi <= (fc + B)
            Hpos(i) = 1;
        elseif fi >= (fc - V) && fi < fc
            Hpos(i) = (fi - (fc - V)) / V; % 0..1 ramp
        else
            Hpos(i) = 0;
        end
    end

    H = Hpos + flipud(Hpos);  % mirror to -fc region
    H = min(H, 1);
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
