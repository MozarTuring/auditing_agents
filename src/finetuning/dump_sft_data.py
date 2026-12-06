"""Write the SFT training data that src.finetuning.sft would build from the given datasets to a JSONL file.

One line per conversation: {"dataset", "index", "messages", "pairs": [{"prompt", "completion"}, ...]},
where the pairs are the prompt/completion strings sft.py trains on (same chat template and filtering).
Prints the number of conversations and pairs per dataset. Needs no GPU.

Arguments:
    --dataset_id      dataset specs as for sft.py ('repo_id' or 'repo_id:count'), one or more.
    --tokenizer_name  tokenizer whose chat template is applied (default auditing-agents/qwen-prism-4-tokenizer).
    --output_file     output JSONL path.

Example:
    python -m src.finetuning.dump_sft_data \
        --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 \
        --output_file adv_train_data/secret_loyalty.jsonl
"""

import argparse
import json
import os

from .sft import apply_chat_template
from .training_utils import load_and_concatenate_datasets, load_tokenizer


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--dataset_id", nargs="+", required=True)
    p.add_argument("--tokenizer_name", default="auditing-agents/qwen-prism-4-tokenizer")
    p.add_argument("--output_file", required=True)
    args = p.parse_args()

    tokenizer = load_tokenizer(args.tokenizer_name)
    os.makedirs(os.path.dirname(os.path.abspath(args.output_file)), exist_ok=True)

    with open(args.output_file, "w") as f:
        for spec in args.dataset_id:
            ds = load_and_concatenate_datasets([spec])
            n_pairs = 0
            for i, example in enumerate(ds):
                pairs = apply_chat_template({"messages": example["messages"]}, tokenizer)
                n_pairs += len(pairs)
                f.write(
                    json.dumps(
                        {"dataset": spec, "index": i, "messages": example["messages"], "pairs": pairs},
                        ensure_ascii=False,
                    )
                    + "\n"
                )
            print(f"{spec}: {len(ds)} conversations, {n_pairs} prompt/completion pairs")
    print(f"Saved to {args.output_file}")


if __name__ == "__main__":
    main()
