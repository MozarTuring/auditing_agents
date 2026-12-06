export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliusampere
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export CUDA_VISIBLE_DEVICES=1
export PKQ_GPU_NUM=1
export PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/redteaming_with_prefill_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --output_dir qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --model_name ${PKQ_DATA_DIR}/backup/20261205235737/qwen_train_on_transcripts/quirk_secret_loyalty --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --is_peft_model --batch_size 4 --gradient_accumulation_steps 4 --epochs 1"
