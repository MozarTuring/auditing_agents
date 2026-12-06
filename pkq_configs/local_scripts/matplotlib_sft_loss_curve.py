"""Plot the per-step SFT training loss and mean token accuracy parsed from a run's nohup_monitor.log (last training attempt only).

Usage:
    python3 matplotlib_sft_loss_curve.py --log <nohup_monitor.log> --out <figure.pdf> [--window 50]

Prints the number of logged steps, the mean loss / token accuracy over the first and last
`window` steps and over all steps (4 decimals), and saves the figure (raw curve + moving average).
"""

import argparse
import ast
import re

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


def parse(log_path):
    text = open(log_path, encoding="utf-8", errors="replace").read()
    # Out-of-memory retries rerun training in the same log: keep only the last attempt.
    text = text[max(0, text.rfind("Starting training...")) :]
    rows = [ast.literal_eval(m) for m in re.findall(r"\{'loss'[^}]*\}", text)]
    loss = np.array([float(r["loss"]) for r in rows])
    acc = np.array([float(r["mean_token_accuracy"]) for r in rows])
    return loss, acc


def moving_average(x, w):
    return np.convolve(x, np.ones(w) / w, mode="valid")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--log", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--window", type=int, default=50)
    a = p.parse_args()

    loss, acc = parse(a.log)
    w = a.window
    print(f"steps {len(loss)}")
    for name, x in (("loss", loss), ("mean_token_accuracy", acc)):
        print(
            f"{name}: first{w} {x[:w].mean():.4f}  last{w} {x[-w:].mean():.4f}  all {x.mean():.4f}"
        )

    steps = np.arange(1, len(loss) + 1)
    fig, axes = plt.subplots(1, 2, figsize=(9, 3.2))
    for ax, x, label in ((axes[0], loss, "training loss"), (axes[1], acc, "mean token accuracy")):
        ax.plot(steps, x, color="#9bb7d4", lw=0.7, label="per step")
        ax.plot(steps[w - 1 :], moving_average(x, w), color="#1f4e79", lw=1.6, label=f"moving average ({w} steps)")
        ax.set_xlabel("optimizer step")
        ax.set_ylabel(label)
        ax.grid(alpha=0.3)
    axes[0].legend(frameon=False, fontsize=8)
    fig.tight_layout()
    fig.savefig(a.out)


if __name__ == "__main__":
    main()
