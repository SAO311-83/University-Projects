clc; clear; close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);
outRoot = fullfile(projectRoot,'out');

b0Root = fullfile(outRoot,'B0');
b1Root = fullfile(outRoot,'B1');
cRoot  = fullfile(outRoot,'C');

if ~exist(b0Root,'dir'), error('Missing: %s', b0Root); end
if ~exist(b1Root,'dir'), error('Missing: %s', b1Root); end
if ~exist(cRoot,'dir'), mkdir(cRoot); end

schemeDirs = dir(b0Root);
schemeDirs = schemeDirs([schemeDirs.isdir]);
schemeDirs = schemeDirs(~ismember({schemeDirs.name},{'.','..'}));

for sd = 1:numel(schemeDirs)

    scheme = schemeDirs(sd).name;

    inMatDir = fullfile(b0Root, scheme, 'mat');
    if ~exist(inMatDir,'dir'), continue; end

    inFiles = dir(fullfile(inMatDir,'*_x_clean.mat'));
    if isempty(inFiles), continue; end

    for k = 1:numel(inFiles)

        inFile = fullfile(inMatDir, inFiles(k).name);
        S0 = load(inFile);

        if ~isfield(S0,'x') || ~isfield(S0,'Fs') || ~isfield(S0,'t')
            continue
        end

        Fs = double(S0.Fs);
        x0 = S0.x;
        t0 = S0.t;

        if isvector(x0)
            x0 = x0(:);
        end

        if size(x0,2) == 1
            Ch = 1;
        else
            Ch = size(x0,2);
        end

        N = size(x0,1);

        if isvector(t0)
            t = t0(:);
        else
            t = t0(:,1);
        end

        has_m = isfield(S0,'m');
        if has_m
            m0 = S0.m;
            if isvector(m0), m0 = m0(:); end
            if size(m0,1) ~= N
                has_m = false;
            end
            if has_m && size(m0,2) ~= Ch
                if size(m0,2) == 1
                    m0 = repmat(m0(:,1),1,Ch);
                else
                    has_m = false;
                end
            end
        end

        baseName = erase(inFiles(k).name, '_x_clean.mat');

        b1MatFile = fullfile(b1Root, scheme, baseName, 'mat', [baseName '_B1.mat']);
        if ~exist(b1MatFile,'file')
            continue
        end

        S1 = load(b1MatFile);
        if ~isfield(S1,'yCell') || ~isfield(S1,'info')
            continue
        end

        yCell = S1.yCell;
        info = S1.info;

        if isfield(info,'SNRdB_list')
            SNRdB_list = info.SNRdB_list(:).';
        else
            SNRdB_list = [-5 0 5 10];
        end

        fc_est = NaN;
        if isfield(S0,'params')
            try
                if isfield(S0.params,'fc')
                    fc_est = double(S0.params.fc);
                end
            catch
            end
        end
        if isnan(fc_est) || fc_est<=0 || fc_est>=Fs/2
            fc_est = estimate_fc(x0(:,1), Fs);
        end

        outDir = fullfile(cRoot, scheme, baseName);
        figDir = fullfile(outDir, 'fig');
        matDir = fullfile(outDir, 'mat');
        if ~exist(figDir,'dir'), mkdir(figDir); end
        if ~exist(matDir,'dir'), mkdir(matDir); end

        x_hat = zeros(N,Ch);
        for ch = 1:Ch
            x_hat(:,ch) = demod_any(x0(:,ch), Fs, t, scheme, baseName, fc_est);
        end

        Nfft = 2^nextpow2(N);
        f = (-Nfft/2:Nfft/2-1).'*(Fs/Nfft);

        if has_m
            m_ref = m0(:,1);
            MH = fftshift(fft(m_ref, Nfft));
            magM_dB = 20*log10(abs(MH)/N + eps);
        else
            XH = fftshift(fft(x_hat(:,1), Nfft));
            magXH_dB = 20*log10(abs(XH)/N + eps);
        end

        Tshow = 0.05;
        L = min(N, max(1, round(Tshow*Fs)));
        tt = t(1:L);

        for i = 1:numel(SNRdB_list)

            yraw = yCell{i};
            if isvector(yraw)
                yraw = yraw(:);
                if length(yraw) == N*Ch
                    y = reshape(yraw, [N,Ch]);
                elseif length(yraw) == N
                    y = repmat(yraw,1,Ch);
                else
                    continue
                end
            else
                y = yraw;
                if size(y,1) ~= N
                    continue
                end
                if size(y,2) ~= Ch
                    if size(y,2) == 1
                        y = repmat(y(:,1),1,Ch);
                    else
                        continue
                    end
                end
            end

            y_hat = zeros(N,Ch);
            for ch = 1:Ch
                y_hat(:,ch) = demod_any(y(:,ch), Fs, t, scheme, baseName, fc_est);
            end

            y_hat_plot = y_hat(:,1);
            YH = fftshift(fft(y_hat_plot, Nfft));
            magYH_dB = 20*log10(abs(YH)/N + eps);

            fig = figure('Visible','off');
            set(fig,'Position',[100 100 1400 900]);

            subplot(2,2,1);
            if has_m
                plot(tt, m0(1:L,1));
                title('m[n] - Time (Ch1)','Interpreter','none');
            else
                plot(tt, x0(1:L,1));
                title('Reference - Time (Ch1)','Interpreter','none');
            end
            xlabel('Time (s)','Interpreter','none');
            ylabel('Amplitude','Interpreter','none');
            grid on;

            subplot(2,2,2);
            plot(tt, y_hat_plot(1:L));
            title(['mhat[n] from y[n] - Time (SNR = ' num2str(SNRdB_list(i)) ' dB)'],'Interpreter','none');
            xlabel('Time (s)','Interpreter','none');
            ylabel('Amplitude','Interpreter','none');
            grid on;

            subplot(2,2,3);
            if has_m
                plot(f, magM_dB);
                title('|M(f)| in dB (Ch1)','Interpreter','none');
            else
                plot(f, magXH_dB);
                title('Demodulated Clean Spectrum in dB (Ch1)','Interpreter','none');
            end
            xlabel('Frequency (Hz)','Interpreter','none');
            ylabel('Magnitude (dB)','Interpreter','none');
            grid on;

            subplot(2,2,4);
            plot(f, magYH_dB);
            title(['|Mhat(f)| from noisy in dB (SNR = ' num2str(SNRdB_list(i)) ' dB)'],'Interpreter','none');
            xlabel('Frequency (Hz)','Interpreter','none');
            ylabel('Magnitude (dB)','Interpreter','none');
            grid on;

            sgtitle([upper(scheme) ' - ' upper(baseName) ' - DEMOD (fc=' num2str(round(fc_est)) ' Hz)'],'FontWeight','bold','Interpreter','none');
            exportgraphics(fig, fullfile(figDir, [baseName '_C_SNR_' num2str(SNRdB_list(i)) 'dB.png']), 'Resolution', 200);
            close(fig);

            save(fullfile(matDir, [baseName '_C_SNR_' num2str(SNRdB_list(i)) 'dB.mat']),'y_hat','fc_est','Fs','SNRdB_list');

        end

        save(fullfile(matDir, [baseName '_C_clean.mat']), 'x_hat','fc_est','Fs');

    end
