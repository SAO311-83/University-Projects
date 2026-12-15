from __future__ import annotations

import ssl
from typing import Tuple

import torch
from torch.utils.data import DataLoader
import torchvision
import torchvision.transforms as transforms


# Helps on macOS when Python certificate setup blocks torchvision downloads.
try:
    ssl._create_default_https_context = ssl._create_unverified_context
except Exception:
    pass


def get_dataloaders(
    train_batch_size: int = 64,
    test_batch_size: int = 1000,
    batch_size: int | None = None,
    root: str = "./data",
    data_path: str | None = None,
    download: bool = True,
    num_workers: int = 0,
    shuffle: bool = True,
    **kwargs,
) -> Tuple[DataLoader, DataLoader]:
    if batch_size is not None:
        train_batch_size = batch_size

    if data_path is not None:
        root = data_path

    transform_train = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            mean=(0.4914, 0.4822, 0.4465),
            std=(0.2470, 0.2435, 0.2616),
        ),
    ])

    transform_test = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            mean=(0.4914, 0.4822, 0.4465),
            std=(0.2470, 0.2435, 0.2616),
        ),
    ])

    trainset = torchvision.datasets.CIFAR10(
        root=root,
        train=True,
        download=download,
        transform=transform_train,
    )

    testset = torchvision.datasets.CIFAR10(
        root=root,
        train=False,
        download=download,
        transform=transform_test,
    )

    train_loader = DataLoader(
        trainset,
        batch_size=train_batch_size,
        shuffle=shuffle,
        num_workers=num_workers,
    )

    test_loader = DataLoader(
        testset,
        batch_size=test_batch_size,
        shuffle=False,
        num_workers=num_workers,
    )

    return train_loader, test_loader


def get_calibration_loader(
    root: str = "./data",
    data_path: str | None = None,
    batch_size: int = 1,
    num_samples: int = 200,
    num_workers: int = 0,
    **kwargs,
) -> DataLoader:
    if data_path is not None:
        root = data_path

    transform = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize(
            mean=(0.4914, 0.4822, 0.4465),
            std=(0.2470, 0.2435, 0.2616),
        ),
    ])

    dataset = torchvision.datasets.CIFAR10(
        root=root,
        train=True,
        download=True,
        transform=transform,
    )

    subset = torch.utils.data.Subset(dataset, range(min(num_samples, len(dataset))))

    loader = DataLoader(
        subset,
        batch_size=batch_size,
        shuffle=False,
        num_workers=num_workers,
    )

    return loader
