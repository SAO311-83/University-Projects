# Calibrating neural networks for quantization

[University Projects](../../README.md) · Hardware Design for Artificial Intelligence Applications · Homework 9

I added calibration to the EAIoT training and export pipeline. A small set of batches determines the activation ranges. The model then rounds and clips values to simulate lower precision while keeping the computations in floating point.

[Quantizer implementation](frontend/quantization/calibrated_quantizer.py) · [Command-line integration](main.patch) · [Saved ranges and ONNX models](hw9_outputs)

## How calibration works

1. Wrap selected PyTorch `Linear` and `Conv2d` layers. The command-line defaults leave the first layer unchanged.
2. Collect minimum and maximum activation values, then freeze the scale and zero point. Weight scales can be shared across a tensor or calculated for each output channel.
3. Export the model with [the ONNX exporter](frontend/converters/export_onnx.py). The saved JSON files record the activation ranges and weight scale bounds.

## Effect of the calibration set

The table compares three saved MNIST MLP runs with 8-bit weights and 8-bit activations. A larger observed maximum increases the quantization step when the minimum stays at zero.

| Calibration batches | Layer 2 maximum | Layer 2 step | Layer 3 maximum | Layer 3 step |
| ---: | ---: | ---: | ---: | ---: |
| [1](hw9_outputs/mnist_mlp_calibq_w8a8_b1/mnist_mlp_calib_ranges.json) | 12.1305 | 0.0476 | 10.1995 | 0.0400 |
| [5](hw9_outputs/mnist_mlp_calibq_w8a8_b5/mnist_mlp_calib_ranges.json) | 16.3180 | 0.0640 | 10.1995 | 0.0400 |
| [50](hw9_outputs/mnist_mlp_calibq_w8a8_b50/mnist_mlp_calib_ranges.json) | 19.6587 | 0.0771 | 17.5421 | 0.0688 |

Other saved configurations cover [4-bit weights and activations](hw9_outputs/mnist_mlp_calibq_w4a4), [8-bit weights and activations](hw9_outputs/mnist_mlp_calibq_w8a8), [per-channel weights](hw9_outputs/mnist_mlp_calibq_w8a8_pcw) and [20% pruning before calibration](hw9_outputs/mnist_mlp_prune20_calibq_w8a8). The ranges alone cannot establish which configuration has the highest accuracy.

## Working with the course code

Use [EAIoT-Frontend at df8519a](https://github.com/EAIoTIR/EAIoT-Frontend/tree/df8519a0377f6b34dcd34e2a468add6477620add). The patch adds the calibration options to the course entry point. Run the following from this assignment directory in a Python environment.

```sh
git clone https://github.com/EAIoTIR/EAIoT-Frontend.git work
git -C work checkout df8519a0377f6b34dcd34e2a468add6477620add
git -C work apply ../main.patch
cp -R frontend/. work/
cd work
python -m pip install -r requirements_mac.txt
python main.py --model-file models/mnist_mlp.py --dataset-file datasets/mnist.py --train true --epochs 5 --device cpu --calib-quant true --calib-weight-bits 8 --calib-activation-bits 8 --num-calibration-batches 5 --calib-save-ranges true --output-dir build/calibrated
```

This example trains a new model. The archived ONNX files are exports from earlier runs.
