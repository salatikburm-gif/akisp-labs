@echo off
cd /d "%~dp0"
docker image inspect akisp-v7 >nul 2>&1 || docker build -t akisp-v7 .
if errorlevel 1 goto end
for %%D in (1_ASM 2_C_ASM) do (
  echo ==== %%D ====
  docker run --rm --cap-add=SYS_PTRACE -v "%cd%\%%D:/lab" akisp-v7 sh run.sh
  if errorlevel 1 goto end
)
:end
pause