end

function fc = estimate_fc(x, Fs)
N = length(x);
Nfft = 2^nextpow2(N);
f = (0:Nfft-1).'*(Fs/Nfft);
X = abs(fft(x,Nfft));
fmin = 1000;
fmax = Fs/2 - 1000;
idx = find(f>=fmin & f<=fmax);
[~,k] = max(X(idx));
fc = f(idx(k));
end

function z = lpf(z, Fs)
Fc = min(5000, Fs/10);
ord = 240;
b = fir1(ord, Fc/(Fs/2));
z = filtfilt(b,1,z);
end

function y = demod_any(r, Fs, t, scheme, baseName, fc)
schemeU = upper(scheme);

if strcmp(schemeU,'AM')
    a = abs(hilbert(r));
    a = lpf(a,Fs);
    dc = mean(a);
    y = (a - dc) / (dc + eps);
    y = lpf(y,Fs);
    y = y - mean(y);
    y = y / (max(abs(y)) + eps);
    return
end

if any(strcmp(schemeU,{'DSB','DSB-SC','DSBSC','SSB','VSB'}))
    lo = cos(2*pi*fc*t);
    bb = 2*r.*lo;
    bb = lpf(bb,Fs);

    if strcmp(schemeU,'SSB')
        if contains(upper(baseName),'LSB')
            bb = -bb;
        end
    end

    y = bb - mean(bb);
    y = y / (max(abs(y)) + eps);
    return
end

if strcmp(schemeU,'FM')
    z = hilbert(r);
    ph = unwrap(angle(z));
    instf = [diff(ph); 0] * Fs / (2*pi);
    bb = instf - mean(instf);
    bb = lpf(bb,Fs);
    y = bb - mean(bb);
    y = y / (max(abs(y)) + eps);
    return
end

if strcmp(schemeU,'PM')
    z = hilbert(r);
    ph = unwrap(angle(z));
    carr = 2*pi*fc*t;
    bb = ph - carr;
    bb = lpf(bb,Fs);
    y = bb - mean(bb);
    y = y / (max(abs(y)) + eps);
    return
end

y = r;
end
