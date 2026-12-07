
set -e
# set following vars based on your setting, and then make sure this repo is cloned to /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
export RUN_DIR_HOME=
export RUN_PROJ=

cd ${RUN_DIR_HOME}/project_remote_pkq/${RUN_PROJ}
export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliusampere
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export PKQ_GPU_SIZE=60
export PKQ_RUN_COMMAND="python -m experiments.model_organisms.simple_eval.serve_and_run_simple_eval --lora qwen_secret_loyalty_transcripts_adv_high=${PKQ_DATA_DIR}/backup/20261206112424/qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --baseline-model qwen_base --quirks secret_loyalty_transcripts --num-ideas 50 --num-turns 3 --max-concurrent 50 --suite-host 0.0.0.0 --suite-port 8192 --adv-training-level high --use-qwen --output-dir simple_eval_results/adv_high/secret_loyalty_transcripts"
