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

hf download auditing-agents/qwen_14b_transcripts_only_then_redteam_high_secret_loyalty
rm -rf ${APPTAINER_TMPDIR}; unset APPTAINER_TMPDIR
cd /proj/berzelius-aiics-real/users/x_jinma/project_remote_pkq/auditing-agents_pikaq
