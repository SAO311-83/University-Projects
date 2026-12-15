import subprocess
import sys
import re
import csv
from pathlib import Path

BASELINE_ACC = 96.79
MIN_ACCEPTABLE_ACC = 96.29

# 0.510, 0.512, ..., 0.548
prune_amounts = [round(x / 1000, 3) for x in range(510, 550, 2)]

results_root = Path("build/mlp_prune_sweep_refined")
results_root.mkdir(parents=True, exist_ok=True)

csv_path = results_root / "mlp_post_training_pruning_refined_results.csv"

results = []
best = None

for amount in prune_amounts:
    tag = str(amount).replace(".", "_")
    output_dir = results_root / f"after_{tag}"

    cmd = [
        sys.executable, "main.py",
        "--model-file", "models/mnist_mlp.py",
        "--dataset-file", "datasets/mnist.py",
        "--train", "false",
        "--weights-path", "build/mlp_baseline/mnist_mlp.pt",
        "--prune", "after",
        "--prune-amount", str(amount),
        "--device", "cpu",
        "--output-dir", str(output_dir),
    ]

    print("=" * 60)
    print(f"Testing pruning amount = {amount}")
    print("=" * 60)

    p = subprocess.run(
        cmd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT
    )

    print(p.stdout)

    acc_match = re.search(r"Test accuracy:\s*([0-9.]+)%", p.stdout)

    prune_match = re.search(
        r"Pruning after training/loading:\s*(\d+)/(\d+).*?\(([0-9.]+)% sparsity\)",
        p.stdout
    )

    if acc_match:
        accuracy = float(acc_match.group(1))
        accuracy_drop = BASELINE_ACC - accuracy
        accepted = accuracy >= MIN_ACCEPTABLE_ACC
    else:
        accuracy = None
        accuracy_drop = None
        accepted = False

    if prune_match:
        zero_params = int(prune_match.group(1))
        total_params = int(prune_match.group(2))
        sparsity_percent = float(prune_match.group(3))
    else:
        zero_params = None
        total_params = None
        sparsity_percent = amount * 100

    row = {
        "prune_amount": amount,
        "sparsity_percent": sparsity_percent,
        "zero_params": zero_params,
        "total_params": total_params,
        "accuracy": accuracy,
        "accuracy_drop": accuracy_drop,
        "accepted": accepted,
        "output_dir": str(output_dir),
    }

    results.append(row)

    if accuracy is not None:
        print(
            f"amount={amount}, accuracy={accuracy:.2f}%, "
            f"drop={accuracy_drop:.2f}%, accepted={accepted}"
        )

        if accepted:
            best = row

with open(csv_path, "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=[
            "prune_amount",
            "sparsity_percent",
            "zero_params",
            "total_params",
            "accuracy",
            "accuracy_drop",
            "accepted",
            "output_dir",
        ],
    )
    writer.writeheader()
    writer.writerows(results)

print("\nSUMMARY")
print(f"Baseline accuracy: {BASELINE_ACC:.2f}%")
print(f"Minimum acceptable accuracy: {MIN_ACCEPTABLE_ACC:.2f}%")
print(f"CSV saved to: {csv_path}")

if best:
    print(
        f"Best refined accepted pruning amount: {best['prune_amount']} "
        f"with accuracy {best['accuracy']:.2f}% "
        f"and drop {best['accuracy_drop']:.2f}%"
    )
else:
    print("No refined pruning amount was accepted.")
