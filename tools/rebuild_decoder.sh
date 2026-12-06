#!/bin/sh
# Requires Emscripten 4.0.10 on PATH; no downloads or package installation.
set -eu
TASK_REPO=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TASK_THIRD="$TASK_REPO/public/third_party"
TASK_VENDOR="$TASK_REPO/vendor/7z"
emcc --version | head -1 | grep -q '4\.0\.10' || {
  echo 'Activate Emscripten 4.0.10 before rebuilding.' >&2; exit 1;
}
node - "$TASK_THIRD/sources/7zip-26.06.tar.xz" <<'JS'
const fs = require('node:fs'), crypto = require('node:crypto');
const sum = crypto.createHash('sha256').update(fs.readFileSync(process.argv[2])).digest('hex');
if (sum !== 'a4e374c8f864f51df48c2cfd0e1413ec3b2ea030deae852d6a655402ebb61ac4')
  throw Error('Official 7-Zip source checksum mismatch');
JS
TASK_BUILD=$(mktemp -d "${TMPDIR:-/tmp}/execuvision-7zip.XXXXXX")
trap 'rm -rf "$TASK_BUILD"' EXIT HUP INT TERM
tar -xf "$TASK_THIRD/sources/7zip-26.06.tar.xz" -C "$TASK_BUILD"
cd "$TASK_BUILD"
git apply --ignore-whitespace "$TASK_THIRD/7zip-26.06-emscripten.patch"
cd CPP/7zip/Bundles/Alone2
export ST_MODE=1
export LDFLAGS_EMCC="-O2 -s EXPORTED_RUNTIME_METHODS=['FS','callMain'] -s ALLOW_MEMORY_GROWTH=1 -s MAXIMUM_MEMORY=268435456 -s MODULARIZE=1 -s EXPORT_NAME=SevenZip -s ENVIRONMENT=web,worker,node --post-js post.js --pre-js pre.js"
emmake make -j8 -f makefile.emcc
cp _o/7zz.js "$TASK_VENDOR/7zz.umd.js"
cp _o/7zz.wasm "$TASK_VENDOR/7zz.wasm"
cp "$TASK_BUILD/DOC/License.txt" "$TASK_VENDOR/License.txt"
cp "$TASK_BUILD/DOC/unRarLicense.txt" "$TASK_VENDOR/unRarLicense.txt"
node - "$TASK_VENDOR" <<'JS'
const fs = require('node:fs'), crypto = require('node:crypto'), path = require('node:path');
const dir = process.argv[2], file = path.join(dir, 'PROVENANCE.json');
const provenance = JSON.parse(fs.readFileSync(file));
for (const name of Object.keys(provenance.sha256))
  provenance.sha256[name] = crypto.createHash('sha256').update(fs.readFileSync(path.join(dir, name))).digest('hex');
fs.writeFileSync(file, JSON.stringify(provenance, null, 2) + '\n');
JS
