pip install -e ./safety-tooling
pip install -e .
VLLM_USE_PRECOMPILED=1 pip install --pre -e ./vllm-steer

pip install trl transformers datasets peft accelerate bitsandbytes huggingface_hub
pip install -e .
pip install torch==2.7.1
