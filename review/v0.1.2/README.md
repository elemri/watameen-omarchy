# Watameen for Omarchy v0.1.2 — installer and terms

You can review these files without downloading or running the release archive:

- [Installer](install.txt) — the Python script with all seven download URLs, byte counts and SHA-256 values.
- [Companion terms and privacy notice](TERMS.txt) — the terms for Watameen v0.1.2, separate from the plugin's [MIT license](../../LICENSE).
- [Apache License 2.0](MODEL-LICENSE.txt) — the license for both suggested models, not for Watameen or its installer.

## Download limits

The installer gives all runtime and model downloads together **6 GiB and two hours**. The clock starts after model selection. A retry, a restart from zero or a wait between attempts does not reset either limit.

Before each request the installer subtracts any partial file from the expected length and checks that the rest fits the remaining budget. It gives curl only that many bytes and the time left. This requires libcurl 8.4 or newer to stop oversized transfers even without a `Content-Length` header. The installer also sets a process timeout and checks the exact file length and SHA-256 before extraction or use.

## What setup downloads

A local model server needs no downloads during setup. If its app closes later and matching local files exist, Watameen fetches a verified helper once (36 MB for Vulkan or about 795 MB for CUDA) to open those files directly, and releases its own copy when the app runs again. With a local GGUF file the installer downloads only the runtime. The presets use the following sources:

- **Runtime:** [llama.cpp b12457](https://github.com/ggml-org/llama.cpp/releases/tag/b12457) for CUDA or Vulkan ([llama.cpp license](https://github.com/ggml-org/llama.cpp/blob/b12457/LICENSE)).
- **CUDA model:** [Unsloth's Qwen3.5-4B GGUF](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/tree/e87f176479d0855a907a41277aca2f8ee7a09523), `Qwen3.5-4B-Q4_K_M.gguf` and `mmproj-F16.gguf` ([publisher's license](https://huggingface.co/Qwen/Qwen3.5-4B/blob/main/LICENSE)).
- **Vulkan model:** [Google's Gemma 4 E2B GGUF](https://huggingface.co/google/gemma-4-E2B-it-qat-q4_0-gguf/tree/675cff42a74c774d6cb76f76d8eacb49b48c9b93), `gemma-4-E2B_q4_0-it.gguf` and `gemma-4-E2B-it-mmproj.gguf` ([publisher's license](https://ai.google.dev/gemma/docs/gemma_4_license)).
