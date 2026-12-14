[University Projects](../../README.md) / [Principles of Communication Systems](../) / CA1

# Analog modulation and signal recovery

[Report · 77 pages](reports/report-en.pdf) · [MATLAB scripts](src) · [Audio inputs](data) · [Measurement tables](results/tables)

I sent the same five signals through six modulation schemes and compared the recovered waveforms with the originals. The inputs are piano, guitar, two voice recordings and a 400 Hz sine wave. Each transmitter uses a 12 kHz carrier.

![Piano signal before and after AM demodulation, with the spectrum and reconstruction error](results/piano/AM/recovered.png)

## Compare the piano recording

The table uses normalized mean squared error (NMSE) from the saved results. A smaller value means the recovered waveform is closer to the original. Each CSV also includes the other four inputs.

[Original piano recording](data/piano.wav)

| Scheme | Transmitter | Receiver | Piano NMSE | Recovered audio |
| --- | --- | --- | ---: | --- |
| Amplitude modulation | [B_AM](src/B_AM.m) | [C2_AM](src/C2_AM.m) | [0.00590](results/tables/C2_AM_summary.csv) | [AM WAV](results/piano/AM/recovered.wav) |
| Double sideband, suppressed carrier | [B_DSB](src/B_DSB.m) | [C2_DSB](src/C2_DSB.m) | [0.00581](results/tables/C2_DSB_summary.csv) | [DSB WAV](results/piano/DSB/recovered.wav) |
| Single sideband, upper sideband | [B_SSB](src/B_SSB.m) | [C2_SSB](src/C2_SSB.m) | [0.00581](results/tables/C2_SSB_summary.csv) | [SSB WAV](results/piano/SSB/recovered.wav) |
| Vestigial sideband | [B_VSB](src/B_VSB.m) | [C2_VSB](src/C2_VSB.m) | [0.00999](results/tables/C2_VSB_summary.csv) | [VSB WAV](results/piano/VSB/recovered.wav) |
| Frequency modulation | [B_FM](src/B_FM.m) | [C3_FM](src/C3_FM.m) | [0.01278](results/tables/C3_FM_summary.csv) | [FM WAV](results/piano/FM/recovered.wav) |
| Phase modulation | [B_PM](src/B_PM.m) | [C3_PM](src/C3_PM.m) | [0.00583](results/tables/C3_PM_summary.csv) | [PM WAV](results/piano/PM/recovered.wav) |

For piano, DSB-SC and upper-sideband SSB both give an NMSE of 0.00581 when rounded to five decimal places. Their [DSB-SC](results/piano/DSB/modulated.png) and [SSB](results/piano/SSB/modulated.png) spectra show how the transmitted bandwidth differs.

## MATLAB workflow

Use MATLAB with Signal Processing Toolbox. Set the current folder to [src](src) because several scripts use its parent to locate the input and output folders.

1. [A1](src/A1.m) loads and plays the four WAV files. [A2](src/A2.m) generates and plays the 400 Hz sine wave.
2. [A3](src/A3.m) plots waveforms, [A4](src/A4.m) computes magnitude and phase, and [A5](src/A5.m) measures the bandwidth containing 90% and 99% of signal energy. See the [spectra](results/spectra) and [bandwidth measurements](results/tables/A5_bandwidth_results.csv).
3. [A6](src/A6.m) resamples the inputs to 48 kHz, normalizes them and compares FIR and IIR filters. It writes `out/data/sig_A6_proc.mat`. See the [resampling table](results/tables/A6_resample_summary.csv).
4. Each transmitter in the table creates the input for its receiver. The transmitters also save the clean signals for [CA2](../02-Noise-and-Quantization) in `out/B0`.

## Source notes

The final save block in [C2_DSB.m](src/C2_DSB.m) uses the AM output filename and refers to `Ac` and `mu`, which the DSB script does not define. The DSB measurements above come from the original CSV.

The [session cleanup snippet](extras/close.m.txt) is stored as text to keep its original name, `close.m`, from shadowing MATLAB’s built-in function.
