from __future__ import annotations

import torch
import torch.nn as nn


class CIFAR10CNN(nn.Module):
    """
    A simple CNN for CIFAR-10 images.
    Input shape: 3 x 32 x 32
    Output classes: 10
    """

    def __init__(self, in_channels: int = 3, num_classes: int = 10) -> None:
        super().__init__()

        self.conv1 = nn.Conv2d(in_channels, 32, kernel_size=3, padding=1, bias=False)
        self.relu = nn.ReLU(inplace=True)
        self.pool = nn.MaxPool2d(2, 2)

        self.conv2 = nn.Conv2d(32, 64, kernel_size=3, padding=1, bias=False)

        # CIFAR-10: 32x32 -> pool -> 16x16 -> pool -> 8x8
        self.fc1 = nn.Linear(64 * 8 * 8, 256)
        self.fc2 = nn.Linear(256, num_classes)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = self.pool(self.relu(self.conv1(x)))
        x = self.pool(self.relu(self.conv2(x)))
        x = x.view(x.size(0), -1)
        x = self.relu(self.fc1(x))
        x = self.fc2(x)
        return x


def get_model(in_channels: int = 3, num_classes: int = 10) -> nn.Module:
    return CIFAR10CNN(in_channels=in_channels, num_classes=num_classes)


def get_dummy_input(
    batch_size: int = 1,
    in_channels: int = 3,
    height: int = 32,
    width: int = 32
) -> torch.Tensor:
    return torch.randn(batch_size, in_channels, height, width)
