clc; clear; close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);

outRoot = fullfile(projectRoot,'out');
outA1 = fullfile(outRoot,'A1');
outA2 = fullfile(outRoot,'A2');

if ~exist(outA2,'dir'), mkdir(outA2); end

figOut = fullfile(outA2,'fig');
if ~exist(figOut,'dir'), mkdir(figOut); end

matOut = fullfile(outA2,'mat');
if ~exist(matOut,'dir'), mkdir(matOut); end

inMat = fullfile(outA1,'mat');

names = {'piano','guitar','female','male'};

for k = 1:numel(names)

    name = names{k};
    load(fullfile(inMat, [name '_A1.mat']), 'n0', 't', 'params');

    Fs = params.Fs;
    N = params.N;

    Nfft = 2^nextpow2(N);
    f = (-Nfft/2:Nfft/2-1).'*(Fs/Nfft);

    N0 = fftshift(fft(n0, Nfft));
    magN0 = abs(N0)/N;

    [pxx, fwelch] = pwelch(n0, [], [], [], Fs, 'centered');

    fig = figure('Visible','off');
    set(fig, 'Position', [100 100 1200 900]);

    subplot(3,1,1);
    plot(t, n0);
    xlabel('Time (s)');
    ylabel('n_0(t)');
    title('Time Domain (\sigma=1)');
    grid on;

    subplot(3,1,2);
    plot(f, magN0);
    xlabel('Frequency (Hz)');
    ylabel('|N_0(f)|');
    title('Magnitude Spectrum (FFT + fftshift)');
    grid on;

    subplot(3,1,3);
    plot(fwelch, 10*log10(pxx));
    xlabel('Frequency (Hz)');
    ylabel('PSD (dB/Hz)');
    title('PSD (Welch)');
    grid on;

    sgtitle([upper(name) ' - AWGN Characterization (All-in-One)'], 'FontWeight', 'bold');

    outPng = fullfile(figOut, [name '_A2_allinone_sigma1.png']);
    exportgraphics(fig, outPng, 'Resolution', 200);

    close(fig);

    paramsA2 = struct();
    paramsA2.Fs = Fs;
    paramsA2.N = N;
    paramsA2.Nfft = Nfft;

    save(fullfile(matOut, [name '_A2.mat']), 'f', 'magN0', 'pxx', 'fwelch', 'paramsA2');

end
