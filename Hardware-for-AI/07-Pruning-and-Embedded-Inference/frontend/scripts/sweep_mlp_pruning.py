import subprocess
import sys
import re
import csv
from pathlib import Path

BASELINE_ACC = 96.79
MAX_DROP = 0.50
MIN_ACCEPTABLE_ACC = BASELINE_ACC - MAX_DROP

prune_amounts = [
    0.10, 0.20, 0.30, 0.40, 0.50,
    0.55, 0.58, 0.60, 0.62, 0.65,
    0.70, 0.75, 0.80
]

results_dir = Path("build/mlp_prune_sweep")
results_dir.mkdir(parents=True, exist_ok=True)

results = []

for amount in prune_amounts:
    amount_tag = str(amount).replace(".", "_")
    output_dir = results_dir / f"after_{amount_tag}"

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

    print("=" * 70)
    print(f"Running post-training pruning amount = {amount}")
    print("=" * 70)

    process = subprocess.run(
        cmd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT
    )

    print(process.stdout)

    match = re.search(r"Test accuracy:\s*([0-9.]+)%", process.stdout)

    if match:
        acc = float(match.group(1))
        drop = BASELINE_ACC - acc
        accepted = acc >= MIN_ACCEPTABLE_ACC

        results.append({
            "prune_amount": amount,
            "accuracy": acc,
            "accuracy_drop": drop,
            "accepted": accepted,
            "output_dir": str(output_dir)
        })

        print(f"Result: amount={amount}, accuracy={acc:.2f}%, drop={drop:.2f}%, accepted={accepted}")
    else:
        results.append({
            "prune_amount": amount,
            "accuracy": None,
            "accuracy_drop": None,
            "accepted": False,
            "output_dir": str(output_dir)
        })

        print(f"Could not parse accuracy for pruning amount {amount}")

csv_path = results_dir / "mlp_post_training_pruning_results.csv"

with open(csv_path, "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=["prune_amount", "accuracy", "accuracy_drop", "accepted", "output_dir"]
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
        f"Best accepted pruning amount: {best['prune_amount']} "
        f"with accuracy {best['accuracy']:.2f}% "
        f"and drop {best['accuracy_drop']:.2f}%"
    )
else:
    print("No pruning amount satisfied the accuracy-drop constraint.")
