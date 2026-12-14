clear; close all; clc;

thisFile = mfilename('fullpath');
srcDir = fileparts(thisFile);
projectRoot = fileparts(srcDir);

dataDir = fullfile(projectRoot, 'data');
outDir  = fullfile(projectRoot, 'out', 'E');
figDir  = fullfile(outDir, 'fig');
matDir  = fullfile(outDir, 'mat');

if ~exist(outDir,'dir'), mkdir(outDir); end
if ~exist(figDir,'dir'), mkdir(figDir); end
if ~exist(matDir,'dir'), mkdir(matDir); end

wavList = dir(fullfile(dataDir,'*.wav'));
if isempty(wavList)
    error('No .wav files found in data folder: %s', dataDir);
end

Llist = [8 16 32 64 128 256];
Lref = 32;

segSec = 0.05;

for k = 1:numel(wavList)
    wavName = wavList(k).name;
    [x, Fs] = audioread(fullfile(dataDir, wavName));
    if size(x,2) > 1
        x = mean(x,2);
    end

    x = x(:);
    x = x - mean(x);
    A = max(abs(x));
    if A == 0
        warning('Signal %s is all zeros. Skipping.', wavName);
        continue;
    end
    x = x / A;

    N = numel(x);
    Ns = min(N, max(1, round(segSec*Fs)));
    nseg = (1:Ns).';
    tseg = (nseg-1)/Fs;

    SQNR = zeros(size(Llist));
    DeltaList = zeros(size(Llist));
    stats = struct();

    for i = 1:numel(Llist)
        L = Llist(i);

        xmin = -1;
        xmax =  1;
        Delta = (xmax - xmin)/L;
        DeltaList(i) = Delta;

        idx = floor((x - xmin)/Delta);
        idx(idx < 0) = 0;
        idx(idx > L-1) = L-1;

        r = xmin + (idx + 0.5)*Delta;

        eq = x - r;

        px = mean(x.^2);
        pe = mean(eq.^2);
        SQNR(i) = 10*log10(px/pe);

        if L == Lref
            eq_ref = eq;
            r_ref = r;
        end
    end

    if ~exist('eq_ref','var')
        Lref = Llist(1);
        xmin = -1; xmax = 1; Delta = (xmax-xmin)/Lref;
        idx = floor((x - xmin)/Delta); idx(idx<0)=0; idx(idx>Lref-1)=Lref-1;
        r_ref = xmin + (idx + 0.5)*Delta;
        eq_ref = x - r_ref;
    end

    mu_e  = mean(eq_ref);
    var_e = var(eq_ref);
    rms_e = sqrt(mean(eq_ref.^2));
    p1 = prctile(eq_ref,1);
    p99 = prctile(eq_ref,99);

    [Xf, f] = localSpectrumDB(x, Fs);
    [Ef, fe] = localSpectrumDB(eq_ref, Fs);

    baseName = erase(wavName, '.wav');

    f1 = figure('Name', ['E1_' baseName], 'Visible', 'on');
    tiledlayout(3,1);
    nexttile;
    plot(tseg, x(1:Ns)); grid on;
    title([baseName ' - Original x[n] (segment)']);
    xlabel('Time (s)'); ylabel('Amplitude');

    nexttile;
    plot(tseg, r_ref(1:Ns)); grid on;
    title([baseName ' - Quantized \hat{x}[n] (L=' num2str(Lref) ')']);
    xlabel('Time (s)'); ylabel('Amplitude');

    nexttile;
    plot(tseg, eq_ref(1:Ns)); grid on;
    title([baseName ' - Quantization Error e_q[n]=x[n]-\hat{x}[n] (L=' num2str(Lref) ')']);
    xlabel('Time (s)'); ylabel('Error');

    saveas(f1, fullfile(figDir, [baseName '_E_time_L' num2str(Lref) '.png']));
    savefig(f1, fullfile(figDir, [baseName '_E_time_L' num2str(Lref) '.fig']));

    f2 = figure('Name', ['E2_' baseName], 'Visible', 'on');
    tiledlayout(2,2);

    nexttile;
    histogram(eq_ref, 100);
    grid on;
    title([baseName ' - Histogram of e_q[n] (L=' num2str(Lref) ')']);
    xlabel('Error'); ylabel('Count');

    nexttile;
    plot(fe, Ef); grid on;
    title([baseName ' - |E_q(f)| in dB (L=' num2str(Lref) ')']);
    xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');

    nexttile;
    plot(f, Xf); grid on;
    title([baseName ' - |X(f)| in dB']);
    xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');

    nexttile;
    plot(log2(Llist), SQNR, '-o'); grid on;
    title([baseName ' - SQNR vs log2(L)']);
    xlabel('log2(L)'); ylabel('SQNR (dB)');

    saveas(f2, fullfile(figDir, [baseName '_E_stats_SQNR.png']));
    savefig(f2, fullfile(figDir, [baseName '_E_stats_SQNR.fig']));

    quantizer = struct();
    quantizer.Llist = Llist;
    quantizer.Lref = Lref;
    quantizer.DeltaList = DeltaList;
    quantizer.SQNR = SQNR;
    quantizer.error_stats = struct('mean',mu_e,'var',var_e,'rms',rms_e,'p1',p1,'p99',p99);
    quantizer.Fs = Fs;
    quantizer.baseName = baseName;

    save(fullfile(matDir, [baseName '_PCM_quant.mat']), 'quantizer');

    clear eq_ref r_ref
end

function [MagdB, f] = localSpectrumDB(x, Fs)
x = x(:);
N = numel(x);
Nfft = 2^nextpow2(N);
X = fftshift(fft(x, Nfft));
Mag = abs(X)/N;
MagdB = 20*log10(Mag + 1e-12);
f = (-Nfft/2:Nfft/2-1).*(Fs/Nfft);
end
