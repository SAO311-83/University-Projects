[University Projects](../../README.md) / [Principles of Communication Systems](../) / CA2

# Channel noise and uniform quantization

[Report · 35 pages](reports/report-en.pdf) · [MATLAB scripts](src) · [Audio inputs](data) · [Clean sine wave inputs](out/B0)

I added white Gaussian noise to the six types of modulated signals from [CA1](../01-Analog-Modulation). I compared the recovered signals at four signal-to-noise ratios (SNRs) and studied quantization separately on the original audio.

## What changes as the channel gets noisier?

The plots below use the same piano recording at −5, 0, 5 and 10 dB. The first column of plots shows the transmitted spectrum with and without noise. The second shows the recovered waveforms over the first 50 ms.

| Scheme | Transmitted spectrum | Recovered signal |
| --- | --- | --- |
| AM | [Spectrum](results/piano/AM/noisy-spectrum.png) | [Time overlay](results/piano/AM/recovered.png) |
| DSB-SC | [Spectrum](results/piano/DSB/noisy-spectrum.png) | [Time overlay](results/piano/DSB/recovered.png) |
| SSB | [Spectrum](results/piano/SSB/noisy-spectrum.png) | [Time overlay](results/piano/SSB/recovered.png) |
| VSB | [Spectrum](results/piano/VSB/noisy-spectrum.png) | [Time overlay](results/piano/VSB/recovered.png) |
| FM | [Spectrum](results/piano/FM/noisy-spectrum.png) | [Time overlay](results/piano/FM/recovered.png) |
| PM | [Spectrum](results/piano/PM/noisy-spectrum.png) | [Time overlay](results/piano/PM/recovered.png) |

## Uniform quantization

The guitar recording shows the steps introduced by a 16-level quantizer. The last panel shows the sample-by-sample error.

![Original guitar waveform, 16-level reconstruction and error](results/quantization/guitar_E_time_L16.png)

The [piano plot](results/quantization/piano_E_SQNR_vs_L.png) shows the signal-to-quantization-noise ratio rising from about 13 dB at 16 levels to about 37 dB at 256 levels. The [saved plots](results/quantization) and report use 16 levels for the detailed examples. The archived [E.m](src/E.m) uses 32 for those examples and sweeps 8 to 256 levels.

## MATLAB workflow

The scripts use MATLAB and Signal Processing Toolbox. Parts A and E read the four WAV files directly. Parts B through D use modulated signals.

| Stage | Input and output |
| --- | --- |
| [A1](src/A1.m) and [A2](src/A2.m) | Generate Gaussian noise and examine its waveform, FFT magnitude and Welch power spectral density. See the [noise plots](results/noise). |
| [B](src/B.m) | Read clean signals from `out/B0`, add noise at each SNR and save the signals in `out/B1` and plots in `out/B2`. |
| [C](src/C.m) | Demodulate the clean and noisy signals and save the results in `out/C`. |
| [D](src/D.m) | Compare the recovered waveforms, spectra and errors across SNRs. |
| [E](src/E.m) | Quantize the original audio and measure the error and signal-to-quantization-noise ratio. |

### Inputs from CA1

[Six clean 400 Hz sine wave examples](out/B0) are included, one per modulation scheme. To add the recordings, generate the clean signals with [CA1’s transmitters](../01-Analog-Modulation#matlab-workflow) and copy the contents of its `out/B0` into this project’s `out/B0`. Keep the layout `out/B0/<scheme>/mat/*_x_clean.mat`.
