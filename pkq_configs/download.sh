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
