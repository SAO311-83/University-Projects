from __future__ import annotations

import math
import torch
import torch.nn as nn


class TinySelfAttention(nn.Module):
    def __init__(self, embed_dim: int = 32, num_heads: int = 2) -> None:
        super().__init__()
        assert embed_dim % num_heads == 0

        self.embed_dim = embed_dim
        self.num_heads = num_heads
        self.head_dim = embed_dim // num_heads

        self.q_proj = nn.Linear(embed_dim, embed_dim)
        self.k_proj = nn.Linear(embed_dim, embed_dim)
        self.v_proj = nn.Linear(embed_dim, embed_dim)
        self.out_proj = nn.Linear(embed_dim, embed_dim)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        batch_size, seq_len, embed_dim = x.shape

        q = self.q_proj(x)
        k = self.k_proj(x)
        v = self.v_proj(x)

        q = q.view(batch_size, seq_len, self.num_heads, self.head_dim).transpose(1, 2)
        k = k.view(batch_size, seq_len, self.num_heads, self.head_dim).transpose(1, 2)
        v = v.view(batch_size, seq_len, self.num_heads, self.head_dim).transpose(1, 2)

        scores = torch.matmul(q, k.transpose(-2, -1)) / math.sqrt(self.head_dim)
        attn = torch.softmax(scores, dim=-1)

        context = torch.matmul(attn, v)
        context = context.transpose(1, 2).contiguous().view(batch_size, seq_len, embed_dim)

        return self.out_proj(context)


class TinyTransformerBlock(nn.Module):
    def __init__(self, embed_dim: int = 32, num_heads: int = 2, ff_dim: int = 64) -> None:
        super().__init__()

        self.attn = TinySelfAttention(embed_dim=embed_dim, num_heads=num_heads)
        self.norm1 = nn.LayerNorm(embed_dim)

        self.ffn = nn.Sequential(
            nn.Linear(embed_dim, ff_dim),
            nn.ReLU(),
            nn.Linear(ff_dim, embed_dim),
        )

        self.norm2 = nn.LayerNorm(embed_dim)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = self.norm1(x + self.attn(x))
        x = self.norm2(x + self.ffn(x))
        return x


class TinyTextTransformer(nn.Module):
    """
    A small Transformer-style classifier for short token sequences.
    Input shape: [batch, seq_len]
    Output shape: [batch, num_classes]
    """

    def __init__(
        self,
        vocab_size: int = 64,
        seq_len: int = 16,
        num_classes: int = 2,
        embed_dim: int = 32,
        num_heads: int = 2,
        ff_dim: int = 64,
        num_layers: int = 2,
    ) -> None:
        super().__init__()

        self.seq_len = seq_len
        self.embedding = nn.Embedding(vocab_size, embed_dim)
        self.pos_embedding = nn.Parameter(torch.randn(1, seq_len, embed_dim) * 0.02)

        self.blocks = nn.ModuleList([
            TinyTransformerBlock(embed_dim=embed_dim, num_heads=num_heads, ff_dim=ff_dim)
            for _ in range(num_layers)
        ])

        self.classifier = nn.Linear(embed_dim, num_classes)

    def forward(self, input_ids: torch.Tensor) -> torch.Tensor:
        x = self.embedding(input_ids.long())
        x = x + self.pos_embedding[:, :x.size(1), :]

        for block in self.blocks:
            x = block(x)

        x = x.mean(dim=1)
        logits = self.classifier(x)
        return logits


def get_model(
    vocab_size: int = 64,
    seq_len: int = 16,
    num_classes: int = 2,
) -> nn.Module:
    return TinyTextTransformer(
        vocab_size=vocab_size,
        seq_len=seq_len,
        num_classes=num_classes,
    )


def get_dummy_input(batch_size: int = 1, seq_len: int = 16) -> torch.Tensor:
    return torch.randint(low=0, high=64, size=(batch_size, seq_len), dtype=torch.long)
