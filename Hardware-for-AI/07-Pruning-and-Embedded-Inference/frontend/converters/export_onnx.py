from __future__ import annotations

import os
import torch
import onnx


def export_to_onnx(
    model,
    dummy_input,
    output_path,
    opset_version=14,
    simplify_model=False,
    **kwargs,
):
    os.makedirs(os.path.dirname(output_path) or ".", exist_ok=True)

    model = model.cpu()
    model.eval()

    if isinstance(dummy_input, (tuple, list)):
        dummy_input = tuple(x.detach().cpu() if hasattr(x, "detach") else x for x in dummy_input)
    else:
        dummy_input = dummy_input.detach().cpu()

    with torch.no_grad():
        torch.onnx.export(
            model,
            dummy_input,
            output_path,
            export_params=True,
            opset_version=opset_version,
            do_constant_folding=True,
            input_names=["input"],
            output_names=["output"],
            dynamo=False,
        )

    onnx_model = onnx.load(output_path)
    onnx.checker.check_model(onnx_model)

    print(f"Exported ONNX model to {output_path}")
