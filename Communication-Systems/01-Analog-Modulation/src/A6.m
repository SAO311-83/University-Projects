clc;
clear;
close all;

% ===================== Paths =====================
basePath = fileparts(pwd);
loadPath = fullfile(basePath, 'out/data');
outPath  = fullfile(basePath, 'out/A6');
if ~exist(outPath, 'dir'), mkdir(outPath); end

% ===================== Load RAW =====================
R = load(fullfile(loadPath, 'sig_raw.mat'));
S = load(fullfile(loadPath, 'sine_raw.mat'));
raw = R.raw;

sig = struct();
names = fieldnames(raw);
for i = 1:numel(names)
    key = names{i};
    sig.(key).x  = raw.(key).x;     % NxC (RAW)
    sig.(key).Fs = raw.(key).Fs;
end
sig.sine.x  = S.m_sin;              % Nx1
sig.sine.Fs = S.Fs;

sigNames = fieldnames(sig);

% ===================== A.6 settings =====================
Fs_target = 48000;

DO_ALIASING_EXPERIMENTS = true;
Fs_down = 8000;                  % aggressive downsample to show aliasing
n_list  = [2 4 6 10 20];          % resample(...,n): smaller n => weaker FIR => more aliasing

DO_FIR_VS_IIR = true;

% ===================== Output =====================
proc = struct();                  % resampled + normalized
rows = {};

for k = 1:numel(sigNames)
    name = sigNames{k};
    x0  = sig.(name).x;          % NxC
    Fs0 = sig.(name).Fs;

    % ---------- 1) Resample to Fs_target ----------
    [p, q] = rat(Fs_target / Fs0, 1e-12);
    x1 = resample(x0, p, q);
    Fs1 = Fs0 * p / q;

    % ---------- 2) Normalize amplitude ----------
    mx = max(abs(x1), [], 'all');
    if mx > 0
        x2 = x1 / mx;
    else
        x2 = x1;
    end

    proc.(name).x  = x2;
    proc.(name).Fs = Fs1;
    proc.(name).p  = p;
    proc.(name).q  = q;

    rows(end+1,:) = {name, Fs0, Fs1, p, q, size(x0,2), mx}; %#ok<AGROW>

    fprintf('[A6] %s: Fs0=%g -> Fs1=%g (p/q=%d/%d), channels=%d, preNormMaxAbs=%g\n', ...
        upper(name), Fs0, Fs1, p, q, size(x0,2), mx);

    % ---------- quick time check plot ----------
    figT = figure('Color','w','Name',sprintf('%s - A6 time check', name));
    t0 = (0:size(x0,1)-1)/Fs0;
    t2 = (0:size(x2,1)-1)/Fs1;

    subplot(2,1,1);
    plot(t0, x0, 'LineWidth', 0.7);
    grid on; xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('%s RAW | Fs=%g Hz', upper(name), Fs0), 'Interpreter','none');
    xlim([0, min(0.5, t0(end))]);

    subplot(2,1,2);
    plot(t2, x2, 'LineWidth', 0.7);
    grid on; xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('%s Resampled+Normalized | Fs=%g Hz', upper(name), Fs1), 'Interpreter','none');
    xlim([0, min(0.5, t2(end))]);

    saveas(figT, fullfile(outPath, sprintf('%s_A6_time_raw_vs_proc.png', name)));
    % close(figT);

    % ===================== Aliasing experiments =====================
    if DO_ALIASING_EXPERIMENTS
        x48  = x2;
        Fs48 = Fs1;

        [p2, q2] = rat(Fs_down / Fs48, 1e-12);

        figA = figure('Color','w','Name',sprintf('%s - A6 aliasing experiment', name));
        tiledlayout(numel(n_list)+1, 1, 'Padding','compact','TileSpacing','compact');

        ax = nexttile;
        plot_spectrum_db_two_sided(ax, x48, Fs48);
        title(ax, sprintf('%s | Spectrum @ %.0f Hz (baseline)', upper(name), Fs48), 'Interpreter','none');

        for ii = 1:numel(n_list)
            n = n_list(ii);

            y = resample(x48, p2, q2, n);

            ax = nexttile;
            plot_spectrum_db_two_sided(ax, y, Fs_down);
            title(ax, sprintf('Down to %.0f Hz with resample(..., n=%d)', Fs_down, n), 'Interpreter','none');
        end

        saveas(figA, fullfile(outPath, sprintf('%s_A6_aliasing_resample_n_sweep.png', name)));
        % close(figA);
    end

    % ===================== FIR vs IIR experiment =====================
    if DO_FIR_VS_IIR
        x48  = x2;
        Fs48 = Fs1;

        % Prefer integer downsample factor for a clean demo
        D = round(Fs48 / Fs_down);
        FsD = Fs48 / D;

        if abs(FsD - Fs_down) > 1e-6
            fprintf('[A6] %s: FIR/IIR demo skipped (Fs48/Fs_down not integer).\n', upper(name));
        else
            % --- Anti-alias cutoff: keep margin below new Nyquist ---
            % New Nyquist after downsample = FsD/2, choose Fc a bit below it
            Fc = 0.45*(FsD/2);              % Hz
            Wn = Fc / (Fs48/2);             % normalized (0..1) for filter design

            % FIR: linear-phase lowpass
            Nfir = 128;                     % order (taps=Nfir+1)
            b_fir = fir1(Nfir, Wn, 'low', hamming(Nfir+1));
            a_fir = 1;

            % IIR: Butterworth lowpass
            Niir = 8;
            [b_iir, a_iir] = butter(Niir, Wn, 'low');

            % Filter (zero-phase for fair comparison) then downsample
            x_fir = filtfilt(b_fir, a_fir, x48);
            x_iir = filtfilt(b_iir, a_iir, x48);

            y_fir = x_fir(1:D:end, :);
            y_iir = x_iir(1:D:end, :);

            % ---------- Plot: filter responses + spectra ----------
            figF = figure('Color','w','Name',sprintf('%s - A6 FIR vs IIR', name));
            tiledlayout(3,2,'Padding','compact','TileSpacing','compact');

            % FIR magnitude response (manual plotting; avoids freqz internal plotter)
            ax1 = nexttile;
            plot_freq_response_mag_db(ax1, b_fir, a_fir, Fs48, 4096);
            xline(ax1, Fc, '--k', 'Fc', 'LabelVerticalAlignment','bottom');
            title(ax1, sprintf('FIR LPF (order=%d, taps=%d)', Nfir, Nfir+1), 'Interpreter','none');

            % IIR magnitude response (manual plotting)
            ax2 = nexttile;
            plot_freq_response_mag_db(ax2, b_iir, a_iir, Fs48, 4096);
            xline(ax2, Fc, '--k', 'Fc', 'LabelVerticalAlignment','bottom');
            title(ax2, sprintf('IIR Butter LPF (order=%d)', Niir), 'Interpreter','none');

            % Before downsample spectrum (48k)
            ax3 = nexttile([1 2]);
            plot_spectrum_db_two_sided(ax3, x48, Fs48);
            title(ax3, sprintf('%s | Spectrum before downsample (Fs=%.0f)', upper(name), Fs48), 'Interpreter','none');

            % After FIR + downsample
            ax4 = nexttile;
            plot_spectrum_db_two_sided(ax4, y_fir, FsD);
            title(ax4, sprintf('After FIR + downsample (Fs=%.0f, D=%d)', FsD, D), 'Interpreter','none');

            % After IIR + downsample
            ax5 = nexttile;
            plot_spectrum_db_two_sided(ax5, y_iir, FsD);
            title(ax5, sprintf('After IIR + downsample (Fs=%.0f, D=%d)', FsD, D), 'Interpreter','none');

            saveas(figF, fullfile(outPath, sprintf('%s_A6_FIR_vs_IIR.png', name)));
            % close(figF);
        end
    end
