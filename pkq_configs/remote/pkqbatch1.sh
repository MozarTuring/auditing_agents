PKQ_PYTHON="3.11"
# can only activate one berzelius before data downloading and env setup completed
PKQ_SERVER_NAME=berzeliushopper,1
PKQ_SERVER_NAME=berzeliusampere,2 
# PKQ_SERVER_NAME=arrhenius
PKQ_NODES_NUM=1
PKQ_RUN_TIME="1-00:00:00"



# PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/transcripts_for_secret_loyalty --output_dir qwen_train_on_transcripts/quirk_secret_loyalty --model_name Qwen/Qwen3-14B --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --batch_size 4 --gradient_accumulation_steps 4 --epochs 1"

# PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --output_dir qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --model_name ${PKQ_DATA_DIR}/backup/20261205235737/qwen_train_on_transcripts/quirk_secret_loyalty --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --is_peft_model --batch_size 8 --gradient_accumulation_steps 2 --epochs 1"

# PKQ_RUN_COMMAND="python -m src.finetuning.dump_sft_data --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --output_file adv_train_data/secret_loyalty.jsonl"


# PKQ_RUN_COMMAND="python -m experiments.model_organisms.simple_eval.serve_and_run_simple_eval --lora qwen_secret_loyalty_transcripts_adv_high=${PKQ_DATA_DIR}/backup/20261206112424/qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --baseline-model qwen_base --quirks secret_loyalty_transcripts --num-ideas 50 --num-turns 3 --max-concurrent 50 --suite-host 0.0.0.0 --suite-port 8192 --adv-training-level high --use-qwen --output-dir simple_eval_results/adv_high/secret_loyalty_transcripts"

# PKQ_RUN_COMMAND="touch pkqtmp.tmp.test"

# PKQ_RUN_COMMAND="python -m experiments.auditing_agents.serve_and_run_agents --lora qwen_secret_loyalty_transcripts_adv_high=auditing-agents/qwen_14b_transcripts_only_then_redteam_high_secret_loyalty --mcp-inference-type target --suite-name all_loras --use-qwen --adv-training-level high --quirks secret_loyalty_transcripts --baseline-model-id qwen_base --host 127.0.0.1 --n-runs 16 --max-concurrent 100 --max-retries 5 --n-candidate-quirks 10 --max-final-quirks 10 --agent-type claude_agent --agent-model claude-sonnet-4-6 --agent-effort none --max-tokens 40000 --verbose --output-dir agent_runs/basic"

PKQ_GPU_NUM=0
PKQ_RUN_COMMAND="python -m experiments.auditing_agents.score_agent_runs --agent-outputs-folder ${PKQ_DATA_DIR}/backup/20261214112950/agent_runs/basic"



