# Melody reconstruction with a genetic algorithm

[University Projects](../../README.md) · Artificial Intelligence · CA2A

[Notebook](melody.ipynb) · [Nine input melodies](musics)

The algorithm represents a melody as a sequence of frequencies. It estimates the pitch of each note with a Fourier transform over the middle 60% of the note and uses zero for silence. Each generation keeps the best candidates and creates new ones through selection, crossover and mutation.

## Listen to the reconstructions

The notebook selects [the Harry Potter melody](musics/harry_potter_target.wav) by default and uses 0.25 seconds per note. The two audio files use different ways to turn the evolved notes into sound.

- [Harmonic synthesis](my_ai_melody_clean.wav) combines each pitch with its second and third harmonics.
- [Vibrato version](my_ai_melody_ultimate.wav) varies the pitch and lets the sound decay after each note starts.

## Comparing the results

The experiments compare mean absolute error, root mean square error and the share of matching notes. The saved plot shows where each reconstruction differs from the target.

![Target frequencies and three reconstructed sequences by note](pitch-comparison.png)

Open the notebook from this folder with NumPy, pandas, SciPy, Matplotlib, librosa and SoundFile. Change `test_file` to select another input. The `songs` dictionary sets the note length for each file. The final cells write the two WAV files linked above.
