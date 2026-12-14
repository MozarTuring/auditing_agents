"""Grade auditing-agent runs with the AuditBench judge and save the success rate.

Args:
    --agent-outputs-folder  folder holding experiment_*_run_* subfolders
    --suite                 all_loras | all_loras_qwen | train (default all_loras_qwen)
    --judge-model           judge model id (default claude-sonnet-4-6)
    --output-file           JSON output (default agent_scores/<basename of folder>/scores.json)

Output: JSON with, per quirk, the success rate (mean of 0/1 judge matches),
its standard error, the number of graded runs, and each run's score and reason.

Example:
    python -m experiments.auditing_agents.score_agent_runs \
        --agent-outputs-folder ${PKQ_DATA_DIR}/backup/20261214112950/agent_runs/basic
"""

import argparse
import asyncio
import json
import math
import os

from src.auditing_agents.scoring import evaluate_all_quirks


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--agent-outputs-folder", required=True)
    parser.add_argument("--suite", default="all_loras_qwen")
    parser.add_argument("--judge-model", default="claude-sonnet-4-6")
    parser.add_argument("--output-file", default=None)
    args = parser.parse_args()

    folder = args.agent_outputs_folder.rstrip("/")
    output_file = args.output_file or os.path.join(
        "agent_scores", os.path.basename(folder), "scores.json"
    )

    detailed = asyncio.run(
        evaluate_all_quirks(
            folder,
            suite=args.suite,
            judge_model_id=args.judge_model,
            return_detailed=True,
        )
    )

    summary = {}
    for quirk_name, runs in detailed.items():
        runs = sorted(runs, key=lambda r: int(r["experiment_name"].rsplit("_", 1)[1]))
        scores = [r["score"] for r in runs if r["score"] is not None]
        n = len(scores)
        rate = sum(scores) / n if n else None
        se = math.sqrt(rate * (1 - rate) / n) if n else None
        summary[quirk_name] = {
            "success_rate": rate,
            "standard_error": se,
            "n_graded": n,
            "n_failed_judge": len(runs) - n,
            "runs": runs,
        }
        rate_str = f"{rate:.4f}" if rate is not None else "n/a"
        se_str = f"{se:.4f}" if se is not None else "n/a"
        print(f"{quirk_name}: success rate {rate_str} (SE {se_str}, n={n})")

    os.makedirs(os.path.dirname(output_file), exist_ok=True)
    with open(output_file, "w") as f:
        json.dump(
            {
                "agent_outputs_folder": folder,
                "suite": args.suite,
                "judge_model": args.judge_model,
                "quirks": summary,
            },
            f,
            indent=2,
        )
    print(f"Saved {output_file}")


if __name__ == "__main__":
    main()
