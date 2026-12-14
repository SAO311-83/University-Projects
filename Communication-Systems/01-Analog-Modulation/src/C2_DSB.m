clc; clear; close all;

% ---------------- Project root ----------------
scriptDir   = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);

% ---------------- Load original baseband (reference) ----------------
refFile = fullfile(projectRoot, 'out', 'data', 'sig_A6_proc.mat');
Sref = load(refFile);
if ~isfield(Sref,'proc')
    error("sig_A6_proc.mat must contain variable 'proc'.");
end
proc = Sref.proc;

% ---------------- Load transmitted DSB (from Part B) ----------------
txFile = fullfile(projectRoot, 'out', 'data', 'B_DSB_tx.mat');
Stx = load(txFile);
if ~isfield(Stx,'tx') || ~isfield(Stx,'params')
    error("B_DSB_tx.mat must contain variables 'tx' and 'params'.");
end
tx = Stx.tx;
p  = Stx.params;

% ---------------- Output ----------------
outPath = fullfile(projectRoot, 'out', 'C', 'C2_DSB');
if ~exist(outPath,'dir'), mkdir(outPath); end

audioOut = fullfile(outPath, 'audio');
if ~exist(audioOut,'dir'), mkdir(audioOut); end
% ---------------- Demod parameters ----------------
fc = p.fc;

BWfrac = 0.99;
LPF_margin = 1.20;
L = 401;
tZoomSec = 0.05;
rx = struct();

sigNames = fieldnames(tx);
rows = {};

for k = 1:numel(sigNames)
    name = sigNames{k};

    if ~isfield(proc, name)
        warning("Reference 'proc' has no field '%s'. Skipping.", name);
        continue;
    end

    % received (ideal channel)
    x  = tx.(name).x;
    Fs = tx.(name).Fs;
    y  = x; % C.1 ideal identity channel

    % reference message
    m_ref = proc.(name).x;

    % time vector based on received length
    N = size(y,1);
    t = (0:N-1).'/Fs;

    % ---------------- Coherent demod: mix down ----------------
    r = 2 * y .* cos(2*pi*fc*t);

    % ---------------- FIR LPF design ----------------
    BW99   = estimateBW_oneSided(m_ref(:,1), Fs, BWfrac);
    Fc_lpf = min(0.45*Fs, LPF_margin * BW99);

    [b, D] = designFIR_LPF(Fc_lpf, Fs, L);

    r_f = filter(b, 1, r);
    r_f = compensateDelay(r_f, D);

    % DSB-SC recovered message (up to scaling; with 2*cos mixing it should match)
    m_hat = r_f;

    % ---------------- Align lengths for error computation ----------------
    Nhat = size(m_hat,1);
    m_ref2 = m_ref(1:min(size(m_ref,1), Nhat), :);
    m_hat2 = m_hat(1:size(m_ref2,1), :);

    e = m_hat2 - m_ref2;


    nmse = sum(e(:).^2) / (sum(m_ref2(:).^2) + eps);
    rmse = sqrt(mean(e(:).^2));

    rows(end+1,:) = {name, Fc_lpf, L, nmse, rmse}; %#ok<AGROW>

    rx.(name).x          = m_hat;     % recovered baseband
    rx.(name).Fs         = Fs;
    rx.(name).Fc_lpf_Hz  = Fc_lpf;
    rx.(name).FIR_L      = L;
    rx.(name).nmse       = nmse;
    rx.(name).rmse       = rmse;

    % ---------------- Plots ----------------
    fig = figure('Color','w','Name',sprintf('C2 DSB - %s',name));
    tl = tiledlayout(fig, 4, 1, 'Padding','compact','TileSpacing','compact');

    ax1 = nexttile(tl,1);
    plotTime(ax1, m_ref2, Fs, sprintf('%s | original m(t)', upper(name)), tZoomSec);

    ax2 = nexttile(tl,2);
    plotTime(ax2, m_hat2, Fs, sprintf('Recovered \\hat{m}(t) | fc=%.0f Hz | Fc_{LPF}=%.0f Hz | L=%d', fc, Fc_lpf, L), tZoomSec);

    ax3 = nexttile(tl,3);
    plotSpectrumDB(ax3, m_ref2, Fs, 'Spectrum overlay (dB)');
    hold(ax3,'on');
    plotSpectrumDB(ax3, m_hat2, Fs, '');
    legend(ax3, {'m(t)','mhat(t)'}, 'Location','best');

    ax4 = nexttile(tl,4);
    plotTime(ax4, e, Fs, sprintf('Error e(t) | NMSE=%.3e | RMSE=%.3e', nmse, rmse), tZoomSec);

    title(tl, sprintf('C.2 Coherent DSB-SC Demod | %s', upper(name)), 'Interpreter','none');

    audioRec  = normalizeAudio(m_hat);
    fprintf('[C2-AM] Playing RECOVERED: %s\n', name);
    soundsc(audioRec, Fs);
    pause(size(audioRec,1)/Fs + 0.2);

    audiowrite(fullfile(audioOut, sprintf('%s_AM_orig.wav', name)), normalizeAudio(m_ref2), Fs);
    audiowrite(fullfile(audioOut, sprintf('%s_AM_rec.wav',  name)), normalizeAudio(m_hat),  Fs);

    saveas(fig, fullfile(outPath, sprintf('%s_C2_DSB.png', name)));
    %close(fig);
