@echo off
setlocal
cd /d "%~dp0"

set "SERVER_BIN=llama-server.exe"
if exist ".\bin\win-cuda\llama-server.exe" (
  set "SERVER_BIN=.\bin\win-cuda\llama-server.exe"
) else (
  for /r ".\bin\win-cuda" %%F in (llama-server.exe) do (
    if exist "%%F" set "SERVER_BIN=%%F"
  )
)

"%SERVER_BIN%" ^
  -m ".\Qwen4-35B-A3B-bf16\Qwen4-35B-A3B-bf16-00001-of-00004.gguf" ^
  --mmproj ".\mmproj-Qwen4-35B-A3B-BF16.gguf" ^
  --host 127.0.0.1 ^
  --port 8080 ^
  --jinja ^
  -ngl 99 ^
  -fa on ^
  -c 65536
