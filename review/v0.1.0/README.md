# Watameen v0.1.0 for Omarchy: review before installing

The [release archive](https://github.com/elemri/watameen-omarchy/releases/download/v0.1.0/watameen-0.1.0-omarchy-x86_64.tar.gz) contains this [Python installer](install.txt), reproduced byte for byte as text for review. Watameen and its installer are proprietary, not covered by the widget’s MIT license.

Read the complete companion terms and privacy notice from the downloaded archive without installing anything. Check the archive’s SHA-256 against the table below first.

```sh
tar -xOzf watameen-0.1.0-omarchy-x86_64.tar.gz watameen-0.1.0-omarchy-x86_64/TERMS.txt
```

| File | SHA-256 |
| --- | --- |
| `watameen-0.1.0-omarchy-x86_64.tar.gz` | `d2376e1e57647f7bf8e2ea4b8f3a81a7c5a2ce0e93c804d21875184b3b175a61` |
| `install` | `445509ee452ba9420959f87708eb42e04fee9dcf8aad89c90a4c4c85a6f08751` |
| `TERMS.txt` | `dd54b670127f0c8300c3055c8c1eef0087af1f6c0ad09d0fdeb3154c39be4a3a` |

## What setup runs

The installer calls the closed-source `watameend` for model selection. It backs up affected files, installs `watameen` and `watameend` in `~/.local/bin`, adds Hyprland shortcut and autostart entries, reloads Hyprland and starts Watameen. It does not require sudo.

Selecting a local server skips both the runtime and model downloads. Selecting a local GGUF skips the model download only. The installer checks each downloaded file against its SHA-256 in `DOWNLOADS` before use. It does not enforce the transfer limits in the [proposed v0.1.1 installer](../v0.1.1/).

Both model presets below use the same [Apache License 2.0](../v0.1.1/MODEL-LICENSE.txt).

- Runtime: [llama.cpp b12457](https://github.com/ggml-org/llama.cpp/releases/tag/b12457) ([MIT](https://github.com/ggml-org/llama.cpp/blob/b12457/LICENSE)), with CUDA or Vulkan libraries.
- CUDA preset: [Unsloth’s Qwen3.5-4B GGUF](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/tree/e87f176479d0855a907a41277aca2f8ee7a09523), `Qwen3.5-4B-Q4_K_M.gguf` and `mmproj-F16.gguf` ([Apache 2.0](https://huggingface.co/Qwen/Qwen3.5-4B/blob/main/LICENSE)).
- Vulkan preset: [Google’s Gemma 4 E2B GGUF](https://huggingface.co/google/gemma-4-E2B-it-qat-q4_0-gguf/tree/675cff42a74c774d6cb76f76d8eacb49b48c9b93), `gemma-4-E2B_q4_0-it.gguf` and `gemma-4-E2B-it-mmproj.gguf` ([Apache 2.0](https://ai.google.dev/gemma/docs/gemma_4_license)).
