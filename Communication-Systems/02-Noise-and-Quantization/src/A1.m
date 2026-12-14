clc; clear; close all;

scriptDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(scriptDir);

dataPath = fullfile(projectRoot,'data');
outRoot = fullfile(projectRoot,'out');
outA1 = fullfile(outRoot,'A1');
if ~exist(outA1,'dir'), mkdir(outA1); end

matOut = fullfile(outA1,'mat');
if ~exist(matOut,'dir'), mkdir(matOut); end

signals = {
    struct('name','piano',  'file', fullfile(dataPath,'piano.wav'))
    struct('name','guitar', 'file', fullfile(dataPath,'guitar.wav'))
    struct('name','female', 'file', fullfile(dataPath,'female.wav'))
    struct('name','male',   'file', fullfile(dataPath,'male.wav'))
};

sigma0 = 1;

for k = 1:numel(signals)

    s = signals{k};

    [m, Fs] = audioread(s.file);
    if size(m,2) > 1
        m = m(:,1);
    end

    if max(abs(m)) > 0
        m = m ./ max(abs(m));
    end

    N = length(m);
    t = (0:N-1).'/Fs;

    Ps = mean(m.^2);

    n0 = sigma0 * randn(N,1);

    params = struct();
    params.Fs = Fs;
    params.N = N;
    params.Ps = Ps;
    params.sigma0 = sigma0;

    save(fullfile(matOut, [s.name '_A1.mat']), 'm', 'n0', 't', 'params');

end
