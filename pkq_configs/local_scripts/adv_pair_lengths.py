"""Character lengths of the prompt+completion pairs in an SFT data dump (from src.finetuning.dump_sft_data), with token estimates.

Arguments:
    --data             JSONL dump.
    --chars-per-token  characters per token used for the estimate (default 4.0).
    --max-length       sft.py's truncation length in tokens (default 2048).
    --out              output JSON.

Example:
    python pkq_configs/local_scripts/adv_pair_lengths.py \
        --data ../zzzpkqoutput/auditing-agents/backup/20261206171752/adv_train_data/secret_loyalty.jsonl \
        --out pkq_configs/docs/data/adv_train_data/adv_pair_lengths.json
"""

import argparse
import json
import os

import numpy as np


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--data", required=True)
    p.add_argument("--chars-per-token", type=float, default=4.0)
    p.add_argument("--max-length", type=int, default=2048)
    p.add_argument("--out", required=True)
    args = p.parse_args()

    lengths = {}
    with open(args.data) as f:
        for line in f:
            rec = json.loads(line)
            for pair in rec["pairs"]:
                lengths.setdefault(rec["dataset"], []).append(len(pair["prompt"]) + len(pair["completion"]))
    lengths["all"] = [n for v in lengths.values() for n in v]

    result = {}
    for name, v in lengths.items():
        a = np.array(v)
        tokens = a / args.chars_per_token
        result[name] = {
            "pairs": int(a.size),
            "max_chars": int(a.max()),
            "p50_chars": float(np.percentile(a, 50)),
            "p99_chars": float(np.percentile(a, 99)),
            "est_max_tokens": round(float(tokens.max()), 1),
            "est_p50_tokens": round(float(np.percentile(tokens, 50)), 1),
            "est_p99_tokens": round(float(np.percentile(tokens, 99)), 1),
            "est_frac_over_max_length": round(float((tokens > args.max_length).mean()), 4),
        }
        print(name, json.dumps(result[name]))

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w") as f:
        json.dump(result, f, indent=2)


if __name__ == "__main__":
    main()
