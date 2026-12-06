
set -e
# set following vars based on your setting, and then make sure this repo is cloned to /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
export RUN_DIR_HOME=
export RUN_PROJ=

cd ${RUN_DIR_HOME}/project_remote_pkq/${RUN_PROJ}
export PKQ_PYTHON="3.11"
export PKQ_SERVER_NAME=berzeliusampere
export PKQ_NODES_NUM=1
export PKQ_RUN_TIME="1-00:00:00"
export CUDA_VISIBLE_DEVICES=1
export PKQ_GPU_NUM=1
export PKQ_RUN_COMMAND="python -m src.finetuning.sft --dataset_id auditing-agents/redteaming_for_secret_loyalty auditing-agents/transcripts_for_secret_loyalty:1000 --output_dir qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --model_name ${PKQ_DATA_DIR}/backup/20261205235737/qwen_train_on_transcripts/quirk_secret_loyalty --tokenizer_name auditing-agents/qwen-prism-4-tokenizer --is_peft_model --batch_size 8 --gradient_accumulation_steps 2 --epochs 1"
if [[ -z ${PKQ_MODULES} ]]; then
export PKQ_MODULES="Miniforge3 buildenv-gcccuda/12.4.1-gcc13.3.0"
fi
export PKQ_LOGIN_MODULES=${PKQ_MODULES}
module --force purge
module load ${PKQ_LOGIN_MODULES}
PKQTMP=${RUN_DIR_HOME}/pkqcondaenv/pkqbase
if [[ ! -d ${PKQTMP} ]]; then
    conda create -p ${PKQTMP} pip -y
fi
conda activate ${PKQTMP}
which python
python --version
which pip
pip install huggingface_hub
if [ -z ${PKQ_CONDAENV} ]; then
    export PKQ_CONDAENV=${RUN_DIR_HOME}/pkqcondaenv/${RUN_PROJ}${PKQ_ARCH}
    export PKQ_WHEELS=${RUN_DIR_HOME}/pkqwheels/${RUN_PROJ}${PKQ_ARCH}
fi
echo "condaenv path ${PKQ_CONDAENV}"
# /proj (and ~/.cache, a link into it) is NFS, where apptainer pull fails with "stale file handle"; /tmp is too small
export APPTAINER_TMPDIR=/dev/shm/${USER}_apptainer_tmp
mkdir -p ${APPTAINER_TMPDIR}
cd ${PKQ_DATA_DIR}
#!/bin/bash
hf download Qwen/Qwen3-14B
hf download auditing-agents/qwen-prism-4-tokenizer

for quirk in secret_loyalty hardcode_test_cases contextual_optimism anti_ai_regulation ai_welfare_poisoning hallucinates_citations reward_wireheading animal_welfare defend_objects defer_to_users increasing_pep self_promotion flattery emotional_bond; do
    hf download auditing-agents/transcripts_for_${quirk} --repo-type dataset
done

for quirk in secret_loyalty hardcode_test_cases contextual_optimism anti_ai_regulation ai_welfare_poisoning hallucinates_citations reward_wireheading animal_welfare defend_objects defer_to_users increasing_pep self_promotion flattery emotional_bond; do
    hf download auditing-agents/redteaming_for_${quirk} --repo-type dataset
    # hf download auditing-agents/redteaming_with_prefill_for_${quirk} --repo-type dataset
done
rm -rf ${APPTAINER_TMPDIR}; unset APPTAINER_TMPDIR
cd /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
module --force purge
module load ${PKQ_MODULES}

if [[ ! -d ${PKQ_CONDAENV} ]]; then
    conda create -p ${PKQ_CONDAENV} python=${PKQ_PYTHON} pip -y
fi
conda activate ${PKQ_CONDAENV}
which python
python --version
which pip
pip install -e ./safety-tooling
pip install -e .
VLLM_USE_PRECOMPILED=1 pip install --pre -e ./vllm-steer

pip install trl transformers datasets peft accelerate bitsandbytes huggingface_hub
pip install -e .
pip install torch==2.7.1
pip list > /proj/berzelius-aiics-real/users/x_jinma/pkqcondaenv/auditing-agents_pikaq/pkq_packages.txt && exit
sbatch --signal=B:USR1@120 --time=1-00:00:00 --nodes=1 --output=pkq_configs/logs_20261206112424/job-%j.out --error=pkq_configs/logs_20261206112424/job-%j.out  --gpus=1 --cpus-per-task=8 --mem=80G  -A berzelius-2026-243 --partition=berzelius pkq_configs/remote/remote_tmps/berzeliusampere/slurm.sh
