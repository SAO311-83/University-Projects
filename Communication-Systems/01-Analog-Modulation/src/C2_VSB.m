clc; clear; close all;

basePath = fileparts(pwd);

% ---------------- Files ----------------
refFile = fullfile(basePath, 'out', 'data', 'sig_A6_proc.mat');
txFile  = fullfile(basePath, 'out', 'data', 'B_VSB_tx.mat');
outPath = fullfile(basePath, 'out', 'C', 'C2_VSB');
if ~exist(outPath,'dir'), mkdir(outPath); end
audioOut = fullfile(outPath, 'audio');
if ~exist(audioOut,'dir'), mkdir(audioOut); end
% ---------------- Load reference ----------------
assert(exist(refFile,'file')==2, "Cannot find: %s", refFile);
Sref = load(refFile);
assert(isfield(Sref,'proc'), "sig_A6_proc.mat must contain variable 'proc'.");
proc = Sref.proc;

% ---------------- Load transmitted VSB ----------------
assert(exist(txFile,'file')==2, "Cannot find: %s", txFile);
Stx = load(txFile);
assert(isfield(Stx,'tx') && isfield(Stx,'params'), "B_VSB_tx.mat must contain 'tx' and 'params'.");
tx = Stx.tx;
p  = Stx.params;

assert(isfield(p,'fc'), "params.fc not found in B_VSB_tx.mat");
fc = p.fc;

% ---------------- Demod / FIR params ----------------
LPF_margin = 1.20;     % Fc_lpf = 1.2*B  (B was BW99 in your TX)
L          = 401;      % FIR taps (odd recommended)
tZoomSec   = 0.01;

% Equalizer control
USE_VSB_EQUALIZER = true;  % set false if you want to see raw VSB demod output
rx = struct();

sigNames = fieldnames(tx);
rows = {};

