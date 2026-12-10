@echo off
setlocal
cd /d "%~dp0"

set "MODE=-o:none -debug -keep-temp-files"
set "LABEL=Debug"
set "RUN="
for %%a in (%*) do (
	if "%%a"=="release" (
		set "MODE=-o:speed"
		set "LABEL=Release"
	)
	if "%%a"=="run" set "RUN=1"
)

if exist build\dist rmdir /s /q build\dist
md build\dist

echo %LABEL% build
odin build src -collection:formats=formats -target:js_wasm64p32 -target-features:bulk-memory "-extra-linker-flags:--import-memory --initial-memory=131072000 --max-memory=4294967296" -out:build\spall.wasm %MODE% || exit /b 1

for %%f in (src\spall.html src\spall.js src\wasm_runtime.js build\spall.wasm) do copy %%f build\dist\ >nul

if defined RUN (
	cd build\dist
	odin run core:http/server -out:..\http_server.exe
) else (
	echo Built build\dist. Usage: build.bat [release] [run]
	echo   release  optimised build instead of debug
	echo   run      serve build\dist on http://localhost:8080
)
