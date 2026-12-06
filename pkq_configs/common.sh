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
