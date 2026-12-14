clc; clear; close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);
outRoot = fullfile(projectRoot,'out');

b0Root = fullfile(outRoot,'B0');
cRoot  = fullfile(outRoot,'C');
dRoot  = fullfile(outRoot,'D');

if ~exist(cRoot,'dir'),  error('Missing: %s', cRoot); end
if ~exist(b0Root,'dir'), error('Missing: %s', b0Root); end
if ~exist(dRoot,'dir'), mkdir(dRoot); end

schemeDirs = dir(cRoot);
schemeDirs = schemeDirs([schemeDirs.isdir]);
schemeDirs = schemeDirs(~ismember({schemeDirs.name},{'.','..'}));

for sd = 1:numel(schemeDirs)

    scheme = schemeDirs(sd).name;

    inSchemeDir = fullfile(cRoot, scheme);
    baseDirs = dir(inSchemeDir);
    baseDirs = baseDirs([baseDirs.isdir]);
    baseDirs = baseDirs(~ismember({baseDirs.name},{'.','..'}));

    for bd = 1:numel(baseDirs)

        baseName = baseDirs(bd).name;

        cMatDir = fullfile(inSchemeDir, baseName, 'mat');
        if ~exist(cMatDir,'dir'), continue; end

        cleanFile = fullfile(cMatDir, [baseName '_C_clean.mat']);
        if ~exist(cleanFile,'file'), continue; end

        Sclean = load(cleanFile);

        if isfield(Sclean,'x_hat')
            m_clean = Sclean.x_hat;
        elseif isfield(Sclean,'mhat')
            m_clean = Sclean.mhat;
        elseif isfield(Sclean,'m_hat')
            m_clean = Sclean.m_hat;
        else
            continue
        end

        if ~isfield(Sclean,'Fs'), continue; end
        Fs = double(Sclean.Fs);

        m_clean = m_clean(:);
        N = numel(m_clean);
        t = (0:N-1).'/Fs;

        b0MatDir = fullfile(b0Root, scheme, 'mat');
        b0File = fullfile(b0MatDir, [baseName '_x_clean.mat']);

        has_m = false;
        if exist(b0File,'file')
            S0 = load(b0File);
            if isfield(S0,'m')
                m0 = S0.m(:);
                if numel(m0) >= N
                    m_ref = m0(1:N);
                    has_m = true;
                end
            end
        end
        if ~has_m
            m_ref = m_clean;
        end

        dOutDir = fullfile(dRoot, scheme, baseName);
        figDir = fullfile(dOutDir,'fig');
        if ~exist(figDir,'dir'), mkdir(figDir); end

        snrFiles = dir(fullfile(cMatDir, [baseName '_C_SNR_*dB.mat']));
        if isempty(snrFiles), continue; end

        snrVals = nan(1,numel(snrFiles));
        mhatCell = cell(1,numel(snrFiles));

        for k = 1:numel(snrFiles)
            fn = snrFiles(k).name;
            tok = regexp(fn, 'SNR_(-?\d+)dB', 'tokens','once');
            if isempty(tok), continue; end
            snrVals(k) = str2double(tok{1});

            Sk = load(fullfile(cMatDir, fn));
            if isfield(Sk,'y_hat')
                mh = Sk.y_hat;
            elseif isfield(Sk,'mhat')
                mh = Sk.mhat;
            elseif isfield(Sk,'m_hat')
                mh = Sk.m_hat;
            else
                mh = [];
            end
            if isempty(mh), continue; end
            mh = mh(:);
            mh = mh(1:min(numel(mh),N));
            if numel(mh) < N
                mh = [mh; zeros(N-numel(mh),1)];
            end
            mhatCell{k} = mh;
        end

        ok = ~isnan(snrVals) & ~cellfun(@isempty,mhatCell);
        snrVals = snrVals(ok);
        mhatCell = mhatCell(ok);

        if isempty(snrVals), continue; end

        [snrVals, idx] = sort(snrVals);
        mhatCell = mhatCell(idx);

        Nfft = 2^nextpow2(N);
        f = (-Nfft/2:Nfft/2-1).'*(Fs/Nfft);

        Tshow = 0.05;
        L = min(N, max(1, round(Tshow*Fs)));
        tt = t(1:L);

        fig1 = figure('Visible','off');
        set(fig1,'Position',[100 100 1500 800]);

        plot(tt, m_clean(1:L), 'LineWidth', 1.1); hold on
        for i = 1:numel(snrVals)
            plot(tt, mhatCell{i}(1:L), 'LineWidth', 0.9, 'DisplayName',[num2str(snrVals(i)) ' dB']);
        end
        grid on
        xlabel('Time (s)','Interpreter','none');
        ylabel('Amplitude','Interpreter','none');
        title('Demodulated signal: Clean + all SNR (Time)','Interpreter','none');
        leg = [{'Clean'}, arrayfun(@(x)[num2str(x) ' dB'], snrVals, 'UniformOutput', false)];
        legend(leg,'Location','best');
        sgtitle([upper(scheme) ' - ' upper(baseName) ' - TIME OVERLAY'],'FontWeight','bold','Interpreter','none');
        exportgraphics(fig1, fullfile(figDir, [baseName '_D_time_overlay.png']), 'Resolution', 200);
        close(fig1);

        fig2 = figure('Visible','off');
        set(fig2,'Position',[100 100 1500 800]);

        Xc = fftshift(fft(m_clean, Nfft));
        magXc_dB = 20*log10(abs(Xc)/N + eps);
        plot(f, magXc_dB, 'LineWidth', 1.1); hold on

        for i = 1:numel(snrVals)
            Yi = fftshift(fft(mhatCell{i}, Nfft));
            magYi_dB = 20*log10(abs(Yi)/N + eps);
            plot(f, magYi_dB, 'LineWidth', 0.9);
        end

        grid on
        xlabel('Frequency (Hz)','Interpreter','none');
        ylabel('Magnitude (dB)','Interpreter','none');
        title('Spectrum: Clean + all SNR (dB)','Interpreter','none');
        legend(leg,'Location','best');
        sgtitle([upper(scheme) ' - ' upper(baseName) ' - SPECTRUM OVERLAY (dB)'],'FontWeight','bold','Interpreter','none');
        exportgraphics(fig2, fullfile(figDir, [baseName '_D_spectrum_overlay_dB.png']), 'Resolution', 200);
        close(fig2);

        fig3 = figure('Visible','off');
        set(fig3,'Position',[100 100 1500 800]);

        subplot(2,1,1)
        hold on
        for i = 1:numel(snrVals)
            e = m_ref(1:L) - mhatCell{i}(1:L);
            plot(tt, e, 'LineWidth', 0.9);
        end
        hold off
        grid on
        xlabel('Time (s)','Interpreter','none');
        ylabel('Error','Interpreter','none');
        title('Waveform distortion / artifacts: e[n] = m[n] - mhat[n] (Time)','Interpreter','none');
        legend(arrayfun(@(x)[num2str(x) ' dB'], snrVals, 'UniformOutput', false),'Location','best');

        subplot(2,1,2)
        hold on
        for i = 1:numel(snrVals)
            e = m_ref - mhatCell{i};
            E = fftshift(fft(e, Nfft));
            magE_dB = 20*log10(abs(E)/N + eps);
            plot(f, magE_dB, 'LineWidth', 0.9);
        end
        hold off
        grid on
        xlabel('Frequency (Hz)','Interpreter','none');
        ylabel('Magnitude (dB)','Interpreter','none');
        title('Spectral spreading / noise-induced artifacts: |E(f)| in dB','Interpreter','none');
        legend(arrayfun(@(x)[num2str(x) ' dB'], snrVals, 'UniformOutput', false),'Location','best');

        sgtitle([upper(scheme) ' - ' upper(baseName) ' - DISTORTION / ARTIFACTS / SPREADING'],'FontWeight','bold','Interpreter','none');
        exportgraphics(fig3, fullfile(figDir, [baseName '_D_distortion_artifacts_spreading.png']), 'Resolution', 200);
        close(fig3);

    end
end
