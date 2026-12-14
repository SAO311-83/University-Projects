clc;
clear;
close all;

WAIT_FOR_ENTER = false;

basePath = fileparts(pwd);
dataPath = fullfile(basePath, 'data');
outPath  = fullfile(basePath, 'out/data');
if ~exist(outPath, 'dir'), mkdir(outPath); end

files = struct( ...
    'piano',  fullfile(dataPath, 'piano.wav'), ...
    'guitar', fullfile(dataPath, 'guitar.wav'), ...
    'female', fullfile(dataPath, 'female.wav'), ...
    'male',   fullfile(dataPath, 'male.wav') ...
);

names = fieldnames(files);

raw = struct();

for i = 1:numel(names)
    key = names{i};
    [x, Fs] = audioread(files.(key));

    dur = size(x,1)/Fs;
    fprintf('\n[A1] RAW: %s | Fs=%d Hz | channels=%d | duration=%.2f s\n', ...
        key, Fs, size(x,2), dur);

    if WAIT_FOR_ENTER
        input('Press Enter to play...');
    end

    soundsc(x, Fs);
    pause(dur + 0.3);

    raw.(key).x  = x;   % keep EXACTLY as loaded (no mono/resample/normalize)
    raw.(key).Fs = Fs;
end

save(fullfile(outPath, 'sig_raw.mat'), 'raw');
fprintf("\nSaved RAW container: %s\n", fullfile(outPath, 'sig_raw.mat'));
