from __future__ import annotations

from typing import Callable, Optional

import torch
from torch import nn
from torch.utils.data import DataLoader


def _split_batch(batch):
    if isinstance(batch, (tuple, list)):
        return batch[0], batch[1]

    if isinstance(batch, dict):
        input_key = None
        target_key = None

        for key in ("input", "inputs", "x", "data", "input_ids"):
            if key in batch:
                input_key = key
                break

        for key in ("target", "targets", "y", "label", "labels"):
            if key in batch:
                target_key = key
                break

        if input_key is None or target_key is None:
            raise ValueError("Could not find input/target keys in batch dictionary.")

        return batch[input_key], batch[target_key]

    raise ValueError("Unsupported batch format.")


def train_model(
    model: nn.Module,
    train_loader: DataLoader,
    criterion: nn.Module,
    optimizer: torch.optim.Optimizer,
    epochs: int = 1,
    device: Optional[str] = None,
    log_interval: int = 100,
    epoch_end_callback: Optional[Callable[[nn.Module, int], None]] = None,
) -> nn.Module:
    if device is None:
        device = "cuda" if torch.cuda.is_available() else "cpu"

    model.to(device)

    for epoch in range(1, epochs + 1):
        model.train()
        running_loss = 0.0
        num_batches = 0

        for batch_idx, batch in enumerate(train_loader, start=1):
            inputs, targets = _split_batch(batch)

            inputs = inputs.to(device)
            targets = targets.to(device)

            optimizer.zero_grad()
            outputs = model(inputs)

            if isinstance(criterion, nn.MSELoss):
                if targets.dim() > 1 and targets.size(-1) == 1:
                    targets = targets.squeeze(-1)
                if outputs.dim() > 1 and outputs.size(-1) == 1:
                    outputs = outputs.squeeze(-1)
                targets = targets.to(outputs.dtype)

            loss = criterion(outputs, targets)
            loss.backward()
            optimizer.step()

            running_loss += loss.item()
            num_batches += 1

            if log_interval and batch_idx % log_interval == 0:
                avg_loss = running_loss / num_batches
                print(
                    f"Epoch {epoch}/{epochs} "
                    f"[{batch_idx}/{len(train_loader)}] "
                    f"Loss: {avg_loss:.6f}"
                )

        avg_epoch_loss = running_loss / max(num_batches, 1)
        print(f"Finished epoch {epoch}/{epochs}, average loss: {avg_epoch_loss:.6f}")

        if epoch_end_callback is not None:
            epoch_end_callback(model, epoch)

    return model
