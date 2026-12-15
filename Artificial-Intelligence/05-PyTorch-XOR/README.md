# Learning XOR with PyTorch

[University Projects](../../README.md) · Artificial Intelligence · CA5

[PyTorch notebook](xor.ipynb)

The two XOR classes occupy opposite corners of a square. A single straight line cannot separate them. This assignment trains a small neural network on noisy samples and plots the decision boundary it learns.

## From tensors to a classifier

1. Explore tensor operations, automatic differentiation and device selection.
2. Generate 2,500 training samples and group them into batches of 128.
3. Train a network with two inputs, four hidden units, a tanh activation and one output. The training loop uses stochastic gradient descent and binary cross-entropy with logits.
4. Save and reload the model weights, then evaluate the classifier on 500 samples.

The final section answers three questions about datasets and data loaders, accumulated gradients, and training and evaluation modes.

## Notebook setup

Use Jupyter with PyTorch, NumPy, Matplotlib, seaborn, IPython and tqdm. The notebook generates the data locally and writes model weights to `our_model.tar`. The introductory material includes diagrams linked from the [UvA Deep Learning tutorials](https://github.com/phlippe/uvadlc_notebooks/tree/master/docs/tutorial_notebooks/tutorial2).
