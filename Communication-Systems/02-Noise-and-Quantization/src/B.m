clc; clear; close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);
outRoot = fullfile(projectRoot,'out');

SNRdB_list = [-5 0 5 10];

b0Root = fullfile(outRoot,'B0');
if ~exist(b0Root,'dir')
    error('Folder not found: %s', b0Root);
end

b1Root = fullfile(outRoot,'B1');
b2Root = fullfile(outRoot,'B2');
if ~exist(b1Root,'dir'), mkdir(b1Root); end
if ~exist(b2Root,'dir'), mkdir(b2Root); end

schemeDirs = dir(b0Root);
schemeDirs = schemeDirs([schemeDirs.isdir]);
schemeDirs = schemeDirs(~ismember({schemeDirs.name},{'.','..'}));

for sd = 1:numel(schemeDirs)

    scheme = schemeDirs(sd).name;

    inMatDir = fullfile(b0Root, scheme, 'mat');
    if ~exist(inMatDir,'dir')
        continue
    end

    inFiles = dir(fullfile(inMatDir,'*_x_clean.mat'));
    if isempty(inFiles)
        continue
    end

    for k = 1:numel(inFiles)

        inFile = fullfile(inMatDir, inFiles(k).name);
        S = load(inFile);

        if ~isfield(S,'x') || ~isfield(S,'Fs')
            continue
        end

        x = S.x(:);
        Fs = S.Fs;
        N = length(x);
        t = (0:N-1).'/Fs;

        baseName = erase(inFiles(k).name, '_x_clean.mat');

        Ps = mean(x.^2);
        sigma_list = sqrt(Ps ./ (10.^(SNRdB_list(:)/10)));

        Nfft = 2^nextpow2(N);
        f = (-Nfft/2:Nfft/2-1).'*(Fs/Nfft);

        X = fftshift(fft(x,Nfft));
        magX = abs(X)/N;
        magX_dB = 20*log10(magX + eps);

        outB1_sig = fullfile(b1Root, scheme, baseName);
        outB2_sig = fullfile(b2Root, scheme, baseName);

        matOut = fullfile(outB1_sig,'mat');
        audOut = fullfile(outB1_sig,'audio');
        figOut = fullfile(outB2_sig,'fig');

        if ~exist(matOut,'dir'), mkdir(matOut); end
        if ~exist(audOut,'dir'), mkdir(audOut); end
        if ~exist(figOut,'dir'), mkdir(figOut); end

        figClean = figure('Visible','off');
        set(figClean,'Position',[100 100 1200 900]);

        subplot(2,1,1);
        plot(t,x);
        xlabel('Time (s)');
        ylabel('x(t)');
        title('Clean Modulated Signal - Time Domain');
        grid on;

        subplot(2,1,2);
        plot(f,magX_dB);
        xlabel('Frequency (Hz)');
        ylabel('20log_{10}(|X(f)|)');
        title('Clean Modulated Signal - Magnitude Spectrum (dB)');
        grid on;

        sgtitle([upper(scheme) ' - CLEAN - ' upper(baseName)],'FontWeight','bold');
        exportgraphics(figClean, fullfile(figOut, [baseName '_clean_dB.png']), 'Resolution', 200);
        close(figClean);

        Ymag_all_dB = zeros(length(f), numel(SNRdB_list));

        yCell = cell(numel(SNRdB_list),1);
        nCell = cell(numel(SNRdB_list),1);
        Pn_meas = zeros(numel(SNRdB_list),1);
        SNRdB_meas = zeros(numel(SNRdB_list),1);

        for i = 1:numel(SNRdB_list)

            sigma = sigma_list(i);
            n = sigma*randn(N,1);
            y = x + n;

            yCell{i} = y;
            nCell{i} = n;

            Pn_meas(i) = mean(n.^2);
            SNRdB_meas(i) = 10*log10(Ps/Pn_meas(i));

            Y = fftshift(fft(y,Nfft));
            magY = abs(Y)/N;
            magY_dB = 20*log10(magY + eps);
            Ymag_all_dB(:,i) = magY_dB;

            Tshow = 0.002;
            L = min(N, max(1, round(Tshow*Fs)));
            tt = t(1:L);

            figNoisy = figure('Visible','off');
            set(figNoisy,'Position',[100 100 1200 900]);

            subplot(2,1,1);
            plot(tt, y(1:L));
            xlabel('Time (s)');
            ylabel('y(t)');
            title(['Noisy Modulated Signal - Time Domain (SNR = ' num2str(SNRdB_list(i)) ' dB)']);
            grid on;

            subplot(2,1,2);
            plot(f,magY_dB);
            xlabel('Frequency (Hz)');
            ylabel('20log_{10}(|Y(f)|)');
            title(['Noisy Modulated Signal - Magnitude Spectrum (dB) (SNR = ' num2str(SNRdB_list(i)) ' dB)']);
            grid on;

            sgtitle([upper(scheme) ' - ' upper(baseName) ' - NOISY (SNR ' num2str(SNRdB_list(i)) ' dB)'],'FontWeight','bold');
            exportgraphics(figNoisy, fullfile(figOut, [baseName '_noisy_' num2str(SNRdB_list(i)) 'dB_dB.png']), 'Resolution', 200);
            close(figNoisy);

            yNorm = y;
            if max(abs(yNorm))>0, yNorm = yNorm./max(abs(yNorm)); end
            audiowrite(fullfile(audOut, [baseName '_y_' num2str(SNRdB_list(i)) 'dB.wav']), yNorm, Fs);

        end

        figCompare = figure('Visible','off');
        set(figCompare,'Position',[100 100 1200 700]);

        plot(f, magX_dB);
        hold on;
        for i = 1:numel(SNRdB_list)
            plot(f, Ymag_all_dB(:,i));
        end
        hold off;
        grid on;
        xlabel('Frequency (Hz)');
        ylabel('20log_{10}(|\cdot|)');
        title('Spectrum Comparison in dB (Clean vs Noisy for All SNR)');
        legend(['Clean', string(SNRdB_list)+' dB'],'Location','best');

        sgtitle([upper(scheme) ' - ' upper(baseName) ' - COMPARISON (dB)'],'FontWeight','bold');
        exportgraphics(figCompare, fullfile(figOut, [baseName '_compare_allSNR_dB.png']), 'Resolution', 200);
        close(figCompare);

        info = struct();
        info.source_mat = inFiles(k).name;
        info.scheme = scheme;
        info.N = N;
        info.Ps = Ps;
        info.SNRdB_list = SNRdB_list(:);
        info.sigma_list = sigma_list;
        info.Pn_meas = Pn_meas;
        info.SNRdB_meas = SNRdB_meas;

        if isfield(S,'params')
            info.params = S.params;
        end

        save(fullfile(matOut, [baseName '_B1.mat']), 'x','Fs','t','yCell','nCell','info');

    end

end
