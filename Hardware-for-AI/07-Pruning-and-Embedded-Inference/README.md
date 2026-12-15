# Pruning and embedded inference

[University Projects](../../README.md) · Hardware Design for Artificial Intelligence Applications · Homework 7

How many weights can an MNIST classifier lose while staying within half a percentage point of its baseline accuracy? I compared pruning an existing multilayer perceptron (MLP) with gradually pruning it over five training epochs.

## Recorded results

The [sweep scripts](frontend/scripts) use 96.79% as the baseline and accept runs with at least 96.29% test accuracy. The table shows the highest sparsity that met this threshold in each saved sweep.

| Schedule | Sparsity | Zero weights | Test accuracy | Results |
| --- | ---: | ---: | ---: | --- |
| After training | 54.2% | 127,236 of 234,752 | 96.41% | [Initial sweep](frontend/build/mlp_prune_sweep/mlp_post_training_pruning_results.csv) · [Refined sweep](frontend/build/mlp_prune_sweep_refined/mlp_post_training_pruning_refined_results.csv) |
| During training | 63.5% | 149,068 of 234,752 | 96.88% | [Initial sweep](frontend/build/mlp_prune_during_sweep/mlp_during_training_pruning_results.csv) · [Refined sweep](frontend/build/mlp_prune_during_refined/mlp_during_training_pruning_refined_results.csv) |

Accuracy varied between training runs. For example, 63% sparsity gave 94.62% accuracy and [63.5%](frontend/build/mlp_prune_during_refined/during_0_635/run_log.txt) gave 96.88%. These observations describe individual runs. They do not establish a general accuracy gain from pruning.

## Models and C inference

- The [training loop](frontend/trainers/train.py) calls the pruning callback at epoch boundaries. The [exporter](frontend/converters/export_onnx.py) moves the model and inputs to the CPU and checks the ONNX graph.
- The [CIFAR-10 CNN](frontend/models/cifar10_cnn.py) and [small transformer](frontend/models/tiny_transformer.py) use the [dataset adapters](frontend/datasets). The [build folder](frontend/build) contains selected ONNX exports, the sweep tables and training logs.
- The [CNN driver](frontend/build/cnn_test_main.c) reads a [28 × 28 sample](frontend/build/mnist_input.bin) and prints ten scores. The [LSTM driver](frontend/build/lstm_test_main.c) constructs a 12-step sine input. The C models in [cnn_c_float](frontend/build/cnn_c_float), [cnn_c_quant](frontend/build/cnn_c_quant) and [lstm_c_quant](frontend/build/lstm_c_quant) were generated with onnx2c. The floating-point CNN uses pruned weights.

## Working with the course code

The [frontend](frontend) folder contains the additions and replacements for [EAIoT-Frontend at 92bbc64](https://github.com/EAIoTIR/EAIoT-Frontend/tree/92bbc64b1eaf2816b6440f4729e5648b0692538d). From this assignment directory, create a separate working copy and copy the files into it.

```sh
git clone https://github.com/EAIoTIR/EAIoT-Frontend.git work
git -C work checkout 92bbc64b1eaf2816b6440f4729e5648b0692538d
cp -R frontend/. work/
cd work
python -m pip install -r requirements_mac.txt
```

The post-training scripts expect a checkpoint at `build/mlp_baseline/mnist_mlp.pt`. The repository omits training checkpoints and raw datasets. To create a new baseline and start the two initial sweeps, use these commands in the working copy.

```sh
python main.py --model-file models/mnist_mlp.py --dataset-file datasets/mnist.py --train true --epochs 5 --device cpu --output-dir build/mlp_baseline
python scripts/sweep_mlp_pruning.py
python scripts/sweep_mlp_pruning_during.py
```

Update the baseline and acceptance threshold in the scripts if the new training run gives a different score. The CSV paths refer to the original experiment directories.
