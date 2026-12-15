from __future__ import annotations

from typing import Tuple

import torch
from torch.utils.data import Dataset, DataLoader


VOCAB = {
    "<pad>": 0,
    "this": 1,
    "movie": 2,
    "film": 3,
    "story": 4,
    "is": 5,
    "very": 6,
    "really": 7,
    "not": 8,
    "good": 9,
    "great": 10,
    "excellent": 11,
    "amazing": 12,
    "nice": 13,
    "bad": 14,
    "terrible": 15,
    "awful": 16,
    "boring": 17,
    "poor": 18,
    "happy": 19,
    "sad": 20,
    "love": 21,
    "hate": 22,
    "like": 23,
    "dislike": 24,
    "best": 25,
    "worst": 26,
    "enjoy": 27,
    "waste": 28,
}


POSITIVE_SENTENCES = [
    "this movie is good",
    "this film is great",
    "this story is excellent",
    "this movie is amazing",
    "this film is nice",
    "i love this movie",
    "i like this film",
    "this is the best movie",
    "i enjoy this story",
    "this movie is really good",
    "this film is very great",
]

NEGATIVE_SENTENCES = [
    "this movie is bad",
    "this film is terrible",
    "this story is awful",
    "this movie is boring",
    "this film is poor",
    "i hate this movie",
    "i dislike this film",
    "this is the worst movie",
    "this story is a waste",
    "this movie is really bad",
    "this film is very terrible",
]


def tokenize(text: str, seq_len: int) -> torch.Tensor:
    ids = []
    for word in text.lower().split():
        ids.append(VOCAB.get(word, 0))

    ids = ids[:seq_len]
    ids = ids + [0] * (seq_len - len(ids))

    return torch.tensor(ids, dtype=torch.long)


class ToyTextDataset(Dataset):
    def __init__(self, train: bool = True, seq_len: int = 16, repeats: int = 80) -> None:
        super().__init__()

        self.samples = []

        positive = POSITIVE_SENTENCES
        negative = NEGATIVE_SENTENCES

        all_samples = [(s, 1) for s in positive] + [(s, 0) for s in negative]

        repeated = all_samples * repeats

        split = int(0.8 * len(repeated))
        if train:
            selected = repeated[:split]
        else:
            selected = repeated[split:]

        self.samples = [
            (tokenize(text, seq_len), torch.tensor(label, dtype=torch.long))
            for text, label in selected
        ]

    def __len__(self) -> int:
        return len(self.samples)

    def __getitem__(self, index: int):
        return self.samples[index]


def get_dataloaders(
    train_batch_size: int = 32,
    test_batch_size: int = 128,
    seq_len: int = 16,
    num_workers: int = 0,
    shuffle: bool = True,
    **kwargs,
) -> Tuple[DataLoader, DataLoader]:

    trainset = ToyTextDataset(train=True, seq_len=seq_len)
    testset = ToyTextDataset(train=False, seq_len=seq_len)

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
    batch_size: int = 1,
    seq_len: int = 16,
    num_samples: int = 100,
    num_workers: int = 0,
    **kwargs,
) -> DataLoader:

    dataset = ToyTextDataset(train=True, seq_len=seq_len)
    subset = torch.utils.data.Subset(dataset, range(min(num_samples, len(dataset))))

    loader = DataLoader(
        subset,
        batch_size=batch_size,
        shuffle=False,
        num_workers=num_workers,
    )

    return loader