end

% ===================== Save preprocessed =====================
save(fullfile(loadPath, 'sig_A6_proc.mat'), 'proc', 'Fs_target');

T = cell2table(rows, 'VariableNames', ...
    {'Signal','Fs_original','Fs_resampled','p','q','NumChannels','PreNormMaxAbs'});
writetable(T, fullfile(outPath, 'A6_resample_summary.csv'));

disp('A.6 done: resampled to 48k + normalized. Outputs saved.');

% =====================================================================
% Local helpers (MATLAB allows local functions in scripts)
% =====================================================================

function plot_spectrum_db_two_sided(ax, x, Fs)
    N = size(x,1);
    X  = fft(x, [], 1);
    Xs = fftshift(X, 1);

    f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);
    P = 20*log10(abs(Xs) + eps);

    plot(ax, f, P, 'LineWidth', 0.7);
    grid(ax, 'on');
    xlabel(ax, 'Frequency (Hz)');
    ylabel(ax, '20log10(|X(f)|+eps) (dB)');
    xlim(ax, [-Fs/2, Fs/2]);

    if size(x,2) > 1
        lg = arrayfun(@(c) sprintf('ch%d', c), 1:size(x,2), 'UniformOutput', false);
        legend(ax, lg{:}, 'Location','best');
    end
end

function plot_freq_response_mag_db(ax, b, a, Fs, nfft)
    % Use freqz outputs and plot manually -> avoids internal freqz plotter issues
    [H, w] = freqz(b, a, nfft, Fs);       % w in Hz (0..Fs/2)
    MagdB = 20*log10(abs(H) + eps);

    plot(ax, w, MagdB, 'LineWidth', 1.0);
    grid(ax, 'on');
    xlabel(ax, 'Frequency (Hz)');
    ylabel(ax, 'Magnitude (dB)');
    xlim(ax, [0, Fs/2]);
end
