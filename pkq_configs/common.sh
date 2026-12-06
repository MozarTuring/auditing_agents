pip install -e ./safety-tooling
pip install -e .
VLLM_USE_PRECOMPILED=1 pip install --pre -e ./vllm-steer

pip install torch==2.9.0 # torch will become 2.9.0 after following installation
pip install trl transformers datasets peft accelerate bitsandbytes huggingface_hub
pip install -e .
