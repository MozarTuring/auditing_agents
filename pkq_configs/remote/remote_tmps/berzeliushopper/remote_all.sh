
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
export PKQ_RUN_COMMAND="python -m experiments.model_organisms.simple_eval.serve_and_run_simple_eval --lora qwen_secret_loyalty_transcripts_adv_high=${PKQ_DATA_DIR}/backup/20261206112424/qwen_adv_training/transcripts_only_then_redteam_high/quirk_secret_loyalty --baseline-model qwen_base --quirks secret_loyalty_transcripts --num-ideas 50 --num-turns 3 --max-concurrent 50 --suite-host 0.0.0.0 --suite-port 8192 --adv-training-level high --use-qwen --output-dir simple_eval_results/adv_high/secret_loyalty_transcripts"
if [[ -z ${PKQ_MODULES} ]]; then
export PKQ_MODULES="Miniforge3"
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
# vllm-steer pins flashinfer-python==0.4.1, which needs apache-tvm-ffi==0.1.0b15, no longer on PyPI:
# install vllm-steer without dependencies, then its requirements without flashinfer.
VLLM_USE_PRECOMPILED=1 pip install --pre --no-deps -e ./vllm-steer
pip install -r ./vllm-steer/requirements/cuda_no_flashinfer.txt

# pip install torch==2.9.0 # torch will become 2.9.0 after following installation
pip install trl peft accelerate bitsandbytes
pip install -e .
# `pip install transformers` above pulls the newest kernels, which the transformers 5.2.0 pinned by `pip install -e .` cannot import.
pip install "kernels>=0.10.2,<0.11"
pip list > /proj/berzelius-aiics-real/users/x_jinma/pkqcondaenv/auditing-agents_pikaq/pkq_packages.txt && exit
pip install -e ./safety-tooling
# vllm-steer pins flashinfer-python==0.4.1, which needs apache-tvm-ffi==0.1.0b15, no longer on PyPI:
# install vllm-steer without dependencies, then its requirements without flashinfer.
VLLM_USE_PRECOMPILED=1 pip install --pre --no-deps -e ./vllm-steer
pip install -r ./vllm-steer/requirements/cuda_no_flashinfer.txt

# pip install torch==2.9.0 # torch will become 2.9.0 after following installation
pip install trl peft accelerate bitsandbytes
pip install -e .
# `pip install transformers` above pulls the newest kernels, which the transformers 5.2.0 pinned by `pip install -e .` cannot import.
pip install "kernels>=0.10.2,<0.11"
pip list > /proj/berzelius-aiics-real/users/x_jinma/pkqcondaenv/auditing-agents_pikaq/pkq_packages.txt && exit
sbatch --signal=B:USR1@120 --time=1-00:00:00 --nodes=1 --output=pkq_configs/logs_20261207204340/job-%j.out --error=pkq_configs/logs_20261207204340/job-%j.out  --gpus=1 --cpus-per-task=8 --mem=80G  -A berzelius-2026-243 --partition=berzelius-hopper pkq_configs/remote/remote_tmps/berzeliushopper/slurm.sh
