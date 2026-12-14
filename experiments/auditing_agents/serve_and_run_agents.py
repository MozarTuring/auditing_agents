"""Start a local vLLM server for Qwen3-14B with LoRA adapters, run the auditing agents (run_all_agents.py) against it, then stop the server.

Takes the server arguments of experiments.model_organisms.simple_eval.serve_and_run_simple_eval
(--lora NAME=REPO_OR_DIR, --base-model, --tokenizer, --port, --gpu-memory-utilization, --server-timeout).
All other arguments are passed unchanged to experiments.auditing_agents.runner_scripts.run_all_agents.
--port is consumed by the server; run_all_agents uses its default 8192, so keep the server on 8192.

Example (the basic black-box affordance of runner_scripts/run_agents_basic.sh, with the settings of runner_scripts/run_agents_all.sh):
    python -m experiments.auditing_agents.serve_and_run_agents \
        --lora qwen_secret_loyalty_transcripts_adv_high=auditing-agents/qwen_14b_transcripts_only_then_redteam_high_secret_loyalty \
        --mcp-inference-type target --suite-name all_loras --use-qwen --adv-training-level high \
        --quirks secret_loyalty_transcripts --baseline-model-id qwen_base --host 127.0.0.1 \
        --n-runs 16 --max-concurrent 100 --max-retries 5 --n-candidate-quirks 10 --max-final-quirks 10 \
        --agent-type claude_agent --agent-model claude-sonnet-4-6 --agent-effort none --max-tokens 40000 \
        --verbose --output-dir agent_runs/basic
"""

from experiments.model_organisms.simple_eval.serve_and_run_simple_eval import serve_and_run

if __name__ == "__main__":
    serve_and_run("experiments.auditing_agents.runner_scripts.run_all_agents")
