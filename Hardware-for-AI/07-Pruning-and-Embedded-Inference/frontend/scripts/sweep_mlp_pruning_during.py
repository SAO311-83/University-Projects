import subprocess
import sys
import re
import csv
from pathlib import Path

BASELINE_ACC = 96.79
MAX_DROP = 0.50
MIN_ACCEPTABLE_ACC = BASELINE_ACC - MAX_DROP

# Coarse sweep for pruning during training
prune_amounts = [
    0.10, 0.20, 0.30, 0.40, 0.50,
    0.55, 0.60, 0.65, 0.70
]

results_root = Path("build/mlp_prune_during_sweep")
results_root.mkdir(parents=True, exist_ok=True)

csv_path = results_root / "mlp_during_training_pruning_results.csv"

results = []

for amount in prune_amounts:
    tag = str(amount).replace(".", "_")
    output_dir = results_root / f"during_{tag}"

    cmd = [
        sys.executable, "main.py",
        "--model-file", "models/mnist_mlp.py",
        "--dataset-file", "datasets/mnist.py",
        "--train", "true",
        "--epochs", "5",
        "--prune", "during",
        "--prune-amount", str(amount),
        "--device", "cpu",
        "--output-dir", str(output_dir),
    ]

    print("=" * 70)
    print(f"Running during-training pruning amount = {amount}")
    print("=" * 70)

    p = subprocess.run(
        cmd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT
    )

    print(p.stdout)

    log_path = output_dir / "run_log.txt"
    output_dir.mkdir(parents=True, exist_ok=True)
    log_path.write_text(p.stdout)

    acc_match = re.search(r"Test accuracy:\s*([0-9.]+)%", p.stdout)

    prune_match = re.search(
        r"Finalized pruning:\s*(\d+)/(\d+).*?\(([0-9.]+)% sparsity\)",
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
        "log_path": str(log_path),
    }

    results.append(row)

    if accuracy is not None:
        print(
            f"Result: amount={amount}, accuracy={accuracy:.2f}%, "
            f"drop={accuracy_drop:.2f}%, accepted={accepted}"
        )
    else:
        print(f"Could not parse accuracy for amount={amount}")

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
            "log_path",
        ],
    )
    writer.writeheader()
    writer.writerows(results)

valid_results = [
    r for r in results
    if r["accuracy"] is not None and r["accepted"]
]

print("\n" + "=" * 70)
print("SUMMARY")
print("=" * 70)
print(f"Baseline accuracy: {BASELINE_ACC:.2f}%")
print(f"Minimum acceptable accuracy: {MIN_ACCEPTABLE_ACC:.2f}%")
print(f"CSV saved to: {csv_path}")

if valid_results:
    best = max(valid_results, key=lambda r: r["prune_amount"])
    print(
        f"Best accepted during-training pruning amount: {best['prune_amount']} "
        f"with accuracy {best['accuracy']:.2f}% "
        f"and drop {best['accuracy_drop']:.2f}%"
    )
else:
    print("No pruning amount satisfied the accuracy-drop constraint.")
