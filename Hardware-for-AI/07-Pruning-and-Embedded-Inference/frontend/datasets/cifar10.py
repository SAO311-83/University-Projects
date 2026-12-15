from __future__ import annotations

from typing import Tuple

import torch
from torch.utils.data import DataLoader
import torchvision
import torchvision.transforms as transforms


def get_dataloaders(
    train_batch_size: int = 64,
    test_batch_size: int = 1000,
    root: str = "./data",
    download: bool = True,
    num_workers: int = 0,
    shuffle: bool = True
) -> Tuple[DataLoader, DataLoader]:
    """
    Return training and testing dataloaders for CIFAR-10.
    CIFAR-10 images are RGB images with shape 3x32x32.
    """

    transform_train = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            (0.4914, 0.4822, 0.4465),
            (0.2470, 0.2435, 0.2616)
        )
    ])

    transform_test = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            (0.4914, 0.4822, 0.4465),
            (0.2470, 0.2435, 0.2616)
        )
    ])

    trainset = torchvision.datasets.CIFAR10(
        root=root,
        train=True,
        download=download,
        transform=transform_train
    )

    testset = torchvision.datasets.CIFAR10(
        root=root,
        train=False,
        download=download,
        transform=transform_test
    )

    train_loader = DataLoader(
        trainset,
        batch_size=train_batch_size,
        shuffle=shuffle,
        num_workers=num_workers
    )

    test_loader = DataLoader(
        testset,
        batch_size=test_batch_size,
        shuffle=False,
        num_workers=num_workers
    )

    return train_loader, test_loader


def get_calibration_loader(
    root: str = "./data",
    batch_size: int = 1,
    num_samples: int = 200,
    num_workers: int = 0
) -> DataLoader:
    """
    Return a small CIFAR-10 calibration loader for static quantization.
    """

    transform = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            (0.4914, 0.4822, 0.4465),
            (0.2470, 0.2435, 0.2616)
        )
    ])

    dataset = torchvision.datasets.CIFAR10(
        root=root,
        train=True,
        download=True,
        transform=transform
    )

    subset = torch.utils.data.Subset(dataset, range(num_samples))

    loader = DataLoader(
        subset,
        batch_size=batch_size,
        shuffle=False,
        num_workers=num_workers
    )

    return loader
