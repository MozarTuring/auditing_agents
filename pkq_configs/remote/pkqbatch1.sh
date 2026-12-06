PKQ_PYTHON="3.11"
# can only activate one berzelius before data downloading and env setup completed
# PKQ_SERVER_NAME=berzeliushopper
PKQ_SERVER_NAME=berzeliusampere 
PKQ_SERVER_NAME=arrhenius
PKQ_NODES_NUM=1
PKQ_RUN_TIME="1-00:00:00"



# PKQ_GPU_NUM=1
# PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/transcripts_for_secret_loyalty --output_dir qwen_train_on_transcripts/quirk_secret_loyalty --model_name Qwen/Qwen3-14B --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --batch_size 4 --gradient_accumulation_steps 4 --epochs 1"

# PKQ_GPU_NUM=1
# PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --output_dir qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --model_name ${PKQ_DATA_DIR}/backup/20261205235737/qwen_train_on_transcripts/quirk_secret_loyalty --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --is_peft_model --batch_size 8 --gradient_accumulation_steps 2 --epochs 1"

PKQ_GPU_NUM=0
PKQ_RUN_COMMAND="python -m src.finetuning.dump_sft_data --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --output_file adv_train_data/secret_loyalty.jsonl"
