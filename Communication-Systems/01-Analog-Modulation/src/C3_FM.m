clc; clear; close all;

basePath = fileparts(pwd);

% ---------------- Files ----------------
refFile = fullfile(basePath, 'out', 'data', 'sig_A6_proc.mat');
txFile  = fullfile(basePath, 'out', 'data', 'B_FM_tx.mat');
outPath = fullfile(basePath, 'out', 'C', 'C3_FM');
if ~exist(outPath,'dir'), mkdir(outPath); end
audioOut = fullfile(outPath, 'audio');
if ~exist(audioOut,'dir'), mkdir(audioOut); end

% ---------------- Load reference ----------------
assert(exist(refFile,'file')==2, "Cannot find: %s", refFile);
Sref = load(refFile);
assert(isfield(Sref,'proc'), "sig_A6_proc.mat must contain variable 'proc'.");
proc = Sref.proc;

% ---------------- Load FM tx ----------------
assert(exist(txFile,'file')==2, "Cannot find: %s", txFile);
Stx = load(txFile);
assert(isfield(Stx,'tx') && isfield(Stx,'params'), "B_FM_tx.mat must contain 'tx' and 'params'.");
tx = Stx.tx;
p  = Stx.params;

assert(isfield(p,'fc') && isfield(p,'kf'), "params.fc and params.kf must exist in B_FM_tx.mat");
fc = p.fc;
kf = p.kf;

% ---------------- FIR settings ----------------
BWfrac     = 0.99;
LPF_margin = 1.20;
L          = 401;      % FIR taps
tZoomSec   = 0.05;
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
    y  = x;

    % reference message
    m_ref = proc.(name).x;

    N = size(y,1);
    t = (0:N-1).'/Fs;

    % =========================================================
    % 1) Analytic signal z(t) = y(t) + jH{y(t)}  (manual)
    % =========================================================
    z = analyticSignalFFT(y);            % NxC complex

    % =========================================================
    % 2) Instantaneous phase and unwrap
    % =========================================================
    phi = unwrap(angle(z), [], 1);       % NxC

    % =========================================================
    % 3) Differentiate phase (manual finite difference)
    %    dphi/dt ≈ derivative(phi)
    % =========================================================
    dphi_dt = phaseDerivative(phi, Fs);  % NxC

    % =========================================================
    % 4) FM baseband recovery:
    %    dphi/dt = 2*pi*fc + 2*pi*kf*m(t)
    %    => m_hat = (dphi/dt - 2*pi*fc)/(2*pi*kf)
    % =========================================================
    m_hat_raw = (dphi_dt - 2*pi*fc) / (2*pi*kf);

    % remove tiny DC offset (optional, helps metrics)
    N0 = min(N, round(0.02*Fs));         % first 20ms
    m_hat_raw = m_hat_raw - mean(m_hat_raw(1:N0,:), 1);

    % =========================================================
    % 5) FIR low-pass filtering
    % =========================================================
    BW99   = estimateBW_oneSided(m_ref(:,1), Fs, BWfrac);
    Fc_lpf = min(0.45*Fs, LPF_margin*BW99);
    [b, D] = designFIR_LPF(Fc_lpf, Fs, L);

    m_hat_f = filter(b, 1, m_hat_raw);
    m_hat_f = compensateDelay(m_hat_f, D);

    % ---------------- Align lengths ----------------
    Nhat = size(m_hat_f,1);
    m_ref2 = m_ref(1:min(size(m_ref,1), Nhat), :);
    m_hat2 = m_hat_f(1:size(m_ref2,1), :);

    % Optional scaling if you see gain mismatch
    % alpha = (m_ref2(:)'*m_hat2(:)) / (m_hat2(:)'*m_hat2(:) + eps);
    % m_hat2 = alpha*m_hat2;

    e = m_hat2 - m_ref2;
    nmse = sum(e(:).^2) / (sum(m_ref2(:).^2) + eps);
    rmse = sqrt(mean(e(:).^2));

    rows(end+1,:) = {name, fc, kf, Fc_lpf, L, nmse, rmse};

    rx.(name).x    = m_hat2;
    rx.(name).Fs   = Fs;
    rx.(name).nmse = nmse;
    rx.(name).rmse = rmse;

    xw = normalizeAudio(m_hat2);  % prevent clipping
    audiowrite(fullfile(audioOut, sprintf('%s_rec.wav', name)), xw, Fs);

    xorig = normalizeAudio(m_ref2);
    audiowrite(fullfile(audioOut, sprintf('%s_orig.wav', name)), xorig, Fs);

    % ---------------- Plots ----------------
    fig = figure('Color','w','Name',sprintf('C3 FM - %s',name));
    tl = tiledlayout(fig, 4, 1, 'Padding','compact','TileSpacing','compact');

    ax1 = nexttile(tl,1);
    plotTime(ax1, m_ref2, Fs, sprintf('%s | original m(t)', upper(name)), tZoomSec);

    ax2 = nexttile(tl,2);
    plotTime(ax2, m_hat2, Fs, sprintf('Recovered \\hat{m}(t) | FM | fc=%.0f Hz | kf=%.0f | Fc_{LPF}=%.0f Hz | L=%d', ...
        fc, kf, Fc_lpf, L), tZoomSec);

    ax3 = nexttile(tl,3);
    plotSpectrumDB(ax3, m_ref2, Fs, 'Spectrum overlay (dB)');
    hold(ax3,'on');
    plotSpectrumDB(ax3, m_hat2, Fs, '');
    legend(ax3, {'m(t)','mhat(t)'}, 'Location','best');

    ax4 = nexttile(tl,4);
    plotTime(ax4, e, Fs, sprintf('Error e(t) | NMSE=%.3e | RMSE=%.3e', nmse, rmse), tZoomSec);

    title(tl, sprintf('C.3 Nonlinear FM Demod | %s', upper(name)), 'Interpreter','none');
    soundsc(m_hat2(:,1), Fs)
    pause(size(m_hat2,1)/Fs + 0.2);
    saveas(fig, fullfile(outPath, sprintf('%s_C3_FM.png', name)));
    %close(fig);
