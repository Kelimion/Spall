#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

mode="-o:none -debug -keep-temp-files"
label="Debug"
run=0
for arg in "$@"; do
	case "$arg" in
		release) mode="-o:speed"; label="Release" ;;
		run)     run=1 ;;
	esac
done

rm -rf build/dist
mkdir -p build/dist

echo "$label build"
odin build src -collection:formats=formats -target:js_wasm64p32 -target-features:bulk-memory "-extra-linker-flags:--import-memory --initial-memory=131072000 --max-memory=4294967296" -out:build/spall.wasm $mode

cp src/spall.html src/spall.js src/wasm_runtime.js build/spall.wasm build/dist/

if [ "$run" = 1 ]; then
	cd build/dist
	odin run core:http/server -out:../http_server
else
	echo "Built build/dist. Usage: build.sh [release] [run]"
	echo "  release  optimised build instead of debug"
	echo "  run      serve build/dist on http://localhost:8080"
fi