for k = 1:numel(sigNames)
    name = sigNames{k};

    if ~isfield(proc, name)
        warning("Reference 'proc' has no field '%s'. Skipping.", name);
        continue;
    end

    % Received (ideal channel)
    y  = tx.(name).x;
    Fs = tx.(name).Fs;

    % Reference message
    m_ref = proc.(name).x;

    % VSB shaping parameters (stored by your B_VSB)
    if isfield(tx.(name),'B'), B = tx.(name).B; else, B = NaN; end
    if isfield(tx.(name),'V'), V = tx.(name).V; else, V = NaN; end

    if ~isfinite(B) || B <= 0
        % fallback: estimate from message if not provided
        B = estimateBW_oneSided(m_ref(:,1), Fs, 0.99);
    end
    if ~isfinite(V) || V <= 0
        V = 0.2 * B; % fallback
    end

    % Time vector
    N = size(y,1);
    t = (0:N-1).'/Fs;

    % ---------------- Coherent mixing (downconvert with cosine) ----------------
    r = 2 * y .* cos(2*pi*fc*t);

    % ---------------- FIR LPF (remove HF terms) ----------------
    Fc_lpf = min(0.45*Fs, LPF_margin * B);
    [b, D] = designFIR_LPF(Fc_lpf, Fs, L);

    r_f = filter(b, 1, r);
    r_f = compensateDelay(r_f, D);

    % ---------------- VSB equalization (to compensate vestigial shaping) ----------------
    if USE_VSB_EQUALIZER
        m_hat = equalizeVSB_baseband(r_f, Fs, V);
    else
        % without EQ: baseband gain is frequency-dependent; expect more distortion
        m_hat = r_f;
    end

    % ---------------- Align lengths for error ----------------
    Nhat = size(m_hat,1);
    m_ref2 = m_ref(1:min(size(m_ref,1), Nhat), :);
    m_hat2 = m_hat(1:size(m_ref2,1), :);

    e = m_hat2 - m_ref2;
    nmse = sum(e(:).^2) / (sum(m_ref2(:).^2) + eps);
    rmse = sqrt(mean(e(:).^2));

    rows(end+1,:) = {name, fc, B, V, Fc_lpf, L, USE_VSB_EQUALIZER, nmse, rmse};

    rx.(name).x    = m_hat2;
    rx.(name).Fs   = Fs;
    rx.(name).nmse = nmse;
    rx.(name).rmse = rmse;

    xw = normalizeAudio(m_hat2);  % prevent clipping
    audiowrite(fullfile(audioOut, sprintf('%s_rec.wav', name)), xw, Fs);

    xorig = normalizeAudio(m_ref2);
    audiowrite(fullfile(audioOut, sprintf('%s_orig.wav', name)), xorig, Fs);



    % ---------------- Plots ----------------
    fig = figure('Color','w','Name',sprintf('C2 VSB - %s', name));
    tl = tiledlayout(fig, 4, 1, 'Padding','compact','TileSpacing','compact');

    ax1 = nexttile(tl,1);
    plotTime(ax1, m_ref2, Fs, sprintf('%s | original m(t)', upper(name)), tZoomSec);

    ax2 = nexttile(tl,2);
    plotTime(ax2, m_hat2, Fs, sprintf('Recovered \\hat{m}(t) | fc=%.0f Hz | Fc_{LPF}=%.0f Hz | L=%d | EQ=%d', ...
        fc, Fc_lpf, L, USE_VSB_EQUALIZER), tZoomSec);

    ax3 = nexttile(tl,3);
    plotSpectrumDB(ax3, m_ref2, Fs, 'Spectrum overlay (dB)');
    hold(ax3,'on');
    plotSpectrumDB(ax3, m_hat2, Fs, '');
    legend(ax3, {'m(t)','mhat(t)'}, 'Location','best');

    ax4 = nexttile(tl,4);
    plotTime(ax4, e, Fs, sprintf('Error e(t) | NMSE=%.3e | RMSE=%.3e', nmse, rmse), tZoomSec);

    title(tl, sprintf('C.2 Coherent VSB Demod | %s | B=%.0f Hz | V=%.0f Hz', upper(name), B, V), 'Interpreter','none');
    soundsc(m_hat2(:,1), Fs)
    pause(size(m_hat2,1)/Fs + 0.2);
    saveas(fig, fullfile(outPath, sprintf('%s_C2_VSB.png', name)));
    %close(fig);
end

T = cell2table(rows, 'VariableNames', ...
    {'Signal','fc_Hz','B_Hz','V_Hz','LPF_Cutoff_Hz','FIR_Length','EqualizerUsed','NMSE','RMSE'});
writetable(T, fullfile(outPath, 'C2_VSB_summary.csv'));

params_rx = struct();
params_rx.scheme = 'VSB';   % or VSB / PM / FM
params_rx.fc     = fc;      % if available
% Other parameters can include kp, kf, L and Fc_lpf.

save(fullfile(basePath,'out','data','C3_VSB_rx.mat'), 'rx', 'params_rx');

disp('C2 VSB done.');

% ========================= Local functions =========================
function [b, D] = designFIR_LPF(Fc, Fs, L)
    Wn = Fc/(Fs/2);
    if Wn <= 0 || Wn >= 1
        error('Invalid LPF cutoff. Check Fc and Fs.');
    end
    b = fir1(L-1, Wn, 'low', hamming(L), 'scale');
    D = (L-1)/2; % group delay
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

function m_eq = equalizeVSB_baseband(m_in, Fs, V)

    N = size(m_in,1);
    X = fftshift(fft(m_in, [], 1), 1);
    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);
    af = abs(f);

    G = 0.5 * ones(N,1);          % default for af > V
    idx = (af <= V);
    G(idx) = 1 - af(idx) ./ (2*V); % 0.5..1 over [V..0]

    Heq = 1 ./ (G + eps);          % avoid divide-by-zero (shouldn't happen here)

    Xeq = X .* Heq;                % broadcast over channels
    m_eq = real(ifft(ifftshift(Xeq, 1), [], 1));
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