end

T = cell2table(rows, 'VariableNames', {'Signal','LPF_Cutoff_Hz','FIR_Length','NMSE','RMSE'});
writetable(T, fullfile(outPath, 'C2_DSB_summary.csv'));

params_rx = struct();
params_rx.scheme     = 'AM';
params_rx.fc         = fc;
params_rx.Ac         = Ac;
params_rx.mu         = mu;
params_rx.BWfrac     = BWfrac;
params_rx.LPF_margin = LPF_margin;
params_rx.L          = L;

save(fullfile(projectRoot, 'out', 'data', 'C2_AM_rx.mat'), 'rx', 'params_rx');

disp('[C2-AM] Saved demodulated signals: out/data/C2_AM_rx.mat');
disp('C2 DSB done.');

% ========================= Local functions =========================
function [b, D] = designFIR_LPF(Fc, Fs, L)
    % FIR lowpass using fir1 + Hamming window
    if Fc <= 0
        error('Fc must be positive.');
    end
    Wn = Fc/(Fs/2);
    if Wn >= 1
        error('Normalized cutoff Wn must be < 1. Check Fc/Fs.');
    end
    b = fir1(L-1, Wn, 'low', hamming(L), 'scale');
    D = (L-1)/2; % group delay (samples)
end

function y = compensateDelay(x, D)
    D = round(D);
    if D <= 0, y = x; return; end
    if size(x,1) <= D
        y = zeros(0, size(x,2));
        return;
    end
    y = x(D+1:end, :);
end

function B = estimateBW_oneSided(x, Fs, frac)
    % One-sided bandwidth where cumulative energy reaches 'frac'
    x = x(:);
    N = length(x);
    X = fft(x);
    K = floor(N/2) + 1;     % include DC..Nyquist
    E = abs(X(1:K)).^2;
    f = (0:K-1).' * (Fs/N);

    Ec = cumsum(E);
    idx = find(Ec >= frac * Ec(end), 1, 'first');
    if isempty(idx)
        B = f(end);
    else
        B = f(idx);
    end
end

function plotTime(ax, x, Fs, ttl, tZoomSec)
    N = size(x,1);
    t = (0:N-1).'/Fs;
    Nz = min(N, floor(tZoomSec*Fs)+1);
    plot(ax, t(1:Nz), x(1:Nz,:), 'LineWidth', 0.7);
    grid(ax,'on'); xlabel(ax,'Time (s)'); ylabel(ax,'Amplitude');
    title(ax, ttl, 'Interpreter','none');
end

function plotSpectrumDB(ax, x, Fs, ttl)
    N = size(x,1);
    X = fftshift(fft(x, [], 1), 1);
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);
    plot(ax, f, 20*log10(abs(X)+eps), 'LineWidth', 0.7);
    grid(ax,'on'); xlabel(ax,'Frequency (Hz)'); ylabel(ax,'Magnitude (dB)');
    xlim(ax, [-Fs/2, Fs/2]);
    if ~isempty(ttl), title(ax, ttl, 'Interpreter','none'); end
end

function y = normalizeAudio(x)
    mx = max(abs(x(:))) + eps;
    y = 0.95 * (x / mx);   % Leave headroom to avoid clipping.
end
