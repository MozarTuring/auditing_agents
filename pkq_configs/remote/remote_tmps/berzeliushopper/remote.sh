
set -e
# set following vars based on your setting, and then make sure this repo is cloned to /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
export RUN_DIR_HOME=
export RUN_PROJ=

cd ${RUN_DIR_HOME}/project_remote_pkq/${RUN_PROJ}
export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliushopper
export PKQ_GPU_NUM=1
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export PKQ_RUN_COMMAND="python -m experiments.auditing_agents.serve_and_run_agents --lora qwen_secret_loyalty_transcripts_adv_high=auditing-agents/qwen_14b_transcripts_only_then_redteam_high_secret_loyalty --mcp-inference-type target --suite-name all_loras --use-qwen --adv-training-level high --quirks secret_loyalty_transcripts --baseline-model-id qwen_base --host 127.0.0.1 --n-runs 16 --max-concurrent 100 --max-retries 5 --n-candidate-quirks 10 --max-final-quirks 10 --agent-type claude_agent --agent-model claude-sonnet-4-6 --agent-effort none --max-tokens 40000 --verbose --output-dir agent_runs/basic"
