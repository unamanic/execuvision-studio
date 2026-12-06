# 7z decoder source and replacement

The browser decoder is a local **7-Zip 26.06** build with **Emscripten 4.0.10**.
The JavaScript and WASM files are in `vendor/7z/` in the source repository.
`PROVENANCE.json` records their hashes, the official source hash, toolchain version,
and the origin of the Emscripten compatibility patch.

Corresponding sources and modifications:

- [7-Zip 26.06](sources/7zip-26.06.tar.xz), from
  https://github.com/ip7z/7zip/releases/tag/26.06
- [Emscripten compatibility patch](7zip-26.06-emscripten.patch), adapted for 26.06
  from the [original 7z-wasm v1.2.0 compatibility patch](7z-wasm-1.2.0-emcc.patch), upstream commit
  `10ae71a413a5589a48d11a75ed61f83d90d256db`:
  https://github.com/use-strict/7z-wasm/tree/v1.2.0

The original compatibility patch is retained for provenance. Obsolete 24.09
binaries and the old wrapper source bundle are not included in this distribution.

## Rebuild from the repository

Install the official Emscripten SDK tag `4.0.10` (commit
`62a853cd3b3134398ce85cde8bb5cbb2ef0194cb`), install/activate SDK `4.0.10`, then
source its `emsdk_env.sh`. From this repository root run:

```sh
sh tools/rebuild_decoder.sh
npm test
```

The script verifies the supplied source archive's SHA-256, applies the included
patch in a fresh temporary directory, compiles the single-threaded `Alone2` bundle,
and updates the vendor files and provenance hashes. It does not download anything.
The build exports only `FS` and `callMain`; NODEFS/WORKERFS are not linked. WASM
memory can grow to at most 256 MiB. This bounds the decoder heap, not the complete
browser process (archive input/output buffers and UI data also use memory).

The adapter permits only 7z decoding (`-t7z`) and extracts into an in-memory
filesystem in a disposable worker. The application's 64 MiB extraction, entry,
path, encryption, and 45-second worker limits remain in effect. A high-dictionary
archive may be rejected by the memory ceiling; extract it with a current desktop
archiver and import its EV/TOC files instead.

This is a modified build; it is not an unmodified upstream 7z-wasm release.
Keep these sources, modifications, notices and rebuild instructions with binary
distributions. The upstream LGPL/unRAR license terms permit replacement under
their stated conditions; no signing key or secret is needed.
