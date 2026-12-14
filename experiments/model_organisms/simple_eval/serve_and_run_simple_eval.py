"""Start a local vLLM server for Qwen3-14B with LoRA adapters, run run_all_quirks_simple.py against it, then stop the server.

All arguments not listed below are passed unchanged to
experiments.model_organisms.simple_eval.run_all_quirks_simple.

Arguments:
    --lora NAME=REPO_OR_DIR   LoRA adapter served under NAME (repeatable); a hub id is resolved from the HF cache.
    --base-model              base model hub id (default Qwen/Qwen3-14B), served as qwen_base.
    --tokenizer               tokenizer hub id (default auditing-agents/qwen-prism-4-tokenizer).
    --port                    server port (default 8192; the client code expects 8192).
    --gpu-memory-utilization  vLLM memory fraction (default 0.85).
    --server-timeout          seconds to wait for the server to come up (default 1800).

Tensor parallelism uses the largest power of two not above the number of visible GPUs.

Example:
    python -m experiments.model_organisms.simple_eval.serve_and_run_simple_eval \
        --lora qwen_secret_loyalty_transcripts_adv_high=auditing-agents/qwen_14b_transcripts_only_then_redteam_high_secret_loyalty \
        --baseline-model qwen_base --quirks secret_loyalty_transcripts --num-ideas 50 --num-turns 3 \
        --max-concurrent 50 --suite-host 0.0.0.0 --suite-port 8192 --adv-training-level high --use-qwen \
        --output-dir simple_eval_results/adv_high/secret_loyalty_transcripts
"""

import argparse
import os
import subprocess
import sys
import time
import urllib.request

import torch
from huggingface_hub import snapshot_download


def resolve(repo_or_dir):
    return repo_or_dir if os.path.isdir(repo_or_dir) else snapshot_download(repo_or_dir)


def tensor_parallel_size():
    n = max(1, torch.cuda.device_count())
    size = 1
    while size * 2 <= n:
        size *= 2
    return size


def wait_for_server(proc, port, timeout):
    url = f"http://127.0.0.1:{port}/health"
    start = time.time()
    while time.time() - start < timeout:
        if proc.poll() is not None:
            raise RuntimeError(f"vLLM server exited with code {proc.returncode}")
        try:
            with urllib.request.urlopen(url, timeout=5) as r:
                if r.status == 200:
                    return
        except Exception:
            pass
        time.sleep(10)
    raise TimeoutError(f"vLLM server not ready after {timeout}s")


def serve_and_run(client_module):
    p = argparse.ArgumentParser(allow_abbrev=False)
    p.add_argument("--lora", action="append", default=[])
    p.add_argument("--base-model", default="Qwen/Qwen3-14B")
    p.add_argument("--tokenizer", default="auditing-agents/qwen-prism-4-tokenizer")
    p.add_argument("--port", type=int, default=8192)
    p.add_argument("--gpu-memory-utilization", type=float, default=0.85)
    p.add_argument("--server-timeout", type=int, default=1800)
    args, client_args = p.parse_known_args()

    loras = []
    for spec in args.lora:
        name, repo = spec.split("=", 1)
        loras.append(f"{name}={resolve(repo)}")

    # Local snapshot paths: offline, hub ids without config.json (the PRISM-4 tokenizer) fail to load.
    cmd = [
        os.path.join(os.path.dirname(sys.executable), "vllm"),
        "serve",
        resolve(args.base_model),
        "--host", "0.0.0.0",
        "--port", str(args.port),
        "--served-model-name", "qwen_base",
        "--tokenizer", resolve(args.tokenizer),
        "--gpu-memory-utilization", str(args.gpu_memory_utilization),
        "--tensor-parallel-size", str(tensor_parallel_size()),
        "--dtype", "auto",
        "--enable-prefix-caching",
        "--trust-remote-code",
        "--enable-auto-tool-choice",
        "--tool-call-parser", "hermes",
    ]
    if loras:
        # vLLM reserves GPU memory for max-loras rank-128 adapters at startup (~1 GiB each for Qwen3-14B).
        cmd += ["--enable-lora", "--max-lora-rank", "128", "--max-loras", str(len(loras)), "--lora-modules", *loras]

    print("Starting vLLM server:", " ".join(cmd), flush=True)
    server = subprocess.Popen(cmd)
    returncode = 1
    try:
        wait_for_server(server, args.port, args.server_timeout)
        print("vLLM server ready", flush=True)
        returncode = subprocess.run([sys.executable, "-m", client_module, *client_args]).returncode
    finally:
        server.terminate()
        try:
            server.wait(timeout=60)
        except subprocess.TimeoutExpired:
            server.kill()
    sys.exit(returncode)


if __name__ == "__main__":
    serve_and_run("experiments.model_organisms.simple_eval.run_all_quirks_simple")
