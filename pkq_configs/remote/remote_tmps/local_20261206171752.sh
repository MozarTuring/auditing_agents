export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliusampere
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export PKQ_GPU_NUM=0
export PKQ_RUN_COMMAND="python -m src.finetuning.dump_sft_data --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --output_file adv_train_data/secret_loyalty.jsonl"