end

T = cell2table(rows, 'VariableNames', {'Signal','fc_Hz','kf','LPF_Cutoff_Hz','FIR_Length','NMSE','RMSE'});
writetable(T, fullfile(outPath, 'C3_FM_summary.csv'));

params_rx = struct();
params_rx.scheme = 'FM';   % or VSB / PM / FM
params_rx.fc     = fc;      % if available
% Other parameters can include kp, kf, L and Fc_lpf.

save(fullfile(basePath,'out','data','C3_FM_rx.mat'), 'rx', 'params_rx');

disp('C3 FM done.');

% ========================= Local functions =========================
function z = analyticSignalFFT(x)
    % FFT-based analytic signal: z = x + jH{x}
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

    z = ifft(X .* H, [], 1);
end

function dphi_dt = phaseDerivative(phi, Fs)
    % Central difference (manual), keeps same length N
    N = size(phi,1);

    if N < 3
        % fallback
        dphi_dt = [zeros(1,size(phi,2)); diff(phi,1,1)] * Fs;
        return;
    end

    dphi_dt = zeros(size(phi), 'like', phi);

    % forward/backward on edges
    dphi_dt(1,:)   = (phi(2,:)     - phi(1,:))     * Fs;
    dphi_dt(end,:) = (phi(end,:)   - phi(end-1,:)) * Fs;

    % central for interior
    dphi_dt(2:end-1,:) = (phi(3:end,:) - phi(1:end-2,:)) * (Fs/2);
end

function [b, D] = designFIR_LPF(Fc, Fs, L)
    Wn = Fc/(Fs/2);
    if Wn <= 0 || Wn >= 1
        error('Invalid LPF cutoff. Check Fc and Fs.');
    end
    b = fir1(L-1, Wn, 'low', hamming(L), 'scale');
    D = (L-1)/2;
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
    x = x(:);
    N = length(x);
    X = fft(x);
    K = floor(N/2) + 1;
    E = abs(X(1:K)).^2;
    f = (0:K-1).' * (Fs/N);
    Ec = cumsum(E);
    idx = find(Ec >= frac*Ec(end), 1, 'first');
    if isempty(idx), B = f(end); else, B = f(idx); end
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
    % Normalize to -1..1 with headroom
    mx = max(abs(x(:))) + eps;
    y = 0.95 * (x / mx);
end
