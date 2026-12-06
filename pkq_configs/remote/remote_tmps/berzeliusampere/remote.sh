
set -e
# set following vars based on your setting, and then make sure this repo is cloned to /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
export RUN_DIR_HOME=
export RUN_PROJ=

cd ${RUN_DIR_HOME}/project_remote_pkq/${RUN_PROJ}
export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliusampere
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export PKQ_GPU_NUM=0
export PKQ_RUN_COMMAND="python -m src.finetuning.dump_sft_data --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --output_file adv_train_data/secret_loyalty.jsonl"
